"""S3-compatible object storage service for wallpapers, ringtones, and media assets."""

import logging
import re
from functools import lru_cache

import boto3
from botocore.client import BaseClient
from botocore.config import Config as BotoConfig
from botocore.exceptions import BotoCoreError, ClientError

from app.core.config import Settings, get_settings
from app.core.exceptions import BadRequestError

logger = logging.getLogger("techhub.storage")

ALLOWED_OBJECT_PREFIXES = (
    "ringtones/",
    "notifications/",
    "alarms/",
    "wallpapers/",
    "thumbnails/",
)
OBJECT_KEY_PATTERN = re.compile(r"^[a-z0-9][a-z0-9/_-]{1,240}\.[a-z0-9]{2,8}$")
UNSAFE_FILENAME_PATTERN = re.compile(r"[\x00-\x1f\x7f/\\\"\';<>]")
MAX_MEDIA_FILE_SIZE_BYTES = 26_214_400  # 25 MB
ALLOWED_MEDIA_MIME_TYPES = frozenset(
    {
        "audio/mpeg",
        "audio/mp3",
        "audio/ogg",
        "audio/wav",
        "audio/mp4",
        "audio/aac",
        "image/jpeg",
        "image/png",
        "image/webp",
    }
)


def validate_object_key(object_key: str) -> str:
    """Validate relative S3 object keys against traversal and disallowed prefixes."""
    normalized = object_key.strip()
    if (
        not normalized
        or normalized.startswith("/")
        or ".." in normalized
        or "\\" in normalized
        or "//" in normalized
        or not OBJECT_KEY_PATTERN.fullmatch(normalized)
        or not normalized.startswith(ALLOWED_OBJECT_PREFIXES)
    ):
        raise BadRequestError(
            "Invalid S3 object key. Must be a lowercase relative path under "
            f"{ALLOWED_OBJECT_PREFIXES} with a valid file extension."
        )
    return normalized


def validate_safe_filename(filename: str) -> str:
    """Reject unsafe download filenames containing path traversal or header injection chars."""
    if (
        not filename
        or ".." in filename
        or UNSAFE_FILENAME_PATTERN.search(filename)
        or len(filename) > 160
    ):
        raise BadRequestError("Unsafe filename")
    return filename


class ObjectStorageService:
    """Generates presigned or public URLs for S3-compatible media assets."""

    def __init__(self, settings: Settings) -> None:
        self._settings = settings
        self._client: BaseClient | None = None
        if settings.s3_access_key_id and settings.s3_secret_access_key:
            self._client = boto3.client(
                "s3",
                endpoint_url=settings.s3_endpoint_url,
                region_name=settings.s3_region,
                aws_access_key_id=settings.s3_access_key_id,
                aws_secret_access_key=settings.s3_secret_access_key,
                config=BotoConfig(signature_version="s3v4"),
            )

    def build_download_url(self, object_key: str, *, filename: str | None = None) -> str:
        """Return a presigned GET URL when S3 credentials are configured, else public URL."""
        clean_key = validate_object_key(object_key)
        safe_name = validate_safe_filename(filename) if filename is not None else None
        if self._client is not None:
            params: dict[str, str] = {
                "Bucket": self._settings.s3_bucket_name,
                "Key": clean_key,
            }
            if safe_name:
                params["ResponseContentDisposition"] = f'attachment; filename="{safe_name}"'
            try:
                return self._client.generate_presigned_url(
                    "get_object",
                    Params=params,
                    ExpiresIn=self._settings.s3_presigned_expires_seconds,
                )
            except (BotoCoreError, ClientError) as exc:
                logger.warning("Failed to sign S3 URL for %s: %s", clean_key, exc)

        base = (self._settings.s3_public_base_url or "https://cdn.techhub.local").rstrip("/")
        return f"{base}/{clean_key}"

    def build_upload_url(self, object_key: str, content_type: str) -> str:
        """Return a presigned PUT URL for admin media uploads."""
        clean_key = validate_object_key(object_key)
        if content_type not in ALLOWED_MEDIA_MIME_TYPES:
            raise BadRequestError("Unsupported media content type")
        if self._client is not None:
            try:
                return self._client.generate_presigned_url(
                    "put_object",
                    Params={
                        "Bucket": self._settings.s3_bucket_name,
                        "Key": clean_key,
                        "ContentType": content_type,
                    },
                    ExpiresIn=self._settings.s3_presigned_expires_seconds,
                )
            except (BotoCoreError, ClientError) as exc:
                logger.warning("Failed to sign S3 upload URL for %s: %s", clean_key, exc)

        base = (self._settings.s3_public_base_url or "https://cdn.techhub.local").rstrip("/")
        return f"{base}/{clean_key}"


@lru_cache(maxsize=1)
def get_storage_service() -> ObjectStorageService:
    """Return cached S3 object storage service."""
    return ObjectStorageService(get_settings())
