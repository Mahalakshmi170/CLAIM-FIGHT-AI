# Claim Fight AI — Sitemap, Screen Matrix (S01–S64) & Technical Architecture

> **Tagline:** Don't Accept Rejection. Understand Your Rights.  
> **Primary Market:** India (English & Tamil) | **Demo Claim:** `CFA-2026-000123` (`₹2,00,000`, Sunrise Multispeciality Hospital — DEMO DATA)  
> **Important Boundary:** Claim Fight AI provides structured document analysis and appeal preparation assistance only. It never issues insurance approval decisions, legal advice, or approval probability predictions.

---

## 1. High-Level System Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CLIENT LAYER (Flutter: Android & Web)                │
│  Material 3 • Riverpod • GoRouter • Dio • Secure Storage • EN/TA L10n  │
└───────────────────────────────────┬─────────────────────────────────────┘
                                    │ HTTPS / REST + JWT (Bearer)
┌───────────────────────────────────▼─────────────────────────────────────┐
│                    API GATEWAY & CORE BACKEND (FastAPI)                 │
│  Auth (Argon2id + JWT) • Ownership RBAC • Rate Limiting • Validation   │
├─────────────────┬─────────────────┬─────────────────┬───────────────────┤
│ Document Engine │ RAG & Retrieval │ AI Intelligence │ Appeal & Tracking │
│ PyMuPDF + OCR   │ Chunking +      │ Gemini API      │ Generator, Review │
│ Page Metadata   │ pgvector        │ Grounded Schemas│ Readiness, FCM    │
└────────┬────────┴────────┬────────┴────────┬────────┴────────┬──────────┘
         │                 │                 │                 │
┌────────▼─────────────────▼─────────────────▼─────────────────▼──────────┐
│                 DATA & STORAGE LAYER (PostgreSQL + pgvector)            │
│  24 Core Tables • Encrypted Document Store • Audit Logs • Reminders     │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 2. User Journeys (J01–J20)

| Journey ID | Journey Name | Screen Sequence |
| :--- | :--- | :--- |
| **J01** | New User Registration & Onboarding | `S01 → S03 → S04 → S07 → S08 → S09` |
| **J02** | Existing User Login | `S01 → S02 → (S05 → S06) → S09` |
| **J03** | Create a New Claim | `S09 / S13 → S14 → S15 → S16 → S17 → S18 → S19 → S20` |
| **J04** | Upload Policy & Rejection Letter | `S20 → S22 → S23 → S24 → S25` |
| **J05** | Upload Supporting Medical Documents | `S22 → S23 → S24 → S25 → S29` |
| **J06** | Review OCR Extracted Information | `S25 → S26 → S27 → S28` |
| **J07** | Analyse Claim Rejection | `S20 → S31 → S32 → S33` |
| **J08** | Verify Relevant Policy Clauses | `S32 → S34 → S35` |
| **J09** | Detect Policy-Rejection Conflicts | `S32 → S36` |
| **J10** | Identify Missing Evidence | `S30 / S32 → S37 → S43` |
| **J11** | Review Financial Details | `S32 → S38 → S39` |
| **J12** | Check Appeal Readiness | `S40 → S41` |
| **J13** | Organise Supporting Evidence | `S40 → S42 → S43` |
| **J14** | Generate Appeal Letter | `S40 → S44 → S45 → S46` |
| **J15** | Review & Improve Appeal Draft | `S46 → S47 → S48 → S49` |
| **J16** | Finalise & Download Appeal Letter | `S49 → S50 → S51` |
| **J17** | Record Appeal Submission | `S52 → S53` |
| **J18** | Set Follow-up Reminders | `S52 → S54 → S11` |
| **J19** | Track Appeal Journey | `S20 → S52 → S55 → S56 → S57` |
| **J20** | Review Previous Claims & Case History | `S13 → S20 → S21` |

---

## 3. Complete Screen Inventory & Implementation Matrix (S01–S64)

