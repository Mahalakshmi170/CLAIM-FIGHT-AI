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
- PostgreSQL (Supabase)
- Supabase Storage for private claim documents

### Development Tools
- Visual Studio Code
- Git
- GitHub

### Hosting
- Firebase Hosting (Flutter Web)
- Render (FastAPI)

## 🏗️ System Architecture

The application follows a frontend-backend architecture.

1. Flutter provides the user interface.
2. FastAPI handles backend requests and application logic.
3. PostgreSQL stores application data; SQLite remains available for local development.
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

### Production deployment

The repository includes a Render Blueprint in `render.yaml`. It uses
`backend/` as the service root, installs `backend/requirements.txt`, runs
Uvicorn on Render's `$PORT`, checks `/health`, and disables automatic deploys.
The Blueprint marks credentials and origin configuration as manual values;
enter them in Render's protected environment settings, not in this file or Git.

Set these Render environment variables before starting the service:

- `APP_ENV`: `production` (set by the Blueprint).
- `DATABASE_URL`: Supabase PostgreSQL connection string.
- `SUPABASE_URL` and `SUPABASE_SECRET_KEY`: Supabase project URL and server-only
  secret key. Never put the secret key in Flutter or source control.
- `JWT_SECRET`: privately generated random value of at least 32 characters.
- `ALLOWED_ORIGINS`: comma-separated, explicit HTTPS origins for the deployed
  Flutter site; do not include localhost or `*`.

Supabase Storage uses the `claim-documents` bucket by default; create that
private bucket before handling documents. `SUPABASE_STORAGE_BUCKET` can override
the bucket name if configured in the backend environment. Back up PostgreSQL
using the database provider's supported backup process.

After creating the Render service and obtaining its HTTPS URL, build Flutter
with that URL (do not use the local default in a deployed build), then deploy
Hosting from the `app/` directory:

```powershell
Set-Location C:\Users\Mahalakshmi\Desktop\claim_fight_ai\app
flutter pub get
flutter analyze
flutter test
$apiUrl = Read-Host "Enter the HTTPS URL shown by Render"
if ($apiUrl -notmatch '^https://[^/]+/?$') { throw "Enter the Render HTTPS origin without a path." }
$apiUrl = $apiUrl.TrimEnd('/')
flutter build web --release "--dart-define=API_BASE_URL=$apiUrl"
firebase.cmd deploy --only hosting --project claim-fight-ai-e1186
```

In Render, create the service from the repository's Blueprint and enter the
secret values privately when prompted. Before the first deploy, set
`ALLOWED_ORIGINS` to the exact HTTPS origin shown by Firebase Hosting (no
trailing path). If the Firebase site does not exist yet, confirm its domain in
the Firebase console first. After Render provides its HTTPS URL, run the
commands above, then test browser API calls. If the Firebase CLI asks for
authentication, run `firebase.cmd login` and finish the browser sign-in before
retrying the deploy command.
The local `.firebaserc` currently selects `claim-fight-ai-e1186`; verify that
this is the Firebase project you intend to use and that the CLI is authenticated
before running the deploy command. The deploy command is provided for the
operator; this assistant has not deployed or changed any cloud resource.

The API uses its own one-hour HMAC-signed bearer tokens; it is not integrated
with Firebase Authentication. Registration currently has a fixed demo OTP
that is not delivered by SMS or email, and password reset is unavailable.
Complete and test real account-verification and recovery flows before
production use with real users or claim documents.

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