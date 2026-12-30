import hashlib
import hmac
import os
import secrets
import sqlite3
import time
import mimetypes
from pathlib import Path
from typing import Optional

from fastapi import Depends, FastAPI, Header, HTTPException, UploadFile, File, Form, Response
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

BASE_DIR = Path(__file__).resolve().parent
DATABASE_URL = os.getenv("DATABASE_URL", f"sqlite:///{BASE_DIR / 'claim_fight.db'}")
DB_PATH = Path(DATABASE_URL.removeprefix("sqlite:///"))
JWT_SECRET = os.getenv("JWT_SECRET", "development-only-change-me")
ALLOWED_ORIGINS = os.getenv(
    "ALLOWED_ORIGINS",
    "http://localhost:3000,http://localhost:5173,http://127.0.0.1:8080,http://localhost:8080",
).split(",")
DOCUMENT_STORAGE = Path(os.getenv("DOCUMENT_STORAGE", BASE_DIR / "document_storage"))
DOCUMENT_STORAGE.mkdir(parents=True, exist_ok=True)

app = FastAPI(title="CLAIM FIGHT AI API", version="1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=[origin.strip() for origin in ALLOWED_ORIGINS],
    allow_origin_regex=r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


def get_db():
    connection = sqlite3.connect(DB_PATH, check_same_thread=False)
    connection.row_factory = sqlite3.Row
    try:
        yield connection
    finally:
        connection.close()


def init_db():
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
            """
        )
        columns = {
            row[1]
            for row in connection.execute("PRAGMA table_info(documents)").fetchall()
        }
        if "storage_path" not in columns:
            connection.execute(
                "ALTER TABLE documents ADD COLUMN storage_path TEXT"
            )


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
    status: str = "draft"
    rejection_summary: Optional[str] = None


class AppealRequest(BaseModel):
    content: str = Field(min_length=20)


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
    if int(expires) < int(time.time()):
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
    allowed_extensions = {".pdf", ".jpg", ".jpeg", ".png"}
    suffix = Path(file.filename or "").suffix.lower()
    if suffix not in allowed_extensions:
        raise HTTPException(status_code=400, detail="Unsupported file type")
    content = await file.read()
    if len(content) > 15 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="File exceeds 15 MB")
    allowed_mime_types = {
        ".pdf": {"application/pdf"},
        ".jpg": {"image/jpeg"},
        ".jpeg": {"image/jpeg"},
        ".png": {"image/png"},
    }
    if file.content_type not in allowed_mime_types[suffix]:
        raise HTTPException(status_code=400, detail="Unsupported MIME type")
    if suffix == ".pdf" and not content.startswith(b"%PDF-"):
        raise HTTPException(status_code=400, detail="Invalid PDF signature")
    if suffix in {".jpg", ".jpeg"} and not content.startswith(b"\xff\xd8\xff"):
        raise HTTPException(status_code=400, detail="Invalid JPEG signature")
    if suffix == ".png" and not content.startswith(b"\x89PNG\r\n\x1a\n"):
        raise HTTPException(status_code=400, detail="Invalid PNG signature")
    document_id = f"DOC-{secrets.token_hex(8)}"
    owner_dir = DOCUMENT_STORAGE / owner_id
    owner_dir.mkdir(parents=True, exist_ok=True)
    storage_path = owner_dir / f"{document_id}{suffix}"
    storage_path.write_bytes(content)
    db.execute(
        "INSERT INTO documents "
        "(id, claim_id, owner_id, name, category, size_bytes, status, created_at, storage_path) "
        "VALUES (?, ?, ?, ?, ?, ?, 'uploaded', ?, ?)",
        (
            document_id,
            claim_id,
            owner_id,
            file.filename,
            category,
            len(content),
            time.strftime("%Y-%m-%dT%H:%M:%SZ"),
            str(storage_path),
        ),
    )
    db.commit()
    return {"id": document_id, "status": "uploaded"}


@app.get("/claims/{claim_id}/documents")
def list_documents(
    claim_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    rows = db.execute(
        "SELECT * FROM documents WHERE claim_id = ? AND owner_id = ? "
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
    result = db.execute(
        "DELETE FROM documents WHERE id = ? AND claim_id = ? AND owner_id = ?",
        (document_id, claim_id, owner_id),
    )
    db.commit()
    if storage_path:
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
    db.commit()
    return {"id": appeal_id, "approved": False}


@app.get("/claims/{claim_id}/events")
def list_events(
    claim_id: str,
    owner_id: str = Depends(current_user),
    db=Depends(get_db),
):
    rows = db.execute(
        "SELECT * FROM claim_events WHERE claim_id = ? AND owner_id = ? "
        "ORDER BY created_at DESC",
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
    event_id = f"EVT-{secrets.token_hex(8)}"
    db.execute(
        "INSERT INTO claim_events "
        "(id, claim_id, owner_id, title, detail, created_at) "
        "VALUES (?, ?, ?, ?, ?, ?)",
        (
            event_id,
            claim_id,
            owner_id,
            title,
            detail,
            time.strftime("%Y-%m-%dT%H:%M:%SZ"),
        ),
    )
    db.commit()
    return {"id": event_id}


class AIProvider:
    @staticmethod
    def analyze(claim_id: str, documents: list[str]) -> dict:
        provider = os.getenv("AI_PROVIDER", "demo").lower()
        if provider == "demo" or not os.getenv("AI_API_KEY"):
            return {
                "mode": "demo",
                "claim_id": claim_id,
                "findings": [],
                "evidence_gaps": [
                    "No external AI provider was configured.",
                    "Uploaded documents must be reviewed before any conclusion.",
                ],
                "conflicts": [],
                "notice": "Deterministic demo response; no policy clauses or medical findings were fabricated.",
            }
        return {
            "mode": "external",
            "claim_id": claim_id,
            "findings": [],
            "evidence_gaps": [],
            "conflicts": [],
            "notice": "External AI adapter is configured but provider implementation is not installed.",
        }


@app.post("/claims/{claim_id}/analysis")
def run_analysis(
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
    documents = db.execute(
        "SELECT name FROM documents WHERE claim_id = ? AND owner_id = ?",
        (claim_id, owner_id),
    ).fetchall()
    return AIProvider.analyze(
        claim_id,
        [row["name"] for row in documents],
    )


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
    content = (
        "Dear Appeals Review Team,\n\n"
        f"I request review of claim {claim_id}. "
        f"The claim is for {claim['hospital_name']} from policy "
        f"{claim['policy_number']}. "
        "Please review the actual uploaded evidence before making a decision.\n\n"
        "No policy clause or medical conclusion is asserted unless it is supported "
        "by an uploaded source document.\n\nSincerely,"
    )
    appeal_id = f"APPEAL-{secrets.token_hex(8)}"
    now = time.strftime("%Y-%m-%dT%H:%M:%SZ")
    db.execute(
        "INSERT INTO appeal_drafts "
        "(id, claim_id, owner_id, content, approved, created_at, updated_at) "
        "VALUES (?, ?, ?, ?, 0, ?, ?)",
        (appeal_id, claim_id, owner_id, content, now, now),
    )
    db.commit()
    return {"id": appeal_id, "content": content, "approved": False}
