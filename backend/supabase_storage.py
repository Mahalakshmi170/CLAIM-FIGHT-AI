import os
from urllib.parse import quote

import httpx


BUCKET = os.getenv("SUPABASE_STORAGE_BUCKET", "claim-documents")


class SupabaseStorageError(RuntimeError):
    pass


def _config():
    url = os.getenv("SUPABASE_URL", "").rstrip("/")
    key = os.getenv("SUPABASE_SECRET_KEY", "")

    if not url or not key.startswith("sb_secret_"):
        raise SupabaseStorageError(
            "Supabase Storage configuration is missing or invalid."
        )

    return url, {"apikey": key}


def upload_object(path: str, content: bytes, content_type: str):
    url, headers = _config()
    headers["Content-Type"] = content_type
    headers["x-upsert"] = "false"

    endpoint = (
        f"{url}/storage/v1/object/"
        f"{quote(BUCKET, safe='')}/{quote(path, safe='/')}"
    )

    try:
        response = httpx.post(
            endpoint,
            headers=headers,
            content=content,
            timeout=60.0,
        )
        response.raise_for_status()
        return path
    except httpx.HTTPError as error:
        raise SupabaseStorageError(
            "Supabase Storage upload failed."
        ) from error


def download_object(path: str) -> bytes:
    url, headers = _config()

    endpoint = (
        f"{url}/storage/v1/object/"
        f"{quote(BUCKET, safe='')}/{quote(path, safe='/')}"
    )

    try:
        response = httpx.get(
            endpoint,
            headers=headers,
            timeout=60.0,
        )
        response.raise_for_status()
        return response.content
    except httpx.HTTPError as error:
        raise SupabaseStorageError(
            "Supabase Storage download failed."
        ) from error


def delete_object(path: str):
    url, headers = _config()
    endpoint = (
        f"{url}/storage/v1/object/"
        f"{quote(BUCKET, safe='')}/{quote(path, safe='/')}"
    )

    try:
        response = httpx.delete(
            endpoint,
            headers=headers,
            timeout=30.0,
        )
        response.raise_for_status()
    except httpx.HTTPError as error:
        raise SupabaseStorageError(
            "Supabase Storage deletion failed."
        ) from error
