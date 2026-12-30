# CLAIM FIGHT AI ⚔️

### AI-Powered Health Insurance Claim Analysis and Appeal Management System

**Tagline:** Don't Accept Rejection. Understand Your Rights.

## 📌 About the Project

Claim Fight AI is a health insurance claim analysis and appeal management system designed to help users understand rejected or partially approved health insurance claims.

The system allows users to upload claim-related documents, analyze rejection reasons, identify missing evidence, review relevant policy information, and prepare appeal letters.

It aims to make the insurance claim appeal preparation process easier and more organized.

## 🎯 Objectives

- Understand health insurance claim rejection reasons.
- Analyze uploaded claim-related documents.
- Identify missing documents and evidence gaps.
- Review policy-related information.
- Generate structured appeal letter drafts.
- Track claim preparation and appeal progress.

## ✨ Key Features

- User-friendly claim workspace.
- Claim document upload and management.
- Document classification and selectable-text extraction from PDFs and UTF-8 text files; scanned/image-only files are flagged because OCR is not enabled.
- Document-based rejection analysis with a transparent deterministic fallback status.
- Missing document identification.
- Policy clause review.
- Appeal letter draft generation.
- Claim readiness assessment.
- Claim tracking and status management.
- English and Tamil language support.

The current analysis uses deterministic rules over extracted document text; an
external AI provider adapter is not implemented. Results identify when this
fallback is in use. Readiness is a document-preparation measure, not a chance of
claim approval. OCR is not enabled, so scanned or image-only documents are
reported as unavailable for text analysis.

Claim status changes and appeal submissions are recorded only from user input;
submission references remain optional until issued by the insurer/TPA. The app
does not generate insurer updates. Notification and language preferences are
stored per account. Email preference is persisted, but outbound email delivery
is not implemented.

## 🛠️ Technology Stack

### Frontend
- Flutter
- Dart

### Backend
- Python
- FastAPI
- SQLite

### Development Tools
- Visual Studio Code
- Git
- GitHub

## 🏗️ System Architecture

The application follows a frontend-backend architecture.

1. Flutter provides the user interface.
2. FastAPI handles backend requests and application logic.
3. SQLite stores application data.
4. Document analysis processes uploaded claim documents.
5. The appeal preparation module generates structured draft content.

## 🚀 Project Setup

### Prerequisites

- Flutter SDK
- Python
- Visual Studio Code
- Git

### Run the Backend

Open the project folder and navigate to the backend directory:

```bash
cd backend
```

Install dependencies:

```bash
pip install -r requirements.txt
```

Start the backend server:

```bash
uvicorn main:app --reload --host 127.0.0.1 --port 8000
```

### Run the Flutter Application

Open another terminal:

```bash
cd app
```

Get Flutter dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

Flutter uses `http://127.0.0.1:8000` by default. Override the backend URL with
`--dart-define=API_BASE_URL=<url>` when needed. For Android emulators, use the
emulator host (for example `http://10.0.2.2:8000`) for local development. Use
an HTTPS URL for deployed environments; the Android release configuration does
not enable cleartext traffic.
Release artifacts require a privately managed release signing key; the project
does not sign release builds with the debug key.

### Production configuration

The backend's development-only signing secret is not suitable for deployment.
Set `APP_ENV=production`, a randomly generated `JWT_SECRET` of at least 32
characters, and a comma-separated `ALLOWED_ORIGINS` list containing only
explicit HTTPS origins. Production startup rejects missing or local origins
and a missing/default/short secret. Configure `DATABASE_URL` and
`DOCUMENT_STORAGE` to persistent deployment paths as well. Keep secrets
outside source control and persist/backup the database and uploaded files.

PowerShell example (replace the sample origin with the deployed Flutter web
origin and provide a privately generated secret):

```powershell
$env:APP_ENV = "production"
$env:JWT_SECRET = "<random-secret-of-at-least-32-characters>"
$env:ALLOWED_ORIGINS = "https://claims.example.com"
$env:DATABASE_URL = "sqlite:///C:/claim-fight-data/claim_fight.db"
$env:DOCUMENT_STORAGE = "C:/claim-fight-data/documents"
Set-Location backend
python -m uvicorn main:app --host 0.0.0.0 --port 8000
```

The API currently issues one-hour HMAC-signed bearer tokens; it does not use a
third-party OAuth or identity provider. Registration's displayed OTP is a
fixed demo code and is not delivered by SMS or email. Replace that demo
verification flow before real-world deployment.

## 🔐 Privacy and Data Protection

- Local database files are excluded from Git tracking.
- Uploaded claim documents are excluded from Git tracking.
- Environment files and secrets should not be committed.
- Users should avoid uploading sensitive personal documents to untrusted environments.

## ⚠️ Disclaimer

Claim Fight AI is an assistance tool for understanding health insurance claim documents and preparing appeal drafts.

It does not guarantee claim approval, provide legal advice, or replace professional insurance or legal consultation.

The final decision regarding an insurance claim is made by the respective insurance company.

Demo and synthetic documents are intended for testing and demonstration purposes only.

## 👩‍💻 Developer

**Mahalakshmi M.**

B.E. Computer Science and Engineering  
Mailam Engineering College

## 📄 Project Status

Under Development.