### Phase 2: Authentication & Onboarding (S01–S08)
| ID | Screen Name | Route | Flutter Module | Primary APIs |
| :--- | :--- | :--- | :--- | :--- |
| **S01** | Welcome / Landing Screen | `/` | `features/onboarding/welcome_screen.dart` | Public |
| **S02** | Login Screen | `/login` | `features/authentication/login_screen.dart` | `POST /auth/login` |
| **S03** | Registration Screen | `/register` | `features/authentication/register_screen.dart` | `POST /auth/register` |
| **S04** | Email / OTP Verification Screen | `/verify` | `features/authentication/verify_screen.dart` | `POST /auth/verify` |
| **S05** | Forgot Password Screen | `/forgot-password` | `features/authentication/forgot_password_screen.dart` | `POST /auth/forgot-password` |
| **S06** | Reset Password Screen | `/reset-password` | `features/authentication/reset_password_screen.dart` | `POST /auth/reset-password` |
| **S07** | Onboarding Screen | `/onboarding` | `features/onboarding/onboarding_screen.dart` | `PATCH /users/me` |
| **S08** | Language Selection Screen | `/language` | `features/onboarding/language_screen.dart` | `PATCH /users/me` |

### Phase 3: Dashboard & Claim Management (S09–S21)
| ID | Screen Name | Route | Flutter Module | Primary APIs |
| :--- | :--- | :--- | :--- | :--- |
| **S09** | Main Dashboard | `/dashboard` | `features/dashboard/dashboard_screen.dart` | `GET /claims`, `GET /notifications` |
| **S10** | User Profile Overview | `/profile-overview` | `features/profile/profile_overview_screen.dart` | `GET /users/me` |
| **S11** | Notification Center | `/notifications` | `features/notifications/notifications_screen.dart` | `GET /notifications`, `PATCH /notifications/{id}` |
| **S12** | Help and Support Center | `/support` | `features/support/support_center_screen.dart` | Static + FAQ |
| **S13** | My Claims Screen | `/claims` | `features/claims/claims_list_screen.dart` | `GET /claims` |
| **S14** | New Claim Introduction | `/claims/new` | `features/claims/new_claim_intro_screen.dart` | — |
| **S15** | Claim Information Form | `/claims/new/info` | `features/claims/claim_info_form_screen.dart` | Draft state |
| **S16** | Insurance Policy Information Form | `/claims/new/policy` | `features/claims/policy_info_form_screen.dart` | Draft state |
| **S17** | Rejection Information Form | `/claims/new/rejection` | `features/claims/rejection_info_form_screen.dart` | Draft state |
| **S18** | Claim Review and Confirmation | `/claims/new/review` | `features/claims/claim_review_screen.dart` | `POST /claims` |
| **S19** | Claim Creation Success Screen | `/claims/new/success` | `features/claims/claim_success_screen.dart` | `GET /claims/{id}` |
| **S20** | Claim Detail Overview | `/claims/:id` | `features/claims/claim_detail_screen.dart` | `GET /claims/{id}` |
| **S21** | Claim Case History Screen | `/claims/:id/history` | `features/claims/claim_history_screen.dart` | `GET /claims/{id}/history` |

### Phase 4: Document Management (S22–S30)
| ID | Screen Name | Route | Flutter Module | Primary APIs |
| :--- | :--- | :--- | :--- | :--- |
| **S22** | Document Upload Center | `/claims/:id/documents/upload` | `features/documents/upload_center_screen.dart` | `POST /claims/{id}/documents` |
| **S23** | Document Category Selection | `/claims/:id/documents/category` | `features/documents/category_select_screen.dart` | Local + Upload |
| **S24** | Multi-document Upload Progress | `/claims/:id/documents/progress` | `features/documents/upload_progress_screen.dart` | `POST /claims/{id}/documents` |
| **S25** | Document Processing Status | `/claims/:id/documents/status` | `features/documents/processing_status_screen.dart` | `GET /claims/{id}/documents` |
| **S26** | Extracted Document Information | `/documents/:docId/extracted` | `features/documents/extracted_info_screen.dart` | `GET /documents/{docId}` |
| **S27** | Document Preview / PDF Viewer | `/documents/:docId/preview` | `features/documents/document_preview_screen.dart` | `GET /documents/{docId}/preview` |
| **S28** | Document Validation and Correction | `/documents/:docId/validate` | `features/documents/document_validation_screen.dart` | `PATCH /documents/{docId}/fields` |
| **S29** | Document Library | `/claims/:id/documents` | `features/documents/document_library_screen.dart` | `GET /claims/{id}/documents` |
| **S30** | Missing Documents Screen | `/claims/:id/documents/missing` | `features/documents/missing_documents_screen.dart` | `GET /claims/{id}/missing-evidence` |

