import hashlib
import hmac
import secrets
import sqlite3
import time
from datetime import datetime, timedelta, timezone

from fastapi.testclient import TestClient

from main import JWT_SECRET, app
import migrate as migration


client = TestClient(app)


def _create_claim():
    email = f"appeal-{secrets.token_hex(8)}@example.in"
    register = client.post(
        "/auth/register",
        json={
            "email": email,
            "password": "Claim@2026",
            "full_name": "Appeal Test User",
        },
    )
    assert register.status_code == 200
    headers = {
        "Authorization": f"Bearer {register.json()['access_token']}",
    }
    claim = client.post(
        "/claims",
        headers=headers,
        json={
            "hospital_name": "Verified Hospital",
            "insurer_name": "Verified Insurance",
            "policy_number": "POL-VERIFY-100",
            "claimed_amount": 50000,
            "rejection_summary": "Documents requested",
        },
    )
    assert claim.status_code == 200
    return headers, claim.json()["id"]


def test_authenticated_claim_to_submission_workflow_end_to_end():
    email = f"workflow-{secrets.token_hex(8)}@example.in"
    password = "Claim@2026"
    registered = client.post(
        "/auth/register",
        json={
            "email": email,
            "password": password,
            "full_name": "Workflow User",
        },
    )
    assert registered.status_code == 200
    login = client.post(
        "/auth/login",
        json={"email": email, "password": password},
    )
    assert login.status_code == 200
    headers = {"Authorization": f"Bearer {login.json()['access_token']}"}
    assert client.get("/auth/me", headers=headers).json()["email"] == email

    created = client.post(
        "/claims",
        headers=headers,
        json={
            "hospital_name": "Workflow Hospital",
            "insurer_name": "Workflow Insurance",
            "policy_number": "WORKFLOW-001",
            "claimed_amount": 42000,
            "status": "rejected",
            "rejection_summary": "Missing supporting documents",
        },
    )
    assert created.status_code == 200
    claim_id = created.json()["id"]
    assert claim_id in {
        row["id"] for row in client.get("/claims", headers=headers).json()
    }

    document = client.post(
        f"/claims/{claim_id}/documents",
        headers=headers,
        data={"category": "Claim Rejection Letter"},
        files={
            "file": (
                "rejection.txt",
                (
                    "Hospital: Workflow Hospital\n"
                    "Insurer: Workflow Insurance\n"
                    "Policy Number: WORKFLOW-001\n"
                    "Claimed Amount: 42,000\n"
                    "Rejection Reason: Missing supporting documents\n"
                ).encode(),
                "text/plain",
            )
        },
    )
    assert document.status_code == 200
    analysis = client.post(
        f"/claims/{claim_id}/analysis",
        headers=headers,
    )
    assert analysis.status_code == 200
    assert analysis.json()["documents"][0]["text_available"] is True
    assert analysis.json()["readiness"]["max_score"] == 100

    generated = client.post(
        f"/claims/{claim_id}/appeals/generate",
        headers=headers,
    )
    assert generated.status_code == 200
    appeal_id = generated.json()["id"]
    edited_content = (
        generated.json()["content"]
        + "\n\nUser-reviewed addition: I have attached the records listed above."
    )
    assert client.put(
        f"/claims/{claim_id}/appeals/{appeal_id}",
        headers=headers,
        json={"content": edited_content},
    ).status_code == 200
    assert client.get(
        f"/claims/{claim_id}/appeals",
        headers=headers,
    ).json()[0]["content"] == edited_content

    submitted_at = datetime.now(timezone.utc) - timedelta(minutes=2)
    submission = client.post(
        f"/claims/{claim_id}/submissions",
        headers=headers,
        json={
            "submitted_at": submitted_at.isoformat(),
            "submission_method": "Insurer portal",
            "insurer_name": "Workflow Insurance",
            "reference_number": None,
        },
    )
    assert submission.status_code == 201
    assert submission.json()["reference_number"] is None
    status_update = client.patch(
        f"/claims/{claim_id}/status",
        headers=headers,
        json={
            "status": "under_review",
            "description": "User confirmed the insurer portal status.",
        },
    )
    assert status_update.status_code == 200
    assert client.get(
        f"/claims/{claim_id}",
        headers=headers,
    ).json()["status"] == "under_review"
    event_types = {
        event["event_type"]
        for event in client.get(
            f"/claims/{claim_id}/events",
            headers=headers,
        ).json()
    }
    assert {"appeal_draft", "appeal_draft_updated", "submission", "status_update"} <= event_types
    notifications = client.get("/notifications", headers=headers).json()
    assert any(item["claim_id"] == claim_id and not item["is_read"] for item in notifications)


