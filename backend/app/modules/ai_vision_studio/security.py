"""Upload validation constants and security rules for AI Vision Studio."""

import re
import struct
from dataclasses import dataclass

from fastapi import UploadFile

from app.core.exceptions import BadRequestError

ALLOWED_IMAGE_MIME_TYPES: frozenset[str] = frozenset(
    {
        "image/jpeg",
        "image/png",
        "image/webp",
    }
)
MAX_UPLOAD_BYTES: int = 10 * 1024 * 1024  # 10 MiB
MAX_IMAGE_DIMENSION: int = 4096  # px (width or height)
MAX_IMAGE_PIXELS: int = 16_777_216  # 4096 x 4096
TEMP_FILE_TTL_SECONDS: int = 300


@dataclass(frozen=True)
class VisionUploadPolicy:
    """Publicly advertised upload constraints (no server paths or secrets)."""

    allowed_mime_types: tuple[str, ...] = ("image/jpeg", "image/png", "image/webp")
    max_upload_bytes: int = MAX_UPLOAD_BYTES
    max_image_dimension: int = MAX_IMAGE_DIMENSION
    strip_metadata_on_upload: bool = True
    temp_file_ttl_seconds: int = TEMP_FILE_TTL_SECONDS


DEFAULT_UPLOAD_POLICY = VisionUploadPolicy()


def detect_image_mime_from_bytes(data: bytes) -> str | None:
    """Inspect binary magic bytes (never trusts client-supplied Content-Type)."""
    if len(data) >= 3 and data[:3] == b"\xff\xd8\xff":
        return "image/jpeg"
    if len(data) >= 8 and data[:8] == b"\x89PNG\r\n\x1a\n":
        return "image/png"
    if len(data) >= 12 and data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        return "image/webp"
    return None


_UNSAFE_FILENAME_CHARS = re.compile(r"[^A-Za-z0-9._-]")


def sanitize_filename(raw: str | None) -> str:
    """Strip directory traversal components and unsafe characters from filenames."""
    if not raw:
        return "upload"
    base = raw.replace("\\", "/").split("/")[-1].strip()
    cleaned = _UNSAFE_FILENAME_CHARS.sub("_", base).lstrip(".")
    return cleaned[:100] or "upload"


async def read_upload_bounded(
    file: UploadFile,
    *,
    max_bytes: int = MAX_UPLOAD_BYTES,
    chunk_size: int = 1024 * 64,
) -> bytes:
    """Read an UploadFile up to max_bytes without buffering unbounded payloads in RAM."""
    chunks: list[bytes] = []
    total = 0
    while True:
        chunk = await file.read(chunk_size)
        if not chunk:
            break
        total += len(chunk)
        if total > max_bytes:
            await file.close()
            raise BadRequestError("Image size exceeds the 10 MB upload limit.")
        chunks.append(chunk)
    await file.close()
    if total == 0:
        raise BadRequestError("Uploaded image file is empty.")
    return b"".join(chunks)


def _parse_webp_dimensions(data: bytes) -> tuple[int, int] | None:
    """Parse canvas dimensions from WebP VP8X, VP8, or VP8L chunks."""
    if len(data) < 21 or data[:4] != b"RIFF" or data[8:12] != b"WEBP":
        return None
    chunk_type = data[12:16]
    if chunk_type == b"VP8X" and len(data) >= 30:
        width = 1 + int.from_bytes(data[24:27], "little")
        height = 1 + int.from_bytes(data[27:30], "little")
        return width, height
    # Lossy keyframe header starts at byte 20; start code 0x9d012a sits at bytes 23..26.
    if chunk_type == b"VP8 " and len(data) >= 30 and data[23:26] == b"\x9d\x01\x2a":
        width = struct.unpack("<H", data[26:28])[0] & 0x3FFF
        height = struct.unpack("<H", data[28:30])[0] & 0x3FFF
        return width, height
    if chunk_type == b"VP8L" and len(data) >= 25 and data[20] == 0x2F:
        bits = struct.unpack("<I", data[21:25])[0]
        width = (bits & 0x3FFF) + 1
        height = ((bits >> 14) & 0x3FFF) + 1
        return width, height
    return None


def _parse_png_dimensions(data: bytes) -> tuple[int, int] | None:
    if len(data) >= 24 and data[12:16] == b"IHDR":
        width, height = struct.unpack(">II", data[16:24])
        return int(width), int(height)
    return None


def _parse_jpeg_dimensions(data: bytes) -> tuple[int, int] | None:
    i = 2
    n = len(data)
    while i < n:
        if data[i] != 0xFF:
            break
        while i < n and data[i] == 0xFF:
            i += 1
        if i >= n:
            break
        marker = data[i]
        i += 1
        if marker in {0xD8, 0xD9} or (0xD0 <= marker <= 0xD7):
            continue
        if i + 2 > n:
            break
        seg_len = struct.unpack(">H", data[i : i + 2])[0]
        if seg_len < 2 or i + seg_len > n:
            break
        if marker in {0xC0, 0xC1, 0xC2} and i + 7 <= n:
            height, width = struct.unpack(">HH", data[i + 3 : i + 7])
            return int(width), int(height)
        i += seg_len
    return None


def validate_upload_metadata(
    *,
    mime_type: str,
    size_bytes: int,
    width: int | None = None,
    height: int | None = None,
) -> None:
    """Reject unsupported MIME types, oversized payloads, and extreme dimensions."""
    normalized_mime = mime_type.strip().lower()
    if normalized_mime not in ALLOWED_IMAGE_MIME_TYPES:
        raise BadRequestError("Unsupported image format. Use JPEG, PNG, or WebP.")
    if size_bytes <= 0 or size_bytes > MAX_UPLOAD_BYTES:
        raise BadRequestError("Image size exceeds the 10 MB upload limit.")
    if width is not None and height is not None:
        if width <= 0 or height <= 0:
            raise BadRequestError("Invalid image dimensions.")
        if width > MAX_IMAGE_DIMENSION or height > MAX_IMAGE_DIMENSION:
            raise BadRequestError("Image dimensions exceed the maximum allowed size.")
        if width * height > MAX_IMAGE_PIXELS:
            raise BadRequestError("Image pixel count exceeds the maximum allowed limit.")


def validate_uploaded_image_bytes(
    data: bytes,
    *,
    declared_mime: str | None = None,
) -> str:
    """Validate real magic bytes, size, and header dimensions (no raw payload logged)."""
    detected = detect_image_mime_from_bytes(data)
    if detected is None:
        raise BadRequestError("Unsupported or corrupted image file.")
    if declared_mime is not None:
        norm = declared_mime.strip().lower()
        if norm and norm != detected:
            raise BadRequestError("Declared image type does not match file signature.")

    dims: tuple[int, int] | None = None
    if detected == "image/png":
        dims = _parse_png_dimensions(data)
    elif detected == "image/jpeg":
        dims = _parse_jpeg_dimensions(data)
    elif detected == "image/webp":
        dims = _parse_webp_dimensions(data)

    validate_upload_metadata(
        mime_type=detected,
        size_bytes=len(data),
        width=dims[0] if dims else None,
        height=dims[1] if dims else None,
    )
    return detected
