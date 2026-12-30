import secrets

from fastapi.testclient import TestClient

from main import app


client = TestClient(app)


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
    email = "duplicate-login@example.in"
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
