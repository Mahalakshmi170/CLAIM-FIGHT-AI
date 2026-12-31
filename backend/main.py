import hashlib
import hmac
from datetime import datetime, timezone
from io import BytesIO
import os
import re
import secrets
import sqlite3
import time
import mimetypes
from pathlib import Path
from typing import Literal, Optional

from fastapi import Depends, FastAPI, Header, HTTPException, UploadFile, File, Form, Response
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from pypdf import PdfReader
from pypdf.errors import PdfReadError
from dotenv import load_dotenv

try:
    from .supabase_storage import upload_object, download_object, delete_object, SupabaseStorageError
except ImportError:
    from supabase_storage import upload_object, download_object, delete_object, SupabaseStorageError

BASE_DIR = Path(__file__).resolve().parent
load_dotenv(BASE_DIR / ".env")
DATABASE_URL = os.getenv("DATABASE_URL", f"sqlite:///{BASE_DIR / 'claim_fight.db'}")
IS_POSTGRES = DATABASE_URL.startswith(("postgresql://", "postgres://"))
DB_PATH = (
    None
    if IS_POSTGRES
    else Path(DATABASE_URL.removeprefix("sqlite:///"))
)

try:
    from .database import connect_postgres
except ImportError:
    from database import connect_postgres

APP_ENV = os.getenv("APP_ENV", "development").strip().lower()
if APP_ENV not in {"development", "test", "production"}:
    raise RuntimeError("APP_ENV must be development, test, or production.")
_DEFAULT_JWT_SECRET = "development-only-change-me"
_configured_jwt_secret = os.getenv("JWT_SECRET")
if APP_ENV == "production":
    if (
        not os.getenv("DATABASE_URL")
        or not IS_POSTGRES
        or not os.getenv("SUPABASE_URL")
        or not os.getenv("SUPABASE_SECRET_KEY", "").startswith("sb_secret_")
    ):
        raise RuntimeError(
            "Production requires PostgreSQL DATABASE_URL and valid Supabase Storage configuration."
        )
    if (
        not _configured_jwt_secret
        or _configured_jwt_secret == _DEFAULT_JWT_SECRET
        or len(_configured_jwt_secret) < 32
        or len(set(_configured_jwt_secret)) < 12
    ):
        raise RuntimeError(
            "Production requires a JWT_SECRET of at least 32 characters."
        )
    _configured_origins = os.getenv("ALLOWED_ORIGINS", "")
    if not _configured_origins.strip():
        raise RuntimeError("Production requires explicit ALLOWED_ORIGINS.")
    ALLOWED_ORIGINS = [
        origin.strip() for origin in _configured_origins.split(",") if origin.strip()
    ]
    if not ALLOWED_ORIGINS or any(
        not origin.startswith("https://")
        or origin == "*"
        or "localhost" in origin.lower()
        or "127.0.0.1" in origin
        for origin in ALLOWED_ORIGINS
    ):
        raise RuntimeError(
            "Production ALLOWED_ORIGINS must contain explicit HTTPS non-local origins."
        )
else:
    ALLOWED_ORIGINS = os.getenv(
        "ALLOWED_ORIGINS",
        "http://localhost:3000,http://localhost:5173,http://127.0.0.1:8080,http://localhost:8080",
    ).split(",")
JWT_SECRET = _configured_jwt_secret or _DEFAULT_JWT_SECRET
DOCUMENT_STORAGE = Path(os.getenv("DOCUMENT_STORAGE", BASE_DIR / "document_storage"))
DOCUMENT_STORAGE.mkdir(parents=True, exist_ok=True)