def _make_text_pdf(text):
    pdf_text = text.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")
    stream = f"BT /F1 12 Tf 72 720 Td ({pdf_text}) Tj ET".encode()
    objects = [
        b"<< /Type /Catalog /Pages 2 0 R >>",
        b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        (
            b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] "
            b"/Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>"
        ),
        b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
        (
            f"<< /Length {len(stream)} >>\nstream\n".encode()
            + stream
            + b"\nendstream"
        ),
    ]
    output = bytearray(b"%PDF-1.4\n")
    offsets = [0]
    for index, obj in enumerate(objects, start=1):
        offsets.append(len(output))
        output.extend(f"{index} 0 obj\n".encode() + obj + b"\nendobj\n")
    xref_offset = len(output)
    output.extend(f"xref\n0 {len(offsets)}\n".encode())
    output.extend(b"0000000000 65535 f \n")
    for offset in offsets[1:]:
        output.extend(f"{offset:010} 00000 n \n".encode())
    output.extend(
        (
            f"trailer\n<< /Size {len(offsets)} /Root 1 0 R >>\n"
            f"startxref\n{xref_offset}\n%%EOF\n"
        ).encode()
    )
    return bytes(output)


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"


def test_authenticated_user_profile():
    email = f"auth-me-{secrets.token_hex(8)}@example.in"
    full_name = "Auth Me Test User"
    register = client.post(
        "/auth/register",
        json={
            "email": email,
            "password": "Claim@2026",
            "full_name": full_name,
        },
    )
    assert register.status_code == 200
    token = register.json()["access_token"]

    unauthorized = client.get("/auth/me")
    assert unauthorized.status_code == 401

    response = client.get(
        "/auth/me",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    profile = response.json()
    assert set(profile) == {"id", "email", "full_name", "role", "created_at"}
    assert profile["id"] == register.json()["user_id"]
    assert profile["email"] == email
    assert profile["full_name"] == full_name
    assert profile["role"] == "policyholder"
    assert profile["created_at"]


def test_register_login_and_claim_isolation():
    email = "test-policyholder@example.in"
    register = client.post(
        "/auth/register",
        json={
            "email": email,
            "password": "Claim@2026",
            "full_name": "Test Policyholder",
        },
    )
    if register.status_code == 409:
        existing_login = client.post(
            "/auth/login",
            json={"email": email, "password": "Claim@2026"},
        )
        assert existing_login.status_code == 200
        token = existing_login.json()["access_token"]
    else:
        assert register.status_code == 200
        token = register.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    claim = client.post(
        "/claims",
        headers=headers,
        json={
            "hospital_name": "Test Hospital",
            "insurer_name": "Test Insurer",
            "policy_number": "POL-TEST-001",
            "claimed_amount": 75000,
            "approved_amount": 0,
            "status": "draft",
        },
    )
    assert claim.status_code == 200
    claim_id = claim.json()["id"]

    detail = client.get(f"/claims/{claim_id}", headers=headers)
    assert detail.status_code == 200
    assert detail.json()["id"] == claim_id

    login = client.post(
        "/auth/login",
        json={"email": email, "password": "Claim@2026"},
    )
    assert login.status_code == 200


def test_duplicate_registration_does_not_block_login():
    email = f"duplicate-login-{secrets.token_hex(8)}@example.in"
    payload = {
        "email": email,
        "password": "Claim@2026",
        "full_name": "Duplicate Login User",
    }

    register = client.post("/auth/register", json=payload)
    assert register.status_code == 200

    duplicate = client.post("/auth/register", json=payload)
    assert duplicate.status_code == 409

    login = client.post(
        "/auth/login",
        json={"email": email, "password": payload["password"]},
    )
    assert login.status_code == 200


def test_document_upload_retrieve_and_cross_user_denial():
    first = client.post(
        "/auth/register",
        json={
            "email": "owner@example.in",
            "password": "Claim@2026",
            "full_name": "Owner User",
        },
    )
    if first.status_code == 409:
        first_login = client.post(
            "/auth/login",
            json={"email": "owner@example.in", "password": "Claim@2026"},
        )
        assert first_login.status_code == 200
        first_headers = {
            "Authorization": f"Bearer {first_login.json()['access_token']}",
        }
    else:
        assert first.status_code == 200
        first_headers = {
            "Authorization": f"Bearer {first.json()['access_token']}",
        }
    claim = client.post(
        "/claims",
        headers=first_headers,
        json={
            "hospital_name": "Storage Test Hospital",
            "insurer_name": "Storage Test Insurer",
            "policy_number": "POL-STORAGE-001",
            "claimed_amount": 10000,
        },
    )
    claim_id = claim.json()["id"]
    pdf = b"%PDF-1.4\n%%EOF\n"
    uploaded = client.post(
        f"/claims/{claim_id}/documents",
        headers=first_headers,
        data={"category": "Health Insurance Policy"},
        files={"file": ("policy.pdf", pdf, "application/pdf")},
    )
    assert uploaded.status_code == 200
    document_id = uploaded.json()["id"]

    retrieved = client.get(
        f"/claims/{claim_id}/documents/{document_id}/content",
        headers=first_headers,
    )
    assert retrieved.status_code == 200
    assert retrieved.content == pdf

    second = client.post(
        "/auth/register",
        json={
            "email": "other@example.in",
            "password": "Claim@2026",
            "full_name": "Other User",
        },
    )
    if second.status_code == 409:
        second_login = client.post(
            "/auth/login",
            json={"email": "other@example.in", "password": "Claim@2026"},
        )
        assert second_login.status_code == 200
        second_headers = {
            "Authorization": f"Bearer {second_login.json()['access_token']}",
        }
    else:
        assert second.status_code == 200
        second_headers = {
            "Authorization": f"Bearer {second.json()['access_token']}",
        }
    denied = client.get(
        f"/claims/{claim_id}/documents/{document_id}/content",
        headers=second_headers,
    )
    assert denied.status_code == 404


def test_text_and_pdf_extraction_generate_verified_appeal_and_flags():
    headers, claim_id = _create_claim()
    text = (
        "Hospital: Verified Hospital\n"
        "Insurer: Verified Insurance\n"
        "Policy Number: POL-VERIFY-100\n"
        "Claimed Amount: 50,000\n"
        "Rejection Reason: Missing documents\n"
    )
    uploaded_text = client.post(
        f"/claims/{claim_id}/documents",
        headers=headers,
        data={"category": "Claim Rejection Letter"},
        files={"file": ("rejection.txt", text.encode(), "text/plain")},
    )
    assert uploaded_text.status_code == 200
    assert uploaded_text.json()["extraction"]["status"] == "extracted"
    assert uploaded_text.json()["extraction"]["character_count"] == len(text)

    pdf = _make_text_pdf("Policy Number: POL-VERIFY-100")
    uploaded_pdf = client.post(
        f"/claims/{claim_id}/documents",
        headers=headers,
        data={"category": "Health Insurance Policy"},
        files={"file": ("policy.pdf", pdf, "application/pdf")},
    )
    assert uploaded_pdf.status_code == 200
    assert uploaded_pdf.json()["extraction"]["status"] == "extracted"

    generated = client.post(
        f"/claims/{claim_id}/appeals/generate",
        headers=headers,
    )
    assert generated.status_code == 200
    result = generated.json()
    assert result["verified_facts"]["hospital_name"]["value"] == "Verified Hospital"
    assert result["verified_facts"]["policy_number"]["value"] == "POL-VERIFY-100"
    assert result["verified_facts"]["claimed_amount"]["value"] == "50000"
    assert result["verified_facts"]["rejection_reason"]["value"] == "Missing documents"
    assert result["conflicts"] == []
    assert result["missing_information"] == []
    assert "POL-VERIFY-100" in result["content"]


def test_appeal_generation_flags_document_conflicts_and_missing_information():
    headers, claim_id = _create_claim()
    text = (
        "Policy Number: POL-DIFFERENT-200\n"
        "Claimed Amount: 75,000\n"
    )
    uploaded = client.post(
        f"/claims/{claim_id}/documents",
        headers=headers,
        data={"category": "Other Supporting Evidence"},
        files={"file": ("conflict.txt", text.encode(), "text/plain")},
    )
    assert uploaded.status_code == 200

    generated = client.post(
        f"/claims/{claim_id}/appeals/generate",
        headers=headers,
    )
    assert generated.status_code == 200
    result = generated.json()
    conflict_fields = {item["field"] for item in result["conflicts"]}
    assert conflict_fields == {"policy_number", "claimed_amount"}
    assert "Hospital is not confirmed by extracted document text." in result["missing_information"]
    assert "Rejection reason is not available in extracted document text." in result["missing_information"]
    assert "POL-VERIFY-100" not in result["content"]


def test_appeal_drafts_can_be_retrieved_edited_and_are_owner_scoped():
    headers, claim_id = _create_claim()
    generated = client.post(
        f"/claims/{claim_id}/appeals/generate",
        headers=headers,
    )
    assert generated.status_code == 200
    appeal_id = generated.json()["id"]

    drafts = client.get(f"/claims/{claim_id}/appeals", headers=headers)
    assert drafts.status_code == 200
    assert drafts.json()[0]["id"] == appeal_id

    edited_content = (
        "I request review of this claim based on the submitted records."
    )
    updated = client.put(
        f"/claims/{claim_id}/appeals/{appeal_id}",
        headers=headers,
        json={"content": edited_content},
    )
    assert updated.status_code == 200
    assert updated.json()["id"] == appeal_id
    assert client.get(
        f"/claims/{claim_id}/appeals",
        headers=headers,
    ).json()[0]["content"] == edited_content

    other_headers, _ = _create_claim()
    assert client.get(
        f"/claims/{claim_id}/appeals",
        headers=other_headers,
    ).status_code == 404
    assert client.put(
        f"/claims/{claim_id}/appeals/{appeal_id}",
        headers=other_headers,
        json={"content": edited_content},
    ).status_code == 404


def test_signed_tokens_with_invalid_or_expired_expiry_are_rejected():
    headers, _ = _create_claim()
    token = headers["Authorization"].removeprefix("Bearer ")
    user_id = token.split(":", 1)[0]
    for expiry in ("not-a-timestamp", str(int(time.time()) - 1)):
        payload = f"{user_id}:{expiry}"
        signature = hmac.new(
            JWT_SECRET.encode(),
            payload.encode(),
            hashlib.sha256,
        ).hexdigest()
        response = client.get(
            "/auth/me",
            headers={"Authorization": f"Bearer {payload}:{signature}"},
        )
        assert response.status_code == 401


def _upload_text_document(headers, claim_id, category, name, text):
    return client.post(
        f"/claims/{claim_id}/documents",
        headers=headers,
        data={"category": category},
        files={"file": (name, text.encode("utf-8"), "text/plain")},
    )


def test_analysis_uses_each_rejection_document_and_reports_fallback(monkeypatch):
    monkeypatch.setenv("AI_PROVIDER", "demo")
    monkeypatch.delenv("AI_API_KEY", raising=False)
    reasons = (
        "Rejection Reason: Waiting period applies to this admission",
        "Rejection Reason: Required discharge papers were not received",
    )
    results = []
    for index, reason in enumerate(reasons):
        headers, claim_id = _create_claim()
        uploaded = _upload_text_document(
            headers,
            claim_id,
            "Claim Rejection Letter",
            f"rejection-{index}.txt",
            reason,
        )
        assert uploaded.status_code == 200
        analysis = client.post(
            f"/claims/{claim_id}/analysis",
            headers=headers,
        )
        assert analysis.status_code == 200
        results.append(analysis.json())

    first_reason = next(
        item["summary"]
        for item in results[0]["findings"]
        if item["kind"] == "rejection_reason"
    )
    second_reason = next(
        item["summary"]
        for item in results[1]["findings"]
        if item["kind"] == "rejection_reason"
    )
    assert first_reason != second_reason
    assert "Waiting period" in first_reason
    assert "discharge papers" in second_reason
    assert all(item["analysis_mode"] == "deterministic_fallback" for item in results)
    assert all(item["provider_status"] == "unavailable" for item in results)
    assert all("not AI-generated" in item["notice"] for item in results)


def test_analysis_reports_unimplemented_configured_provider(monkeypatch):
    monkeypatch.setenv("AI_PROVIDER", "openai")
    monkeypatch.setenv("AI_API_KEY", "test-key-not-used")
    headers, claim_id = _create_claim()

    response = client.post(
        f"/claims/{claim_id}/analysis",
        headers=headers,
    )

    assert response.status_code == 200
    result = response.json()
    assert result["provider_status"] == "unavailable"
    assert result["requested_provider"] == "openai"
    assert "adapter is not implemented" in result["notice"]
    assert "not AI-generated" in result["notice"]


def test_analysis_classifies_policy_and_medical_text_and_links_facts():
    headers, claim_id = _create_claim()
    policy_text = (
        "Policy Number: POL-VERIFY-100\n"
        "Sum Insured: Rs. 500,000\n"
        "Section 5.2: Waiting period exclusions apply\n"
    )
    medical_text = (
        "Diagnosis: acute appendicitis\n"
        "Treatment: laparoscopic appendectomy\n"
        "Admission Date: 12 Jan 2026\n"
        "Discharge Date: 15 Jan 2026\n"
    )
    assert _upload_text_document(
        headers, claim_id, "Other", "policy-record.txt", policy_text
    ).status_code == 200
    assert _upload_text_document(
        headers, claim_id, "Other", "medical-record.txt", medical_text
    ).status_code == 200

    response = client.post(
        f"/claims/{claim_id}/analysis",
        headers=headers,
    )

    assert response.status_code == 200
    documents = response.json()["documents"]
    policy = next(item for item in documents if item["name"] == "policy-record.txt")
    medical = next(item for item in documents if item["name"] == "medical-record.txt")
    assert policy["document_type"] == "health_insurance_policy"
    assert medical["document_type"] == "medical_report"
    assert any(
        fact["field"] == "policy_number"
        and fact["document_id"] == policy["id"]
        and "Policy Number: POL-VERIFY-100" in fact["excerpt"]
        for fact in policy["facts"]
    )
    assert any(
        finding["kind"] == "supporting_evidence"
        and "acute appendicitis" in finding["summary"]
        for finding in medical["findings"]
    )


def test_analysis_reports_empty_extraction_conflicts_and_readiness_factors():
    headers, claim_id = _create_claim()
    blank_upload = _upload_text_document(
        headers,
        claim_id,
        "Claim Rejection Letter",
        "empty-rejection.txt",
        "",
    )
    assert blank_upload.status_code == 200
    assert blank_upload.json()["extraction"]["status"] == "no_text"
    for name, policy_number in (
        ("policy-one.txt", "POLICY-A"),
        ("policy-two.txt", "POLICY-B"),
    ):
        uploaded = _upload_text_document(
            headers,
            claim_id,
            "Health Insurance Policy",
            name,
            f"Policy Number: {policy_number}",
        )
        assert uploaded.status_code == 200

    response = client.post(
        f"/claims/{claim_id}/analysis",
        headers=headers,
    )

    assert response.status_code == 200
    analysis = response.json()
    empty_document = next(
        item for item in analysis["documents"] if item["name"] == "empty-rejection.txt"
    )
    assert empty_document["extraction_status"] == "no_text"
    assert empty_document["text_available"] is False
    assert "OCR" in empty_document["findings"][0]["summary"]
    assert "Hospital bill" in analysis["missing_documents"]
    assert any(
        conflict["field"] == "policy_number"
        for conflict in analysis["conflicts"]
    )

    readiness = analysis["readiness"]
    assert readiness["label"] == "Preparation Readiness, Not Chance of Approval"
    assert readiness["max_score"] == 100
    assert readiness["score"] == sum(
        factor["score"] for factor in readiness["factors"]
    )
    assert {
        factor["key"]: factor["max_score"] for factor in readiness["factors"]
    } == {
        "document_completeness": 20,
        "policy_evidence": 20,
        "rejection_clarity": 15,
        "medical_evidence": 20,
        "missing_information": 15,
        "inconsistencies": 10,
    }


def test_readiness_score_changes_when_claim_evidence_is_added():
    headers, claim_id = _create_claim()
    before = client.post(
        f"/claims/{claim_id}/analysis",
        headers=headers,
    )
    assert before.status_code == 200

    uploaded = _upload_text_document(
        headers,
        claim_id,
        "Health Insurance Policy",
        "policy-evidence.txt",
        "Policy Number: POL-VERIFY-100\n"
        "Section 5.2: Waiting period exclusions apply",
    )
    assert uploaded.status_code == 200

    after = client.post(
        f"/claims/{claim_id}/analysis",
        headers=headers,
    )
    assert after.status_code == 200
    assert after.json()["readiness"]["score"] > before.json()["readiness"]["score"]


def test_submission_record_is_persisted_without_a_reference():
    headers, claim_id = _create_claim()
    submitted_at = datetime.now(timezone.utc).isoformat()
    response = client.post(
        f"/claims/{claim_id}/submissions",
        headers=headers,
        json={
            "submitted_at": submitted_at,
            "submission_method": "Insurer portal",
            "insurer_name": "Example TPA",
            "reference_number": "",
        },
    )

    assert response.status_code == 201
    result = response.json()
    assert result["reference_number"] is None
    assert result["insurer_name"] == "Example TPA"
    assert result["submission_method"] == "Insurer portal"
    listed = client.get(
        f"/claims/{claim_id}/submissions",
        headers=headers,
    )
    assert listed.status_code == 200
    assert [item["id"] for item in listed.json()] == [result["id"]]
    claim = client.get(f"/claims/{claim_id}", headers=headers)
    assert claim.json()["status"] == "submitted"
    assert any(
        event["event_type"] == "submission"
        for event in client.get(
            f"/claims/{claim_id}/events",
            headers=headers,
        ).json()
    )


def test_status_updates_are_ordered_and_submission_cannot_be_fabricated():
    headers, claim_id = _create_claim()
    forged_claim_status = client.post(
        "/claims",
        headers=headers,
        json={
            "hospital_name": "Verified Hospital",
            "insurer_name": "Verified Insurance",
            "policy_number": "POL-VERIFY-100",
            "claimed_amount": 50000,
            "status": "submitted",
        },
    )
    assert forged_claim_status.status_code == 422
    rejected_submission = client.patch(
        f"/claims/{claim_id}/status",
        headers=headers,
        json={
            "status": "submitted",
            "description": "User selected submitted without a submission record.",
        },
    )
    assert rejected_submission.status_code == 409

    earlier = datetime.now(timezone.utc) - timedelta(days=2)
    later = datetime.now(timezone.utc) - timedelta(days=1)
    for status, description, occurred_at in (
        ("ready_for_submission", "Documents were checked by the user.", earlier),
        ("under_review", "Insurer portal displayed review status.", later),
    ):
        response = client.patch(
            f"/claims/{claim_id}/status",
            headers=headers,
            json={
                "status": status,
                "description": description,
                "occurred_at": occurred_at.isoformat(),
            },
        )
        assert response.status_code == 200

    events = client.get(
        f"/claims/{claim_id}/events",
        headers=headers,
    ).json()
    status_events = [
        event for event in events if event["event_type"] == "status_update"
    ]
    assert [event["status"] for event in status_events] == [
        "ready_for_submission",
        "under_review",
    ]
    assert status_events[0]["created_at"] < status_events[1]["created_at"]
    assert client.get(
        f"/claims/{claim_id}",
        headers=headers,
    ).json()["status"] == "under_review"


def test_notifications_read_state_persists_and_is_owner_scoped():
    headers, claim_id = _create_claim()
    owner_notifications = client.get("/notifications", headers=headers)
    assert owner_notifications.status_code == 200
    created_notification = next(
        item
        for item in owner_notifications.json()
        if item["title"] == "Claim created"
    )
    marked = client.patch(
        f"/notifications/{created_notification['id']}/read",
        headers=headers,
    )
    assert marked.status_code == 200
    persisted = client.get("/notifications", headers=headers).json()
    assert next(
        item
        for item in persisted
        if item["id"] == created_notification["id"]
    )["is_read"] is True

    other_headers, _ = _create_claim()
    assert client.patch(
        f"/notifications/{created_notification['id']}/read",
        headers=other_headers,
    ).status_code == 404
    assert client.get(
        f"/claims/{claim_id}/events",
        headers=other_headers,
    ).status_code == 404

    assert client.post("/notifications/read-all", headers=headers).status_code == 200
    assert all(
        item["is_read"]
        for item in client.get("/notifications", headers=headers).json()
    )


def test_account_preferences_persist_after_a_new_login():
    email = f"preferences-{secrets.token_hex(8)}@example.in"
    password = "Claim@2026"
    registered = client.post(
        "/auth/register",
        json={
            "email": email,
            "password": password,
            "full_name": "Preference Test User",
        },
    )
    assert registered.status_code == 200
    headers = {"Authorization": f"Bearer {registered.json()['access_token']}"}
    preferences = {
        "email_notifications": False,
        "app_notifications": True,
        "language": "ta",
    }
    saved = client.put(
        "/account/preferences",
        headers=headers,
        json=preferences,
    )
    assert saved.status_code == 200

    logged_in = client.post(
        "/auth/login",
        json={"email": email, "password": password},
    )
    assert logged_in.status_code == 200
    new_headers = {"Authorization": f"Bearer {logged_in.json()['access_token']}"}
    assert client.get(
        "/account/preferences",
        headers=new_headers,
    ).json() == preferences


def test_disabled_app_notifications_stop_new_persisted_alerts():
    headers, claim_id = _create_claim()
    initial = client.get("/notifications", headers=headers)
    assert initial.status_code == 200
    initial_count = len(initial.json())

    updated = client.put(
        "/account/preferences",
        headers=headers,
        json={
            "email_notifications": True,
            "app_notifications": False,
            "language": "en",
        },
    )
    assert updated.status_code == 200
    status_update = client.patch(
        f"/claims/{claim_id}/status",
        headers=headers,
        json={
            "status": "documents_pending",
            "description": "User marked missing documents.",
        },
    )
    assert status_update.status_code == 200
    notifications = client.get("/notifications", headers=headers).json()
    assert len(notifications) == initial_count


def test_tracking_and_settings_endpoints_require_owner_authentication():
    headers, claim_id = _create_claim()
    other_headers, _ = _create_claim()

    assert client.get("/notifications").status_code == 401
    assert client.get("/account/preferences").status_code == 401
    assert client.get(
        f"/claims/{claim_id}/submissions",
        headers=other_headers,
    ).status_code == 404
    assert client.patch(
        f"/claims/{claim_id}/status",
        headers=other_headers,
        json={
            "status": "approved",
            "description": "This update belongs to another user.",
        },
    ).status_code == 404
    assert client.put(
        "/account/preferences",
        headers=other_headers,
        json={
            "email_notifications": False,
            "app_notifications": False,
            "language": "en",
        },
    ).status_code == 200
    assert client.get(
        f"/claims/{claim_id}/submissions",
        headers=headers,
    ).json() == []


def test_migration_adds_tracking_tables_without_dropping_existing_rows(
    tmp_path,
    monkeypatch,
):
    database_path = tmp_path / "legacy.sqlite"
    with sqlite3.connect(database_path) as connection:
        connection.executescript(
            """
            CREATE TABLE users (
                id TEXT PRIMARY KEY, email TEXT UNIQUE NOT NULL,
                password_hash TEXT NOT NULL, full_name TEXT NOT NULL,
                role TEXT NOT NULL, created_at TEXT NOT NULL
            );
            CREATE TABLE claims (
                id TEXT PRIMARY KEY, owner_id TEXT NOT NULL,
                hospital_name TEXT, insurer_name TEXT, policy_number TEXT,
                claimed_amount INTEGER NOT NULL, approved_amount INTEGER NOT NULL,
                status TEXT NOT NULL, rejection_summary TEXT,
                created_at TEXT NOT NULL, updated_at TEXT NOT NULL
            );
            CREATE TABLE documents (
                id TEXT PRIMARY KEY, claim_id TEXT NOT NULL, owner_id TEXT NOT NULL,
                name TEXT NOT NULL, category TEXT NOT NULL, size_bytes INTEGER NOT NULL,
                status TEXT NOT NULL, created_at TEXT NOT NULL
            );
            CREATE TABLE claim_events (
                id TEXT PRIMARY KEY, claim_id TEXT NOT NULL, owner_id TEXT NOT NULL,
                title TEXT NOT NULL, detail TEXT, created_at TEXT NOT NULL
            );
            INSERT INTO users VALUES
                ('legacy-user', 'legacy@example.in', 'hash', 'Legacy User',
                 'policyholder', '2026-01-01T00:00:00Z');
            INSERT INTO claims VALUES
                ('legacy-claim', 'legacy-user', 'Legacy Hospital', 'Legacy Insurer',
                 'POL-1', 100, 0, 'draft', NULL,
                 '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z');
            INSERT INTO claim_events VALUES
                ('legacy-event', 'legacy-claim', 'legacy-user', 'Old event', NULL,
                 '2026-01-02T00:00:00Z');
            """
        )
    monkeypatch.setattr(migration, "DB_PATH", database_path)

    migration.migrate()

    with sqlite3.connect(database_path) as connection:
        assert connection.execute(
            "SELECT id FROM users WHERE id = 'legacy-user'"
        ).fetchone() == ("legacy-user",)
        assert connection.execute(
            "SELECT id FROM claims WHERE id = 'legacy-claim'"
        ).fetchone() == ("legacy-claim",)
        assert connection.execute(
            "SELECT id, event_type, status FROM claim_events "
            "WHERE id = 'legacy-event'"
        ).fetchone() == ("legacy-event", "activity", None)
        tables = {
            row[0]
            for row in connection.execute(
                "SELECT name FROM sqlite_master WHERE type = 'table'"
            )
        }
        assert {
            "claim_submissions",
            "notifications",
            "user_preferences",
        }.issubset(tables)