### Phase 5: AI Analysis (S31–S39)
| ID | Screen Name | Route | Flutter Module | Primary APIs |
| :--- | :--- | :--- | :--- | :--- |
| **S31** | AI Analysis Processing Screen | `/claims/:id/analysis/run` | `features/analysis/analysis_processing_screen.dart` | `POST /claims/{id}/analysis` |
| **S32** | AI Rejection Analysis Overview | `/claims/:id/analysis` | `features/analysis/rejection_overview_screen.dart` | `GET /claims/{id}/analysis` |
| **S33** | Rejection Reason Detailed Explanation | `/claims/:id/analysis/rejection` | `features/analysis/rejection_detail_screen.dart` | `GET /claims/{id}/rejection-analysis` |
| **S34** | Policy Clause Verification | `/claims/:id/analysis/policy` | `features/policy_verification/policy_verification_screen.dart` | `GET /claims/{id}/policy-references` |
| **S35** | Policy Page Reference Viewer | `/claims/:id/analysis/policy/page` | `features/policy_verification/policy_page_viewer_screen.dart` | `GET /documents/{docId}/preview` |
| **S36** | Policy-Rejection Conflict Detector | `/claims/:id/analysis/conflicts` | `features/conflict_detection/conflict_detector_screen.dart` | `GET /claims/{id}/conflicts` |
| **S37** | Medical Evidence Comparison | `/claims/:id/analysis/evidence` | `features/analysis/medical_evidence_comparison_screen.dart` | `GET /claims/{id}/evidence` |
| **S38** | Medical Bill & Financial Breakdown | `/claims/:id/analysis/financial` | `features/analysis/financial_breakdown_screen.dart` | `GET /claims/{id}/financial-analysis` |
| **S39** | AI Findings & Recommendations | `/claims/:id/analysis/findings` | `features/analysis/findings_recommendations_screen.dart` | `GET /claims/{id}/analysis` |

### Phase 6: Appeal Preparation (S40–S51)
| ID | Screen Name | Route | Flutter Module | Primary APIs |
| :--- | :--- | :--- | :--- | :--- |
| **S40** | Appeal Preparation Overview | `/claims/:id/appeal` | `features/appeal_generator/appeal_overview_screen.dart` | `GET /claims/{id}/readiness` |
| **S41** | AI Appeal Readiness Scorecard | `/claims/:id/readiness` | `features/readiness/readiness_scorecard_screen.dart` | `POST / GET /claims/{id}/readiness` |
| **S42** | Evidence Organisation Workspace | `/claims/:id/evidence` | `features/evidence/evidence_workspace_screen.dart` | `GET / POST /claims/{id}/evidence` |
| **S43** | Missing Evidence Checklist | `/claims/:id/evidence/missing` | `features/evidence/missing_evidence_checklist_screen.dart` | `GET /claims/{id}/missing-evidence` |
| **S44** | Appeal Letter Generation Setup | `/claims/:id/appeal/setup` | `features/appeal_generator/appeal_setup_screen.dart` | `POST /claims/{id}/appeals/generate` |
| **S45** | AI Appeal Letter Generator | `/claims/:id/appeal/generating` | `features/appeal_generator/appeal_generating_screen.dart` | `POST /claims/{id}/appeals/generate` |
| **S46** | Generated Appeal Letter Preview | `/appeals/:appealId/preview` | `features/appeal_generator/appeal_preview_screen.dart` | `GET /appeals/{appealId}` |
| **S47** | Appeal Draft Editor | `/appeals/:appealId/edit` | `features/appeal_generator/appeal_editor_screen.dart` | `PATCH /appeals/{appealId}` |
| **S48** | AI Appeal Draft Reviewer | `/appeals/:appealId/review-run` | `features/appeal_reviewer/appeal_reviewer_screen.dart` | `POST /appeals/{appealId}/review` |
| **S49** | Appeal Review Results | `/appeals/:appealId/review` | `features/appeal_reviewer/appeal_review_results_screen.dart` | `GET /appeals/{appealId}/review` |
| **S50** | Final Appeal Verification | `/appeals/:appealId/verify` | `features/appeal_generator/final_verification_screen.dart` | `GET /appeals/{appealId}` |
| **S51** | Appeal Document Export / Download Success | `/appeals/:appealId/export` | `features/appeal_generator/export_success_screen.dart` | `POST /appeals/{appealId}/export` |