app = FastAPI(title="CLAIM FIGHT AI API", version="1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=[origin.strip() for origin in ALLOWED_ORIGINS],
    allow_origin_regex=(
        None
        if APP_ENV == "production"
        else r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$"
    ),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


def get_db():
    if IS_POSTGRES:
        connection = connect_postgres(DATABASE_URL)
    else:
        connection = sqlite3.connect(DB_PATH, check_same_thread=False)
        connection.row_factory = sqlite3.Row

    try:
        yield connection
    finally:
        connection.close()


def _serialize_timestamp(value: datetime) -> str:
    if value.tzinfo is None:
        value = value.replace(tzinfo=timezone.utc)
    else:
        value = value.astimezone(timezone.utc)
    return value.isoformat(timespec="seconds").replace("+00:00", "Z")


def _record_claim_event(
    db,
    *,
    claim_id: str,
    owner_id: str,
    title: str,
    detail: str,
    event_type: str,
    occurred_at: Optional[datetime] = None,
    status: Optional[str] = None,
    create_notification: bool = True,
) -> str:
    event_id = f"EVT-{secrets.token_hex(8)}"
    timestamp = _serialize_timestamp(
        occurred_at or datetime.now(timezone.utc)
    )
    db.execute(
        "INSERT INTO claim_events "
        "(id, claim_id, owner_id, title, detail, created_at, event_type, status) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
        (
            event_id,
            claim_id,
            owner_id,
            title,
            detail,
            timestamp,
            event_type,
            status,
        ),
    )
    if create_notification:
        preferences = db.execute(
            "SELECT app_notifications FROM user_preferences WHERE owner_id = ?",
            (owner_id,),
        ).fetchone()
        if preferences is None or preferences["app_notifications"]:
            db.execute(
                "INSERT INTO notifications "
                "(id, owner_id, claim_id, event_id, title, detail, created_at) "
                "VALUES (?, ?, ?, ?, ?, ?, ?)",
                (
                    f"NTF-{secrets.token_hex(8)}",
                    owner_id,
                    claim_id,
                    event_id,
                    title,
                    detail,
                    timestamp,
                ),
            )
    return event_id


def _init_sqlite_db():
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    with sqlite3.connect(DB_PATH) as connection:
        connection.executescript(
            """
            CREATE TABLE IF NOT EXISTS users (
                id TEXT PRIMARY KEY,
                email TEXT UNIQUE NOT NULL,
                password_hash TEXT NOT NULL,
                full_name TEXT NOT NULL,
                role TEXT NOT NULL DEFAULT 'policyholder',
                created_at TEXT NOT NULL
            );
            CREATE TABLE IF NOT EXISTS claims (
                id TEXT PRIMARY KEY,
                owner_id TEXT NOT NULL,
                hospital_name TEXT,
                insurer_name TEXT,
                policy_number TEXT,
                claimed_amount INTEGER NOT NULL DEFAULT 0,
                approved_amount INTEGER NOT NULL DEFAULT 0,
                status TEXT NOT NULL,
                rejection_summary TEXT,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                FOREIGN KEY(owner_id) REFERENCES users(id)
            );
            CREATE TABLE IF NOT EXISTS documents (
                id TEXT PRIMARY KEY,
                claim_id TEXT NOT NULL,
                owner_id TEXT NOT NULL,
                name TEXT NOT NULL,
                category TEXT NOT NULL,
                size_bytes INTEGER NOT NULL,
                status TEXT NOT NULL,
                created_at TEXT NOT NULL,
                storage_path TEXT,
                extracted_text TEXT,
                extraction_status TEXT NOT NULL DEFAULT 'unknown',
                FOREIGN KEY(claim_id) REFERENCES claims(id),
                FOREIGN KEY(owner_id) REFERENCES users(id)
            );
            CREATE TABLE IF NOT EXISTS appeal_drafts (
                id TEXT PRIMARY KEY,
                claim_id TEXT NOT NULL,
                owner_id TEXT NOT NULL,
                content TEXT NOT NULL,
                approved INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                FOREIGN KEY(claim_id) REFERENCES claims(id),
                FOREIGN KEY(owner_id) REFERENCES users(id)
            );
            CREATE TABLE IF NOT EXISTS claim_events (
                id TEXT PRIMARY KEY,
                claim_id TEXT NOT NULL,
                owner_id TEXT NOT NULL,
                title TEXT NOT NULL,
                detail TEXT,
                created_at TEXT NOT NULL,
                FOREIGN KEY(claim_id) REFERENCES claims(id),
                FOREIGN KEY(owner_id) REFERENCES users(id)
            );
            CREATE TABLE IF NOT EXISTS claim_submissions (
                id TEXT PRIMARY KEY,
                claim_id TEXT NOT NULL,
                owner_id TEXT NOT NULL,
                submitted_at TEXT NOT NULL,
                submission_method TEXT NOT NULL,
                insurer_name TEXT NOT NULL,
                reference_number TEXT,
                created_at TEXT NOT NULL,
                FOREIGN KEY(claim_id) REFERENCES claims(id),
                FOREIGN KEY(owner_id) REFERENCES users(id)
            );
            CREATE TABLE IF NOT EXISTS notifications (
                id TEXT PRIMARY KEY,
                owner_id TEXT NOT NULL,
                claim_id TEXT,
                event_id TEXT,
                title TEXT NOT NULL,
                detail TEXT NOT NULL DEFAULT '',
                created_at TEXT NOT NULL,
                is_read INTEGER NOT NULL DEFAULT 0,
                FOREIGN KEY(owner_id) REFERENCES users(id),
                FOREIGN KEY(claim_id) REFERENCES claims(id),
                FOREIGN KEY(event_id) REFERENCES claim_events(id)
            );
            CREATE TABLE IF NOT EXISTS user_preferences (
                owner_id TEXT PRIMARY KEY,
                email_notifications INTEGER NOT NULL DEFAULT 1,
                app_notifications INTEGER NOT NULL DEFAULT 1,
                language TEXT NOT NULL DEFAULT 'en',
                updated_at TEXT NOT NULL,
                FOREIGN KEY(owner_id) REFERENCES users(id)
            );
            """
        )
        event_columns = {
            row[1]
            for row in connection.execute("PRAGMA table_info(claim_events)").fetchall()
        }
        if "event_type" not in event_columns:
            connection.execute(
                "ALTER TABLE claim_events ADD COLUMN "
                "event_type TEXT NOT NULL DEFAULT 'activity'"
            )
        if "status" not in event_columns:
            connection.execute("ALTER TABLE claim_events ADD COLUMN status TEXT")
        columns = {
            row[1]
            for row in connection.execute("PRAGMA table_info(documents)").fetchall()
        }
        if "storage_path" not in columns:
            connection.execute(
                "ALTER TABLE documents ADD COLUMN storage_path TEXT"
            )
        if "extracted_text" not in columns:
            connection.execute(
                "ALTER TABLE documents ADD COLUMN extracted_text TEXT"
            )
        if "extraction_status" not in columns:
            connection.execute(
                "ALTER TABLE documents ADD COLUMN "
                "extraction_status TEXT NOT NULL DEFAULT 'unknown'"
            )
        connection.execute(
            "CREATE INDEX IF NOT EXISTS idx_claim_events_owner_claim_created "
            "ON claim_events(owner_id, claim_id, created_at)"
        )
        connection.execute(
            "CREATE INDEX IF NOT EXISTS idx_claim_submissions_owner_claim "
            "ON claim_submissions(owner_id, claim_id, submitted_at)"
        )
        connection.execute(
            "CREATE INDEX IF NOT EXISTS idx_notifications_owner_created "
            "ON notifications(owner_id, created_at)"
        )


def _init_postgres_db():
    connection = connect_postgres(DATABASE_URL)

    statements = [
        """CREATE TABLE IF NOT EXISTS users (
            id TEXT PRIMARY KEY,
            email TEXT UNIQUE NOT NULL,
            password_hash TEXT NOT NULL,
            full_name TEXT NOT NULL,
            role TEXT NOT NULL DEFAULT 'policyholder',
            created_at TEXT NOT NULL
        )""",
        """CREATE TABLE IF NOT EXISTS claims (
            id TEXT PRIMARY KEY,
            owner_id TEXT NOT NULL REFERENCES users(id),
            hospital_name TEXT,
            insurer_name TEXT,
            policy_number TEXT,
            claimed_amount INTEGER NOT NULL DEFAULT 0,
            approved_amount INTEGER NOT NULL DEFAULT 0,
            status TEXT NOT NULL,
            rejection_summary TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
        )""",
        """CREATE TABLE IF NOT EXISTS documents (
            id TEXT PRIMARY KEY,
            claim_id TEXT NOT NULL REFERENCES claims(id),
            owner_id TEXT NOT NULL REFERENCES users(id),
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            size_bytes INTEGER NOT NULL,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL,
            storage_path TEXT,
            extracted_text TEXT,
            extraction_status TEXT NOT NULL DEFAULT 'unknown'
        )""",
        """CREATE TABLE IF NOT EXISTS appeal_drafts (
            id TEXT PRIMARY KEY,
            claim_id TEXT NOT NULL REFERENCES claims(id),
            owner_id TEXT NOT NULL REFERENCES users(id),
            content TEXT NOT NULL,
            approved INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
        )""",
        """CREATE TABLE IF NOT EXISTS claim_events (
            id TEXT PRIMARY KEY,
            claim_id TEXT NOT NULL REFERENCES claims(id),
            owner_id TEXT NOT NULL REFERENCES users(id),
            title TEXT NOT NULL,
            detail TEXT,
            created_at TEXT NOT NULL,
            event_type TEXT NOT NULL DEFAULT 'activity',
            status TEXT
        )""",
        """CREATE TABLE IF NOT EXISTS claim_submissions (
            id TEXT PRIMARY KEY,
            claim_id TEXT NOT NULL REFERENCES claims(id),
            owner_id TEXT NOT NULL REFERENCES users(id),
            submitted_at TEXT NOT NULL,
            submission_method TEXT NOT NULL,
            insurer_name TEXT NOT NULL,
            reference_number TEXT,
            created_at TEXT NOT NULL
        )""",
        """CREATE TABLE IF NOT EXISTS notifications (
            id TEXT PRIMARY KEY,
            owner_id TEXT NOT NULL REFERENCES users(id),
            claim_id TEXT REFERENCES claims(id),
            event_id TEXT REFERENCES claim_events(id),
            title TEXT NOT NULL,
            detail TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL,
            is_read INTEGER NOT NULL DEFAULT 0
        )""",
        """CREATE TABLE IF NOT EXISTS user_preferences (
            owner_id TEXT PRIMARY KEY REFERENCES users(id),
            email_notifications INTEGER NOT NULL DEFAULT 1,
            app_notifications INTEGER NOT NULL DEFAULT 1,
            language TEXT NOT NULL DEFAULT 'en',
            updated_at TEXT NOT NULL
        )""",
        "ALTER TABLE claim_events ADD COLUMN IF NOT EXISTS event_type TEXT NOT NULL DEFAULT 'activity'",
        "ALTER TABLE claim_events ADD COLUMN IF NOT EXISTS status TEXT",
        "ALTER TABLE documents ADD COLUMN IF NOT EXISTS storage_path TEXT",
        "ALTER TABLE documents ADD COLUMN IF NOT EXISTS extracted_text TEXT",
        "ALTER TABLE documents ADD COLUMN IF NOT EXISTS extraction_status TEXT NOT NULL DEFAULT 'unknown'",
        "CREATE INDEX IF NOT EXISTS idx_claim_events_owner_claim_created ON claim_events(owner_id, claim_id, created_at)",
        "CREATE INDEX IF NOT EXISTS idx_claim_submissions_owner_claim ON claim_submissions(owner_id, claim_id, submitted_at)",
        "CREATE INDEX IF NOT EXISTS idx_notifications_owner_created ON notifications(owner_id, created_at)",
    ]

    try:
        for statement in statements:
            connection.execute(statement)
        connection.commit()
    except Exception:
        connection.close()
        raise

    connection.close()


def init_db():
    if IS_POSTGRES:
        _init_postgres_db()
    else:
        _init_sqlite_db()


init_db()


class RegisterRequest(BaseModel):
    email: str
    password: str = Field(min_length=8)
    full_name: str = Field(min_length=2)


class LoginRequest(BaseModel):
    email: str
    password: str


class ClaimRequest(BaseModel):
    hospital_name: str = Field(min_length=2)
    insurer_name: str = Field(min_length=2)
    policy_number: str = Field(min_length=2)
    claimed_amount: int = Field(ge=0)
    approved_amount: int = Field(default=0, ge=0)
    status: Literal["draft", "rejected"] = "draft"
    rejection_summary: Optional[str] = None


class AppealRequest(BaseModel):
    content: str = Field(min_length=20)


class ClaimStatusUpdateRequest(BaseModel):
    status: Literal[
        "draft",
        "documents_pending",
        "ready_for_submission",
        "submitted",
        "under_review",
        "additional_information_requested",
        "approved",
        "partially_approved",
        "rejected",
    ]
    description: str = Field(min_length=1, max_length=2000)
    occurred_at: Optional[datetime] = None


class SubmissionRequest(BaseModel):
    submitted_at: datetime
    submission_method: str = Field(min_length=1, max_length=120)
    insurer_name: str = Field(min_length=1, max_length=200)
    reference_number: Optional[str] = Field(default=None, max_length=200)


class AccountPreferencesRequest(BaseModel):
    email_notifications: bool
    app_notifications: bool
    language: Literal["en", "ta"]


def password_hash(password: str, salt: Optional[str] = None) -> str:
    salt = salt or secrets.token_hex(16)
    digest = hashlib.pbkdf2_hmac(
        "sha256",
        password.encode(),
        salt.encode(),
        120000,
    ).hex()
    return f"{salt}${digest}"


def verify_password(password: str, encoded: str) -> bool:
    try:
        salt, digest = encoded.split("$", 1)
        candidate = hashlib.pbkdf2_hmac(
            "sha256",
            password.encode(),
            salt.encode(),
            120000,
        ).hex()
        return hmac.compare_digest(candidate, digest)
    except ValueError:
        return False


def create_token(user_id: str) -> str:
    payload = f"{user_id}:{int(time.time()) + 3600}"
    signature = hmac.new(
        JWT_SECRET.encode(),
        payload.encode(),
        hashlib.sha256,
    ).hexdigest()
    return f"{payload}:{signature}"


def current_user(
    authorization: Optional[str] = Header(default=None),
    db=Depends(get_db),
) -> str:
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Authentication required")
    token = authorization.removeprefix("Bearer ").strip()
    try:
        payload, signature = token.rsplit(":", 1)
        user_id, expires = payload.rsplit(":", 1)
    except ValueError:
        raise HTTPException(status_code=401, detail="Invalid authentication token")
    expected = hmac.new(
        JWT_SECRET.encode(),
        payload.encode(),
        hashlib.sha256,
    ).hexdigest()
    if not hmac.compare_digest(signature, expected):
        raise HTTPException(status_code=401, detail="Invalid authentication token")
    try:
        expires_at = int(expires)
    except ValueError:
        raise HTTPException(
            status_code=401,
            detail="Invalid authentication token",
        )
    if expires_at <= int(time.time()):
        raise HTTPException(status_code=401, detail="Authentication token expired")
    row = db.execute("SELECT id FROM users WHERE id = ?", (user_id,)).fetchone()
    if row is None:
        raise HTTPException(status_code=401, detail="Unknown user")
    return user_id


@app.get("/health")
def health():
    return {"status": "ok", "ai_provider": os.getenv("AI_PROVIDER", "demo")}


@app.post("/auth/register")
def register(request: RegisterRequest, db=Depends(get_db)):
    existing = db.execute(
        "SELECT id FROM users WHERE email = ?",
        (request.email.lower(),),
    ).fetchone()
    if existing:
        raise HTTPException(status_code=409, detail="Email already registered")
    user_id = f"USR-{secrets.token_hex(8)}"
    db.execute(
        "INSERT INTO users (id, email, password_hash, full_name, role, created_at) "
        "VALUES (?, ?, ?, ?, 'policyholder', ?)",
        (
            user_id,
            request.email.lower(),
            password_hash(request.password),
            request.full_name.strip(),
            time.strftime("%Y-%m-%dT%H:%M:%SZ"),
        ),
    )
    db.commit()
    return {"access_token": create_token(user_id), "user_id": user_id}


@app.post("/auth/login")
def login(request: LoginRequest, db=Depends(get_db)):
    row = db.execute(
        "SELECT id, password_hash FROM users WHERE email = ?",
        (request.email.lower(),),
    ).fetchone()
    if row is None or not verify_password(request.password, row["password_hash"]):
        raise HTTPException(status_code=401, detail="Invalid email or password")
    return {"access_token": create_token(row["id"]), "user_id": row["id"]}


@app.get("/auth/me")
def get_current_user_profile(
    user_id: str = Depends(current_user),
    db=Depends(get_db),
):
    row = db.execute(
        "SELECT id, email, full_name, role, created_at FROM users WHERE id = ?",
        (user_id,),
    ).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="User not found")
    return dict(row)


