import os
import sqlite3
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
DATABASE_URL = os.getenv("DATABASE_URL", f"sqlite:///{BASE_DIR / 'claim_fight.db'}")
DB_PATH = Path(DATABASE_URL.removeprefix("sqlite:///"))

MIGRATION_SQL = """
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
    storage_path TEXT,
    extracted_text TEXT,
    extraction_status TEXT NOT NULL DEFAULT 'unknown',
    created_at TEXT NOT NULL,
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


def migrate():
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    with sqlite3.connect(DB_PATH) as connection:
        connection.executescript(MIGRATION_SQL)
        event_columns = {
            row[1] for row in connection.execute("PRAGMA table_info(claim_events)")
        }
        if "event_type" not in event_columns:
            connection.execute(
                "ALTER TABLE claim_events ADD COLUMN "
                "event_type TEXT NOT NULL DEFAULT 'activity'"
            )
        if "status" not in event_columns:
            connection.execute("ALTER TABLE claim_events ADD COLUMN status TEXT")
        if "storage_path" not in {
            row[1] for row in connection.execute("PRAGMA table_info(documents)")
        }:
            connection.execute("ALTER TABLE documents ADD COLUMN storage_path TEXT")
        if "extracted_text" not in {
            row[1] for row in connection.execute("PRAGMA table_info(documents)")
        }:
            connection.execute("ALTER TABLE documents ADD COLUMN extracted_text TEXT")
        if "extraction_status" not in {
            row[1] for row in connection.execute("PRAGMA table_info(documents)")
        }:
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


if __name__ == "__main__":
    migrate()
    print(f"Migrated SQLite database: {DB_PATH}")