### Phase 7: Tracking (S52–S57)
| ID | Screen Name | Route | Flutter Module | Primary APIs |
| :--- | :--- | :--- | :--- | :--- |
| **S52** | Complete Appeal Journey Tracker | `/claims/:id/tracking` | `features/tracking/journey_tracker_screen.dart` | `GET /claims/{id}/tracking` |
| **S53** | Appeal Submission Record | `/claims/:id/tracking/submission` | `features/tracking/submission_record_screen.dart` | `POST /claims/{id}/tracking/submission` |
| **S54** | Follow-up Reminder Setup | `/claims/:id/tracking/reminders/new` | `features/tracking/reminder_setup_screen.dart` | `POST /claims/{id}/tracking/reminders` |
| **S55** | Follow-up Activity History | `/claims/:id/tracking/history` | `features/tracking/activity_history_screen.dart` | `GET /claims/{id}/tracking` |
| **S56** | Appeal Status Update | `/claims/:id/tracking/status` | `features/tracking/status_update_screen.dart` | `POST /claims/{id}/tracking/events` |
| **S57** | Case Closure / Completion Summary | `/claims/:id/tracking/closure` | `features/tracking/case_closure_screen.dart` | `PATCH /claims/{id}` |

### Phase 8: Account & Settings (S58–S64)
| ID | Screen Name | Route | Flutter Module | Primary APIs |
| :--- | :--- | :--- | :--- | :--- |
| **S58** | User Profile & Personal Information | `/account/profile` | `features/profile/user_profile_screen.dart` | `GET / PATCH /users/me` |
| **S59** | Account Settings | `/account/settings` | `features/settings/account_settings_screen.dart` | `GET / PATCH /users/me` |
| **S60** | Language & Accessibility Settings | `/account/language` | `features/settings/language_accessibility_screen.dart` | `PATCH /users/me` |
| **S61** | Privacy & Security Settings | `/account/privacy` | `features/settings/privacy_security_screen.dart` | `DELETE /users/me` |
| **S62** | Notification Preferences | `/account/notifications` | `features/settings/notification_preferences_screen.dart` | `PATCH /users/me` |
| **S63** | Help / FAQ | `/account/faq` | `features/support/faq_screen.dart` | Static |
| **S64** | About & Legal Information | `/account/legal` | `features/support/legal_info_screen.dart` | Static |

---

## 4. Readiness Scoring Rules (Total = 100 Points)

> **Disclaimer:** Measures document and appeal preparation completeness only. Never represents insurer approval probability.

| Category | Max Points | Scoring Criteria |
| :--- | :---: | :--- |
| **Document Completeness** | **20** | Policy PDF uploaded (7) + Rejection Letter uploaded (7) + Hospital Final Bill & Discharge Summary uploaded (6) |
| **Policy Evidence** | **20** | Policy indexed in RAG (8) + Relevant clauses retrieved with page numbers (12) |
| **Rejection Reason Clarity** | **15** | Primary rejection reason extracted (8) + User confirmed extracted reason (7) |
| **Medical Evidence** | **20** | Discharge summary / medical report verified (10) + Prescriptions & diagnostics matched (10) |
| **Missing Information Assessment** | **15** | All requested items in rejection letter accounted for or explicitly marked unavailable (15) |
| **Inconsistency Assessment** | **10** | Policy-rejection comparison run (5) + User reviewed conflict findings (5) |

- **Ready for Review:** `80–100`
- **More Evidence Needed:** `50–79`
- **Information Incomplete:** `0–49`