@app.get("/account/preferences")
def get_account_preferences(
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    row = db.execute(
        "SELECT email_notifications, app_notifications, language "
        "FROM user_preferences WHERE owner_id = ?",
        (owner_id,),
    ).fetchone()
    if row is None:
        return {
            "email_notifications": True,
            "app_notifications": True,
            "language": "en",
        }
    return {
        "email_notifications": bool(row["email_notifications"]),
        "app_notifications": bool(row["app_notifications"]),
        "language": row["language"],
    }


@app.put("/account/preferences")
def update_account_preferences(
    request: AccountPreferencesRequest,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    db.execute(
        "INSERT INTO user_preferences "
        "(owner_id, email_notifications, app_notifications, language, updated_at) "
        "VALUES (?, ?, ?, ?, ?) "
        "ON CONFLICT(owner_id) DO UPDATE SET "
        "email_notifications = excluded.email_notifications, "
        "app_notifications = excluded.app_notifications, "
        "language = excluded.language, updated_at = excluded.updated_at",
        (
            owner_id,
            int(request.email_notifications),
            int(request.app_notifications),
            request.language,
            time.strftime("%Y-%m-%dT%H:%M:%SZ"),
        ),
    )
    db.commit()
    return {
        "email_notifications": request.email_notifications,
        "app_notifications": request.app_notifications,
        "language": request.language,
    }


@app.post("/claims")
def create_claim(
    request: ClaimRequest,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    year = time.strftime("%Y")
    claim_id = f"CFA-{year}-{secrets.randbelow(1000000):06d}"
    now = time.strftime("%Y-%m-%dT%H:%M:%SZ")
    db.execute(
        "INSERT INTO claims "
        "(id, owner_id, hospital_name, insurer_name, policy_number, claimed_amount, "
        "approved_amount, status, rejection_summary, created_at, updated_at) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
        (
            claim_id,
            owner_id,
            request.hospital_name,
            request.insurer_name,
            request.policy_number,
            request.claimed_amount,
            request.approved_amount,
            request.status,
            request.rejection_summary,
            now,
            now,
        ),
    )
    _record_claim_event(
        db,
        claim_id=claim_id,
        owner_id=owner_id,
        title="Claim created",
        detail="Claim record created by the policyholder.",
        event_type="claim_created",
        create_notification=True,
    )
    db.commit()
    return {"id": claim_id}


@app.get("/claims")
def list_claims(owner_id: str = Depends(current_user), db=Depends(get_db)):
    rows = db.execute(
        "SELECT * FROM claims WHERE owner_id = ? ORDER BY created_at DESC",
        (owner_id,),
    ).fetchall()
    return [dict(row) for row in rows]


@app.get("/claims/{claim_id}")
def get_claim(
    claim_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    row = db.execute(
        "SELECT * FROM claims WHERE id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Claim not found")
    return dict(row)


@app.post("/claims/{claim_id}/documents")
async def upload_document(
    claim_id: str,
    category: str = Form(...),
    file: UploadFile = File(...),
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    claim = db.execute(
        "SELECT id FROM claims WHERE id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchone()
    if claim is None:
        raise HTTPException(status_code=404, detail="Claim not found")
    allowed_extensions = {".pdf", ".txt", ".jpg", ".jpeg", ".png"}
    suffix = Path(file.filename or "").suffix.lower()
    if suffix not in allowed_extensions:
        raise HTTPException(status_code=400, detail="Unsupported file type")
    content = await file.read()
    if len(content) > 15 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="File exceeds 15 MB")
    allowed_mime_types = {
        ".pdf": {"application/pdf"},
        ".txt": {"text/plain"},
        ".jpg": {"image/jpeg"},
        ".jpeg": {"image/jpeg"},
        ".png": {"image/png"},
    }
    if file.content_type not in allowed_mime_types[suffix]:
        raise HTTPException(status_code=400, detail="Unsupported MIME type")
    if suffix == ".pdf" and not content.startswith(b"%PDF-"):
        raise HTTPException(status_code=400, detail="Invalid PDF signature")
    if suffix == ".txt":
        try:
            extracted_text = content.decode("utf-8-sig")
        except UnicodeDecodeError as error:
            raise HTTPException(
                status_code=400,
                detail="Text documents must use UTF-8 encoding",
            ) from error
        extraction_status = "extracted" if extracted_text.strip() else "no_text"
    elif suffix == ".pdf":
        try:
            reader = PdfReader(BytesIO(content), strict=False)
            extracted_text = "\n".join(
                page.extract_text() or "" for page in reader.pages
            )
            extraction_status = (
                "extracted" if extracted_text.strip() else "no_text"
            )
        except (PdfReadError, OSError, ValueError):
            extracted_text = ""
            extraction_status = "unavailable"
    else:
        extracted_text = ""
        extraction_status = "ocr_unavailable"
    if suffix in {".jpg", ".jpeg"} and not content.startswith(b"\xff\xd8\xff"):
        raise HTTPException(status_code=400, detail="Invalid JPEG signature")
    if suffix == ".png" and not content.startswith(b"\x89PNG\r\n\x1a\n"):
        raise HTTPException(status_code=400, detail="Invalid PNG signature")
    document_id = f"DOC-{secrets.token_hex(8)}"
    if IS_POSTGRES:
        object_path = f"{owner_id}/{claim_id}/{document_id}{suffix}"
        try:
            upload_object(
                object_path,
                content,
                file.content_type or "application/octet-stream",
            )
        except SupabaseStorageError as error:
            raise HTTPException(
                status_code=502,
                detail="Document cloud storage upload failed.",
            ) from error
        storage_path = f"supabase://{object_path}"
    else:
        owner_dir = DOCUMENT_STORAGE / owner_id
        owner_dir.mkdir(parents=True, exist_ok=True)
        storage_path = owner_dir / f"{document_id}{suffix}"
        storage_path.write_bytes(content)
    db.execute(
        "INSERT INTO documents "
        "(id, claim_id, owner_id, name, category, size_bytes, status, created_at, "
        "storage_path, extracted_text, extraction_status) "
        "VALUES (?, ?, ?, ?, ?, ?, 'uploaded', ?, ?, ?, ?)",
        (
            document_id,
            claim_id,
            owner_id,
            file.filename,
            category,
            len(content),
            time.strftime("%Y-%m-%dT%H:%M:%SZ"),
            str(storage_path),
            extracted_text[:200000],
            extraction_status,
        ),
    )
    _record_claim_event(
        db,
        claim_id=claim_id,
        owner_id=owner_id,
        title="Claim document uploaded",
        detail=f"{file.filename} uploaded by the policyholder.",
        event_type="document_uploaded",
    )
    db.commit()
    return {
        "id": document_id,
        "status": "uploaded",
        "extraction": {
            "status": extraction_status,
            "character_count": len(extracted_text),
        },
    }


@app.get("/claims/{claim_id}/documents")
def list_documents(
    claim_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    rows = db.execute(
        "SELECT id, claim_id, owner_id, name, category, size_bytes, status, "
        "created_at, extraction_status "
        "FROM documents WHERE claim_id = ? AND owner_id = ? "
        "ORDER BY created_at DESC",
        (claim_id, owner_id),
    ).fetchall()
    return [dict(row) for row in rows]


@app.get("/claims/{claim_id}/documents/{document_id}/content")
def document_content(
    claim_id: str,
    document_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    row = db.execute(
        "SELECT * FROM documents WHERE id = ? AND claim_id = ? AND owner_id = ?",
        (document_id, claim_id, owner_id),
    ).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Document not found")
    storage_path = row["storage_path"] if "storage_path" in row.keys() else None
    if not storage_path:
        raise HTTPException(status_code=404, detail="Stored document unavailable")
    if str(storage_path).startswith("supabase://"):
        object_path = str(storage_path)[len("supabase://"):]
        try:
            content = download_object(object_path)
        except SupabaseStorageError as error:
            raise HTTPException(
                status_code=502,
                detail="Cloud document download failed.",
            ) from error
        filename = row["name"] or "document"
        mime_type = mimetypes.guess_type(filename)[0] or "application/octet-stream"
        return Response(content=content, media_type=mime_type)

    path = Path(storage_path)
    if not path.is_file():
        raise HTTPException(status_code=404, detail="Stored document unavailable")
    suffix = path.suffix.lower()
    mime_type = mimetypes.guess_type(path.name)[0] or "application/octet-stream"
    return Response(content=path.read_bytes(), media_type=mime_type)


@app.delete("/claims/{claim_id}/documents/{document_id}")
def delete_document(
    claim_id: str,
    document_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    row = db.execute(
        "SELECT id, storage_path FROM documents "
        "WHERE id = ? AND claim_id = ? AND owner_id = ?",
        (document_id, claim_id, owner_id),
    ).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Document not found")
    storage_path = row["storage_path"] if "storage_path" in row.keys() else None

    if storage_path and str(storage_path).startswith("supabase://"):
        object_path = str(storage_path)[len("supabase://"):]
        try:
            delete_object(object_path)
        except SupabaseStorageError as error:
            raise HTTPException(
                status_code=502,
                detail="Cloud document deletion failed.",
            ) from error

    db.execute(
        "DELETE FROM documents WHERE id = ? AND claim_id = ? AND owner_id = ?",
        (document_id, claim_id, owner_id),
    )
    db.commit()

    if storage_path and not str(storage_path).startswith("supabase://"):
        Path(storage_path).unlink(missing_ok=True)
    return {"status": "deleted"}


@app.post("/claims/{claim_id}/appeals")
def create_appeal(
    claim_id: str,
    request: AppealRequest,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    claim = db.execute(
        "SELECT id FROM claims WHERE id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchone()
    if claim is None:
        raise HTTPException(status_code=404, detail="Claim not found")
    appeal_id = f"APPEAL-{secrets.token_hex(8)}"
    now = time.strftime("%Y-%m-%dT%H:%M:%SZ")
    db.execute(
        "INSERT INTO appeal_drafts "
        "(id, claim_id, owner_id, content, approved, created_at, updated_at) "
        "VALUES (?, ?, ?, ?, 0, ?, ?)",
        (appeal_id, claim_id, owner_id, request.content, now, now),
    )
    _record_claim_event(
        db,
        claim_id=claim_id,
        owner_id=owner_id,
        title="Appeal draft created",
        detail="An appeal draft was saved by the policyholder.",
        event_type="appeal_draft",
    )
    db.commit()
    return {"id": appeal_id, "approved": False}


@app.get("/claims/{claim_id}/appeals")
def list_appeals(
    claim_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    claim = db.execute(
        "SELECT id FROM claims WHERE id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchone()
    if claim is None:
        raise HTTPException(status_code=404, detail="Claim not found")
    rows = db.execute(
        "SELECT id, claim_id, content, created_at, updated_at "
        "FROM appeal_drafts WHERE claim_id = ? AND owner_id = ? "
        "ORDER BY updated_at DESC",
        (claim_id, owner_id),
    ).fetchall()
    return [dict(row) for row in rows]


@app.put("/claims/{claim_id}/appeals/{appeal_id}")
def update_appeal(
    claim_id: str,
    appeal_id: str,
    request: AppealRequest,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    row = db.execute(
        "SELECT id FROM appeal_drafts "
        "WHERE id = ? AND claim_id = ? AND owner_id = ?",
        (appeal_id, claim_id, owner_id),
    ).fetchone()
    if row is None:
        raise HTTPException(status_code=404, detail="Appeal draft not found")
    now = _serialize_timestamp(datetime.now(timezone.utc))
    db.execute(
        "UPDATE appeal_drafts SET content = ?, updated_at = ? "
        "WHERE id = ? AND claim_id = ? AND owner_id = ?",
        (request.content, now, appeal_id, claim_id, owner_id),
    )
    _record_claim_event(
        db,
        claim_id=claim_id,
        owner_id=owner_id,
        title="Appeal draft updated",
        detail="The policyholder saved changes to an appeal draft.",
        event_type="appeal_draft_updated",
    )
    db.commit()
    return {"id": appeal_id, "claim_id": claim_id, "updated_at": now}


@app.get("/claims/{claim_id}/events")
def list_events(
    claim_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    claim = db.execute(
        "SELECT id FROM claims WHERE id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchone()
    if claim is None:
        raise HTTPException(status_code=404, detail="Claim not found")
    rows = db.execute(
        "SELECT * FROM claim_events WHERE claim_id = ? AND owner_id = ? "
        "ORDER BY created_at ASC, id ASC",
        (claim_id, owner_id),
    ).fetchall()
    return [dict(row) for row in rows]


@app.post("/claims/{claim_id}/events")
def create_event(
    claim_id: str,
    title: str = Form(...),
    detail: str = Form(default=""),
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    claim = db.execute(
        "SELECT id FROM claims WHERE id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchone()
    if claim is None:
        raise HTTPException(status_code=404, detail="Claim not found")
    event_id = _record_claim_event(
        db,
        claim_id=claim_id,
        owner_id=owner_id,
        title=title,
        detail=detail,
        event_type="activity",
        create_notification=False,
    )
    db.commit()
    return {"id": event_id}


@app.get("/claims/{claim_id}/submissions")
def list_submissions(
    claim_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    claim = db.execute(
        "SELECT id FROM claims WHERE id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchone()
    if claim is None:
        raise HTTPException(status_code=404, detail="Claim not found")
    rows = db.execute(
        "SELECT id, claim_id, submitted_at, submission_method, insurer_name, "
        "reference_number FROM claim_submissions "
        "WHERE claim_id = ? AND owner_id = ? "
        "ORDER BY submitted_at ASC, id ASC",
        (claim_id, owner_id),
    ).fetchall()
    return [dict(row) for row in rows]


@app.post("/claims/{claim_id}/submissions", status_code=201)
def create_submission(
    claim_id: str,
    request: SubmissionRequest,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    claim = db.execute(
        "SELECT id FROM claims WHERE id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchone()
    if claim is None:
        raise HTTPException(status_code=404, detail="Claim not found")
    method = request.submission_method.strip()
    insurer_name = request.insurer_name.strip()
    reference_number = (request.reference_number or "").strip() or None
    if not method or not insurer_name:
        raise HTTPException(
            status_code=422,
            detail="Submission method and insurer/TPA name are required",
        )
    submitted_at = _serialize_timestamp(request.submitted_at)
    record_id = f"SUB-{secrets.token_hex(8)}"
    created_at = time.strftime("%Y-%m-%dT%H:%M:%SZ")
    db.execute(
        "INSERT INTO claim_submissions "
        "(id, claim_id, owner_id, submitted_at, submission_method, insurer_name, "
        "reference_number, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
        (
            record_id,
            claim_id,
            owner_id,
            submitted_at,
            method,
            insurer_name,
            reference_number,
            created_at,
        ),
    )
    db.execute(
        "UPDATE claims SET status = 'submitted', updated_at = ? "
        "WHERE id = ? AND owner_id = ?",
        (created_at, claim_id, owner_id),
    )
    detail = f"User-recorded submission via {method} to {insurer_name}."
    if reference_number:
        detail += f" Reference: {reference_number}."
    _record_claim_event(
        db,
        claim_id=claim_id,
        owner_id=owner_id,
        title="Appeal submitted",
        detail=detail,
        event_type="submission",
        occurred_at=request.submitted_at,
        status="submitted",
    )
    db.commit()
    return {
        "id": record_id,
        "claim_id": claim_id,
        "submitted_at": submitted_at,
        "submission_method": method,
        "insurer_name": insurer_name,
        "reference_number": reference_number,
    }


@app.patch("/claims/{claim_id}/status")
def update_claim_status(
    claim_id: str,
    request: ClaimStatusUpdateRequest,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    claim = db.execute(
        "SELECT id, status FROM claims WHERE id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchone()
    if claim is None:
        raise HTTPException(status_code=404, detail="Claim not found")
    description = request.description.strip()
    if not description:
        raise HTTPException(
            status_code=422,
            detail="A status update description is required",
        )
    if request.status == "submitted":
        submission = db.execute(
            "SELECT id FROM claim_submissions "
            "WHERE claim_id = ? AND owner_id = ? LIMIT 1",
            (claim_id, owner_id),
        ).fetchone()
        if submission is None:
            raise HTTPException(
                status_code=409,
                detail="Record an actual submission before setting this status",
            )
    occurred_at = request.occurred_at or datetime.now(timezone.utc)
    timestamp = _serialize_timestamp(occurred_at)
    updated_at = time.strftime("%Y-%m-%dT%H:%M:%SZ")
    db.execute(
        "UPDATE claims SET status = ?, updated_at = ? "
        "WHERE id = ? AND owner_id = ?",
        (request.status, updated_at, claim_id, owner_id),
    )
    status_label = request.status.replace("_", " ").title()
    _record_claim_event(
        db,
        claim_id=claim_id,
        owner_id=owner_id,
        title=f"Claim status updated: {status_label}",
        detail=f"User-recorded insurer communication: {description}",
        event_type="status_update",
        occurred_at=occurred_at,
        status=request.status,
    )
    db.commit()
    return {
        "claim_id": claim_id,
        "status": request.status,
        "updated_at": updated_at,
        "occurred_at": timestamp,
    }


@app.get("/notifications")
def list_notifications(
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    rows = db.execute(
        "SELECT id, claim_id, title, detail, created_at, is_read "
        "FROM notifications WHERE owner_id = ? "
        "ORDER BY created_at DESC, id DESC",
        (owner_id,),
    ).fetchall()
    return [
        {**dict(row), "is_read": bool(row["is_read"])}
        for row in rows
    ]


@app.patch("/notifications/{notification_id}/read")
def mark_notification_read(
    notification_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    cursor = db.execute(
        "UPDATE notifications SET is_read = 1 "
        "WHERE id = ? AND owner_id = ?",
        (notification_id, owner_id),
    )
    if cursor.rowcount == 0:
        raise HTTPException(status_code=404, detail="Notification not found")
    db.commit()
    return {"id": notification_id, "is_read": True}


@app.post("/notifications/read-all")
def mark_all_notifications_read(
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    db.execute(
        "UPDATE notifications SET is_read = 1 WHERE owner_id = ?",
        (owner_id,),
    )
    db.commit()
    return {"status": "ok"}


class AIProvider:
    @staticmethod
    def analyze(claim: dict, documents: list[dict]) -> dict:
        analyzed_documents = []
        all_facts = []
        findings = []
        for document in documents:
            analyzed = _analyze_document(document)
            analyzed_documents.append(analyzed)
            all_facts.extend(analyzed["facts"])
            findings.extend(
                {
                    **finding,
                    "document_id": analyzed["id"],
                    "document_name": analyzed["name"],
                }
                for finding in analyzed["findings"]
            )

        conflicts = _find_analysis_conflicts(claim, all_facts)
        missing_documents = _missing_core_documents(analyzed_documents)
        missing_information, missing_fields = _missing_analysis_information(
            claim,
            all_facts,
        )
        evidence_gaps = [
            f"Missing document: {name}."
            for name in missing_documents
        ]
        evidence_gaps.extend(
            f"{document['name']}: {notice}"
            for document in analyzed_documents
            for notice in document["missing_information"]
        )
        evidence_gaps.extend(
            f"Conflicting {item['field'].replace('_', ' ')} values need review."
            for item in conflicts
        )
        recommendations = [
            f"Upload a readable {name.lower()}."
            for name in missing_documents
        ]
        recommendations.extend(
            f"Confirm {item} from the original claim documents."
            for item in missing_information
        )
        recommendations.extend(
            f"Review the conflicting {item['field'].replace('_', ' ')} values "
            "against the original documents."
            for item in conflicts
        )

        requested_provider = os.getenv("AI_PROVIDER", "demo").strip().lower()
        has_api_key = bool(os.getenv("AI_API_KEY", "").strip())
        if requested_provider in {"", "demo"} or not has_api_key:
            provider_notice = (
                "No usable external AI provider and API key are configured. "
                "This result uses deterministic rules over extracted text; "
                "it is not AI-generated."
            )
        else:
            provider_notice = (
                f"The configured '{requested_provider}' AI adapter is not "
                "implemented. This result uses deterministic rules over "
                "extracted text; it is not AI-generated."
            )

        readiness = _calculate_readiness(
            analyzed_documents,
            all_facts,
            conflicts,
            missing_fields,
        )
        return {
            "claim_id": claim["id"],
            "analysis_mode": "deterministic_fallback",
            "provider_status": "unavailable",
            "requested_provider": requested_provider or "not_configured",
            "notice": provider_notice,
            "documents": analyzed_documents,
            "findings": findings,
            "conflicts": conflicts,
            "missing_documents": missing_documents,
            "missing_information": missing_information,
            "evidence_gaps": evidence_gaps,
            "recommendations": recommendations,
            "readiness": readiness,
        }


_DOCUMENT_TYPE_LABELS = {
    "rejection_letter": "Rejection letter",
    "health_insurance_policy": "Health insurance policy",
    "hospital_bill": "Hospital bill",
    "discharge_summary": "Discharge summary",
    "medical_report": "Medical report",
    "prescription": "Prescription",
    "diagnostic_report": "Diagnostic report",
    "claim_submission_form": "Claim submission form",
    "unknown": "Unknown document type",
}

_CATEGORY_DOCUMENT_TYPES = (
    (("rejection", "repudiation"), "rejection_letter"),
    (("policy", "insurance"), "health_insurance_policy"),
    (("bill", "billing", "invoice"), "hospital_bill"),
    (("discharge",), "discharge_summary"),
    (("medical",), "medical_report"),
    (("prescription", "pharmacy"), "prescription"),
    (("diagnostic", "diagnostics", "lab", "radiology"), "diagnostic_report"),
    (("claim form", "claim submission"), "claim_submission_form"),
)

_TEXT_DOCUMENT_MARKERS = (
    ("rejection_letter", r"\b(rejection letter|repudiation|rejection reason|claim.{0,30}rejected|denied)\b"),
    ("health_insurance_policy", r"\b(policy schedule|policy wording|sum insured|policy number|coverage|exclusion)\b"),
    ("hospital_bill", r"\b(final bill|hospital bill|invoice|total charges|bill amount)\b"),
    ("discharge_summary", r"\b(discharge summary|date of discharge|discharged on)\b"),
    ("prescription", r"\b(prescription|dosage|\brx\b|medicine|medication|tablet)\b"),
    ("diagnostic_report", r"\b(diagnostic report|lab report|test result|radiology|imaging|pathology)\b"),
    ("medical_report", r"\b(medical report|diagnosis|clinical findings|treatment|physician)\b"),
    ("claim_submission_form", r"\b(claim form|claim submission form|claimant declaration)\b"),
)

_FACT_PATTERNS = {
    "claim_id": re.compile(
        r"(?i)\b(?:claim(?:\s+(?:id|number|no\.?))?)\s*[:#-]\s*([A-Za-z0-9/-]+)"
    ),
    "policy_number": re.compile(
        r"(?i)\bpolicy(?:\s+(?:number|no\.?))?\s*[:#-]\s*([A-Za-z0-9/-]+)"
    ),
    "hospital_name": re.compile(
        r"(?i)\bhospital(?:\s+name)?\s*[:#-]\s*(.{2,160})"
    ),
    "insurer_name": re.compile(
        r"(?i)\b(?:insurer|insurance company)\s*[:#-]\s*(.{2,160})"
    ),
    "claimed_amount": re.compile(
        r"(?i)\b(?:claimed amount|claim amount|amount claimed)\s*[:#-]\s*(?:INR|Rs\.?|₹)?\s*([\d,]+)"
    ),
    "bill_amount": re.compile(
        r"(?i)\b(?:bill amount|total charges|final bill total|total bill)\s*[:#-]?\s*(?:INR|Rs\.?|₹)?\s*([\d,]+)"
    ),
    "sum_insured": re.compile(
        r"(?i)\bsum insured\s*[:#-]\s*(?:INR|Rs\.?|₹)?\s*([\d,]+)"
    ),
    "rejection_reason": re.compile(
        r"(?i)\b(?:rejection reason|reason for rejection|repudiation reason)\s*[:#-]\s*(.{3,280})"
    ),
    "rejection_date": re.compile(
        r"(?i)\b(?:rejection date|date of rejection)\s*[:#-]\s*([^,;|]{2,80})"
    ),
    "admission_date": re.compile(
        r"(?i)\b(?:date of admission|admission date|admitted on)\s*[:#-]\s*([^,;|]{2,80})"
    ),
    "discharge_date": re.compile(
        r"(?i)\b(?:date of discharge|discharge date|discharged on)\s*[:#-]\s*([^,;|]{2,80})"
    ),
    "diagnosis": re.compile(
        r"(?i)\bdiagnosis\s*[:#-]\s*([^;|]{2,200})"
    ),
    "treatment": re.compile(
        r"(?i)\btreatment(?: provided)?\s*[:#-]\s*([^;|]{2,200})"
    ),
    "policy_clause": re.compile(
        r"(?i)\b((?:section|clause)\s+[0-9A-Za-z][0-9A-Za-z.-]*)"
    ),
}

_CORE_DOCUMENT_TYPES = (
    "health_insurance_policy",
    "rejection_letter",
    "hospital_bill",
    "discharge_summary",
    "medical_report",
    "claim_submission_form",
)


def _category_document_type(value: str) -> str:
    normalized = value.casefold()
    for markers, document_type in _CATEGORY_DOCUMENT_TYPES:
        if any(marker in normalized for marker in markers):
            return document_type
    return "unknown"


def _classify_document(document: dict) -> tuple[str, str, bool]:
    text = document.get("text") or ""
    category_type = _category_document_type(
        f"{document.get('category', '')} {document.get('name', '')}"
    )
    if text.strip():
        normalized_text = text.casefold()
        marker_counts = [
            (len(re.findall(pattern, normalized_text)), document_type)
            for document_type, pattern in _TEXT_DOCUMENT_MARKERS
        ]
        highest_count = max((count for count, _ in marker_counts), default=0)
        if highest_count:
            candidates = [
                document_type
                for count, document_type in marker_counts
                if count == highest_count
            ]
            selected = (
                category_type
                if category_type in candidates
                else candidates[0]
            )
            return selected, "extracted_text", len(candidates) > 1
    if category_type != "unknown":
        return category_type, "upload_category_or_filename", True
    return "unknown", "unclassified", True


def _analyze_document(document: dict) -> dict:
    text = document.get("text") or ""
    extraction_status = document.get("extraction_status") or "unknown"
    if extraction_status == "unknown":
        if text.strip():
            extraction_status = "extracted"
        elif Path(document.get("name") or "").suffix.casefold() in {
            ".jpg",
            ".jpeg",
            ".png",
        }:
            extraction_status = "ocr_unavailable"
        else:
            extraction_status = "no_text"

    document_type, classification_basis, classification_uncertain = (
        _classify_document(document)
    )
    facts = []
    for line in text.splitlines():
        excerpt = line.strip()[:400]
        if not excerpt:
            continue
        for field, pattern in _FACT_PATTERNS.items():
            for match in pattern.finditer(line):
                value = match.group(1).strip().rstrip(" .;")
                if value:
                    facts.append(
                        {
                            "field": field,
                            "value": value,
                            "excerpt": excerpt,
                            "document_id": document["id"],
                            "document_name": document["name"],
                            "document_type": document_type,
                            "verification_status": "document_text_only",
                        }
                    )

        if (
            document_type == "rejection_letter"
            and re.search(r"\b(reject(?:ed|ion)?|repudiat(?:ed|ion)|denied)\b", line, re.I)
            and not any(fact["field"] == "rejection_reason" for fact in facts)
        ):
            facts.append(
                {
                    "field": "rejection_reason",
                    "value": excerpt,
                    "excerpt": excerpt,
                    "document_id": document["id"],
                    "document_name": document["name"],
                    "document_type": document_type,
                    "verification_status": "document_text_only",
                }
            )

    missing_information = []
    findings = []
    if not text.strip():
        if extraction_status == "ocr_unavailable":
            notice = (
                "No readable text is available; OCR is not enabled for this "
                "image document."
            )
        elif extraction_status == "unavailable":
            notice = (
                "Text extraction was unavailable; OCR or a readable text "
                "version is needed."
            )
        else:
            notice = (
                "No readable text was extracted. Scanned documents may need "
                "OCR, which is not enabled."
            )
        missing_information.append(notice)
        findings.append(
            {
                "kind": "extraction_unavailable",
                "summary": notice,
                "excerpt": None,
                "verification_status": "uncertain",
            }
        )
    else:
        for fact in facts:
            kind = (
                "rejection_reason"
                if fact["field"] == "rejection_reason"
                else "supporting_evidence"
                if fact["field"]
                in {
                    "diagnosis",
                    "treatment",
                    "bill_amount",
                    "admission_date",
                    "discharge_date",
                    "sum_insured",
                }
                else "documented_fact"
            )
            findings.append(
                {
                    "kind": kind,
                    "summary": (
                        f"{fact['field'].replace('_', ' ').capitalize()}: "
                        f"{fact['value']}"
                    ),
                    "excerpt": fact["excerpt"],
                    "verification_status": "document_text_only",
                }
            )
        if document_type == "rejection_letter" and not any(
            fact["field"] == "rejection_reason" for fact in facts
        ):
            message = (
                "No explicit rejection reason was found in the extracted text."
            )
            missing_information.append(message)
            findings.append(
                {
                    "kind": "missing_information",
                    "summary": message,
                    "excerpt": None,
                    "verification_status": "missing",
                }
            )

        for line in text.splitlines():
            if re.search(
                r"\b(unclear|illegible|unreadable|possibly|may be|cannot be confirmed)\b",
                line,
                re.I,
            ):
                excerpt = line.strip()[:400]
                message = "The extracted text contains an uncertain or unreadable statement."
                findings.append(
                    {
                        "kind": "uncertain_finding",
                        "summary": message,
                        "excerpt": excerpt,
                        "verification_status": "uncertain",
                    }
                )

    return {
        "id": document["id"],
        "name": document["name"],
        "category": document["category"],
        "document_type": document_type,
        "document_type_label": _DOCUMENT_TYPE_LABELS[document_type],
        "classification_basis": classification_basis,
        "classification_uncertain": classification_uncertain,
        "extraction_status": extraction_status,
        "text_available": bool(text.strip()),
        "facts": facts,
        "findings": findings,
        "missing_information": missing_information,
        "policy_terms_found": bool(
            re.search(
                r"\b(?:section|clause|coverage|exclusion|benefit)\b",
                text,
                re.I,
            )
        ),
        "rejection_context_found": bool(
            re.search(r"\b(?:claim|rejection date|date of rejection)\b", text, re.I)
        ),
    }


def _normalize_analysis_value(field: str, value: str) -> str:
    if field in {"claimed_amount", "bill_amount", "sum_insured"}:
        return "".join(character for character in value if character.isdigit())
    return " ".join(value.casefold().split()).strip(" .,:;")


def _find_analysis_conflicts(claim: dict, facts: list[dict]) -> list[dict]:
    comparable_fields = {
        "claim_id",
        "policy_number",
        "hospital_name",
        "insurer_name",
        "claimed_amount",
        "rejection_reason",
        "admission_date",
        "discharge_date",
        "diagnosis",
    }
    grouped = {}
    for fact in facts:
        if fact["field"] in comparable_fields:
            grouped.setdefault(fact["field"], []).append(fact)

    claim_fields = {
        "hospital_name": claim.get("hospital_name"),
        "insurer_name": claim.get("insurer_name"),
        "policy_number": claim.get("policy_number"),
        "claimed_amount": claim.get("claimed_amount"),
        "rejection_reason": claim.get("rejection_summary"),
    }
    conflicts = []
    for field, values in grouped.items():
        normalized_values = {
            _normalize_analysis_value(field, item["value"])
            for item in values
        }
        claim_value = claim_fields.get(field)
        if claim_value not in (None, ""):
            normalized_values.add(
                _normalize_analysis_value(field, str(claim_value))
            )
        if len(normalized_values) > 1:
            conflicts.append(
                {
                    "field": field,
                    "claim_record_value": (
                        str(claim_value) if claim_value not in (None, "") else None
                    ),
                    "values": [
                        {
                            "value": item["value"],
                            "document_id": item["document_id"],
                            "document_name": item["document_name"],
                            "excerpt": item["excerpt"],
                        }
                        for item in values
                    ],
                }
            )
    return conflicts


def _missing_core_documents(documents: list[dict]) -> list[str]:
    present_types = {item["document_type"] for item in documents}
    return [
        _DOCUMENT_TYPE_LABELS[document_type]
        for document_type in _CORE_DOCUMENT_TYPES
        if document_type not in present_types
    ]


def _missing_analysis_information(
    claim: dict,
    facts: list[dict],
) -> tuple[list[str], list[str]]:
    documented_fields = {item["field"] for item in facts}
    requirements = (
        ("hospital_name", "Hospital name", claim.get("hospital_name")),
        ("insurer_name", "Insurer name", claim.get("insurer_name")),
        ("policy_number", "Policy number", claim.get("policy_number")),
        ("claimed_amount", "Claimed amount", claim.get("claimed_amount")),
        (
            "rejection_reason",
            "Rejection reason",
            claim.get("rejection_summary"),
        ),
        ("diagnosis", "Diagnosis", None),
        ("admission_date", "Admission date", None),
        ("discharge_date", "Discharge date", None),
    )
    missing_information = []
    missing_fields = []
    for field, label, claim_value in requirements:
        if claim_value in (None, "") and field not in documented_fields:
            missing_information.append(f"{label} is not available.")
            missing_fields.append(field)
    return missing_information, missing_fields


def _calculate_readiness(
    documents: list[dict],
    facts: list[dict],
    conflicts: list[dict],
    missing_fields: list[str],
) -> dict:
    present_types = {item["document_type"] for item in documents}
    readable_types = {
        item["document_type"] for item in documents if item["text_available"]
    }
    policy_fields = {
        item["field"]
        for item in facts
        if item.get("document_type") == "health_insurance_policy"
    }
    rejection_fields = {
        item["field"]
        for item in facts
        if item.get("document_type") == "rejection_letter"
    }
    medical_fields = {
        item["field"]
        for item in facts
        if item.get("document_type")
        in {"medical_report", "discharge_summary"}
    }

    document_score = int(
        20 * len(present_types.intersection(_CORE_DOCUMENT_TYPES))
        / len(_CORE_DOCUMENT_TYPES)
    )
    policy_score = 0
    policy_documents = [
        item
        for item in documents
        if item["document_type"] == "health_insurance_policy"
        and item["text_available"]
    ]
    if policy_documents:
        policy_score = 8
        policy_score += 4 if "policy_number" in policy_fields else 0
        policy_score += 4 if "sum_insured" in policy_fields else 0
        policy_score += 4 if any(
            item["policy_terms_found"] for item in policy_documents
        ) else 0
    rejection_score = 0
    rejection_documents = [
        item
        for item in documents
        if item["document_type"] == "rejection_letter"
        and item["text_available"]
    ]
    if rejection_documents:
        rejection_score = 5
        rejection_score += 8 if "rejection_reason" in rejection_fields else 0
        rejection_score += 2 if any(
            item["rejection_context_found"] for item in rejection_documents
        ) else 0
    medical_score = 0
    if readable_types.intersection(
        {"medical_report", "discharge_summary"}
    ):
        medical_score = 4
        medical_score += 4 if "diagnosis" in medical_fields else 0
        medical_score += 4 if "treatment" in medical_fields else 0
        medical_score += 4 if (
            "admission_date" in medical_fields
            or "discharge_date" in medical_fields
        ) else 0
        medical_score += 4 if readable_types.intersection(
            {"diagnostic_report", "prescription"}
        ) else 0
    missing_information_score = max(0, 15 - min(5, len(missing_fields)) * 3)
    inconsistency_score = max(0, 10 - min(2, len(conflicts)) * 5)

    factors = [
        {
            "key": "document_completeness",
            "label": "Document completeness",
            "score": document_score,
            "max_score": 20,
            "rationale": (
                f"{len(present_types.intersection(_CORE_DOCUMENT_TYPES))} of "
                f"{len(_CORE_DOCUMENT_TYPES)} required document types are present."
            ),
        },
        {
            "key": "policy_evidence",
            "label": "Policy evidence",
            "score": policy_score,
            "max_score": 20,
            "rationale": "Based on readable policy text and extracted policy identifiers or terms.",
        },
        {
            "key": "rejection_clarity",
            "label": "Rejection reason clarity",
            "score": rejection_score,
            "max_score": 15,
            "rationale": "Based on readable rejection text, an explicit reason, and claim context.",
        },
        {
            "key": "medical_evidence",
            "label": "Medical evidence",
            "score": medical_score,
            "max_score": 20,
            "rationale": "Based on readable medical records and extracted diagnosis, treatment, or dates.",
        },
        {
            "key": "missing_information",
            "label": "Missing information",
            "score": missing_information_score,
            "max_score": 15,
            "rationale": (
                f"{len(missing_fields)} required information field(s) are "
                "currently unavailable."
            ),
        },
        {
            "key": "inconsistencies",
            "label": "Inconsistencies",
            "score": inconsistency_score,
            "max_score": 10,
            "rationale": (
                f"{len(conflicts)} conflicting field(s) were found across "
                "the claim record and extracted documents."
            ),
        },
    ]
    return {
        "label": "Preparation Readiness, Not Chance of Approval",
        "score": sum(item["score"] for item in factors),
        "max_score": 100,
        "factors": factors,
    }


@app.post("/claims/{claim_id}/analysis")
def run_analysis(
    claim_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    claim = db.execute(
        "SELECT * FROM claims WHERE id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchone()
    if claim is None:
        raise HTTPException(status_code=404, detail="Claim not found")
    documents = db.execute(
        "SELECT id, name, category, extracted_text, extraction_status "
        "FROM documents WHERE claim_id = ? AND owner_id = ? "
        "ORDER BY created_at",
        (claim_id, owner_id),
    ).fetchall()
    parsed_documents = []
    for row in documents:
        document = dict(row)
        document["text"] = document.pop("extracted_text") or ""
        parsed_documents.append(document)
    return AIProvider.analyze(dict(claim), parsed_documents)


@app.post("/claims/{claim_id}/appeals/generate")
def generate_appeal(
    claim_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    claim = db.execute(
        "SELECT * FROM claims WHERE id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchone()
    if claim is None:
        raise HTTPException(status_code=404, detail="Claim not found")
    documents = db.execute(
        "SELECT name, category, extracted_text FROM documents "
        "WHERE claim_id = ? AND owner_id = ? ORDER BY created_at",
        (claim_id, owner_id),
    ).fetchall()
    parsed_documents = [
        {
            "name": row["name"],
            "category": row["category"],
            "text": row["extracted_text"] or "",
        }
        for row in documents
    ]
    document_facts = _extract_claim_facts(parsed_documents)
    claim_fields = {
        "hospital_name": claim["hospital_name"],
        "insurer_name": claim["insurer_name"],
        "policy_number": claim["policy_number"],
        "claimed_amount": claim["claimed_amount"],
    }
    verified_facts = {}
    conflicts = []
    missing_information = []
    field_labels = {
        "hospital_name": "Hospital",
        "insurer_name": "Insurer",
        "policy_number": "Policy number",
        "claimed_amount": "Claimed amount",
        "rejection_reason": "Rejection reason",
    }
    for field, expected in claim_fields.items():
        values = document_facts.get(field, [])
        if expected is None or expected == "" or not values:
            missing_information.append(
                f"{field_labels[field]} is not confirmed by extracted document text."
            )
            continue
        normalized_expected = _normalize_claim_fact(field, str(expected))
        normalized_values = {
            _normalize_claim_fact(field, value["value"]) for value in values
        }
        if len(normalized_values) > 1 or normalized_expected not in normalized_values:
            conflicts.append(
                {
                    "field": field,
                    "claim_record_value": str(expected),
                    "document_values": [value["value"] for value in values],
                    "sources": [value["source"] for value in values],
                }
            )
            continue
        verified_facts[field] = {
            "value": str(expected),
            "sources": [value["source"] for value in values],
        }

    rejection_values = document_facts.get("rejection_reason", [])
    if rejection_values:
        distinct_reasons = {
            _normalize_claim_fact("rejection_reason", item["value"])
            for item in rejection_values
        }
        if len(distinct_reasons) == 1:
            verified_facts["rejection_reason"] = {
                "value": rejection_values[0]["value"],
                "sources": [item["source"] for item in rejection_values],
            }
        else:
            conflicts.append(
                {
                    "field": "rejection_reason",
                    "claim_record_value": None,
                    "document_values": [item["value"] for item in rejection_values],
                    "sources": [item["source"] for item in rejection_values],
                }
            )
    else:
        missing_information.append(
            "Rejection reason is not available in extracted document text."
        )

    confirmed_lines = [
        f"- {field_labels[field]}: {fact['value']} "
        f"(confirmed in {', '.join(fact['sources'])})"
        for field, fact in verified_facts.items()
    ]
    document_lines = [
        f"- {item['name']} ({item['category']})"
        for item in parsed_documents
    ]
    content = (
        "Dear Appeals Review Team,\n\n"
        f"I request a review of claim {claim_id}. "
        "Please consider the attached claim documents and the information "
        "confirmed from their extracted text.\n\n"
        "Information confirmed against the claim record:\n"
        + ("\n".join(confirmed_lines) if confirmed_lines else "- None yet.")
        + "\n\nDocuments provided:\n"
        + ("\n".join(document_lines) if document_lines else "- No documents uploaded.")
        + "\n\n"
        "Please verify any details that are missing or inconsistent before "
        "reaching a decision. This draft does not assert a policy interpretation "
        "or medical conclusion that is not supported by the provided documents.\n\n"
        "Sincerely,"
    )
    appeal_id = f"APPEAL-{secrets.token_hex(8)}"
    now = time.strftime("%Y-%m-%dT%H:%M:%SZ")
    db.execute(
        "INSERT INTO appeal_drafts "
        "(id, claim_id, owner_id, content, approved, created_at, updated_at) "
        "VALUES (?, ?, ?, ?, 0, ?, ?)",
        (appeal_id, claim_id, owner_id, content, now, now),
    )
    _record_claim_event(
        db,
        claim_id=claim_id,
        owner_id=owner_id,
        title="Appeal draft generated",
        detail="A draft was generated from claim and uploaded document information.",
        event_type="appeal_draft",
    )
    db.commit()
    return {
        "id": appeal_id,
        "content": content,
        "approved": False,
        "verified_facts": verified_facts,
        "conflicts": conflicts,
        "missing_information": missing_information,
    }


def _extract_claim_facts(documents: list[dict]) -> dict[str, list[dict[str, str]]]:
    import re

    patterns = {
        "hospital_name": r"(?im)^\s*hospital(?:\s+name)?\s*[:#-]\s*(.+?)\s*$",
        "insurer_name": r"(?im)^\s*(?:insurer|insurance company)\s*[:#-]\s*(.+?)\s*$",
        "policy_number": r"(?im)^\s*policy(?:\s+(?:number|no\.?))?\s*[:#-]\s*([A-Za-z0-9/-]+)\s*$",
        "claimed_amount": r"(?im)^\s*(?:claimed amount|claim amount|amount claimed)\s*[:#-]\s*(?:INR|Rs\.?|₹)?\s*([\d,]+)\s*$",
        "rejection_reason": r"(?im)^\s*(?:rejection reason|reason for rejection|repudiation reason)\s*[:#-]\s*(.+?)\s*$",
    }
    facts: dict[str, list[dict[str, str]]] = {
        field: [] for field in patterns
    }
    for document in documents:
        for field, pattern in patterns.items():
            for match in re.finditer(pattern, document["text"]):
                facts[field].append(
                    {
                        "value": match.group(1).strip().rstrip("."),
                        "source": document["name"],
                    }
                )
    return facts


def _normalize_claim_fact(field: str, value: str) -> str:
    if field == "claimed_amount":
        return "".join(character for character in value if character.isdigit())
    return " ".join(value.casefold().split())
