"""PDF validation, text extraction, scanned-PDF detection, and token-aware chunking.

Strictly isolated from AI provider execution. Never logs document text.
"""

import os
import re
import tempfile
from dataclasses import dataclass
from pathlib import Path
from typing import Protocol

from app.core.exceptions import AppError, BadRequestError, ExternalServiceError

PDF_MAGIC_HEADER = b"%PDF-"
ALLOWED_PDF_MIME_TYPES = frozenset(
    {
        "application/pdf",
        "application/x-pdf",
        "application/octet-stream",
    }
)
MIN_CHARS_PER_PAGE_FOR_TEXT = 25
APPROX_CHARS_PER_TOKEN = 4
DEFAULT_CHUNK_TARGET_CHARS = 6000
DEFAULT_CHUNK_OVERLAP_CHARS = 300


@dataclass(frozen=True)
class ExtractedPageText:
    page_number: int
    text: str
    char_count: int


@dataclass(frozen=True)
class ExtractedPdfDocument:
    file_name: str
    file_size_bytes: int
    page_count: int
    pages: list[ExtractedPageText]
    total_chars: int
    is_scanned_likely: bool
    ocr_used: bool = False
    warnings: list[str] | None = None


@dataclass(frozen=True)
class DocumentChunk:
    chunk_index: int
    start_page: int
    end_page: int
    text: str
    estimated_tokens: int


class DocumentOcrProvider(Protocol):
    """Optional OCR extension contract for scanned/image-only PDFs."""

    @property
    def is_available(self) -> bool: ...

    async def extract_text(self, pdf_path: Path, *, page_count: int) -> list[ExtractedPageText]: ...


class UnavailableOcrProvider:
    """Default honest OCR stub signaling that server-side OCR is not enabled."""

    @property
    def is_available(self) -> bool:
        return False

    async def extract_text(self, pdf_path: Path, *, page_count: int) -> list[ExtractedPageText]:
        raise AppError(
            "OCR is not configured on this server for scanned or image-only PDFs.",
            status_code=422,
            code="OCR_UNAVAILABLE",
        )


def normalize_extracted_text(raw: str) -> str:
    """Normalize whitespace and strip control characters without altering meaning."""
    if not raw:
        return ""
    cleaned = re.sub(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]", " ", raw)
    cleaned = cleaned.replace("\r\n", "\n").replace("\r", "\n")
    cleaned = re.sub(r"[ \t]+", " ", cleaned)
    cleaned = re.sub(r"\n{3,}", "\n\n", cleaned)
    return cleaned.strip()


def validate_pdf_upload_metadata(
    *,
    file_name: str | None,
    content_type: str | None,
    size_bytes: int,
    max_file_bytes: int,
) -> str:
    """Validate filename, MIME hint, and upload byte bounds before writing temp data."""
    safe_name = Path(file_name or "document.pdf").name.strip() or "document.pdf"
    if not safe_name.lower().endswith(".pdf"):
        raise BadRequestError("Only PDF files (.pdf) are supported.")

    normalized_mime = (content_type or "").split(";")[0].strip().lower()
    if normalized_mime and normalized_mime not in ALLOWED_PDF_MIME_TYPES:
        raise BadRequestError("Invalid file MIME type. Expected application/pdf.")

    if size_bytes <= 0:
        raise BadRequestError("The selected PDF file is empty.")

    if size_bytes > max_file_bytes:
        max_mb = max_file_bytes // (1024 * 1024)
        raise BadRequestError(
            f"PDF exceeds the maximum allowed size of {max_mb} MB."
        )

    return safe_name


def save_temp_pdf(pdf_bytes: bytes) -> Path:
    """Verify PDF magic header and persist bytes temporarily with restricted path."""
    if not pdf_bytes.startswith(PDF_MAGIC_HEADER):
        raise BadRequestError("Invalid PDF signature. The file does not appear to be a valid PDF.")

    fd, raw_path = tempfile.mkstemp(prefix="techhub_doclab_", suffix=".pdf")
    path = Path(raw_path)
    try:
        with os.fdopen(fd, "wb") as handle:
            handle.write(pdf_bytes)
    except Exception:
        cleanup_temp_file(path)
        raise
    return path


def cleanup_temp_file(path: Path | None) -> None:
    """Best-effort removal of temporary files (safe on failure paths)."""
    if path is None:
        return
    try:
        if path.exists():
            path.unlink()
    except OSError:
        pass


async def extract_pdf_document(
    pdf_path: Path,
    *,
    file_name: str,
    file_size_bytes: int,
    max_pages: int,
    ocr_provider: DocumentOcrProvider | None = None,
) -> ExtractedPdfDocument:
    """Extract normalized per-page text with explicit error handling for edge-case PDFs."""
    try:
        from pypdf import PdfReader
        from pypdf.errors import PdfReadError
    except ImportError as exc:
        raise ExternalServiceError(
            "PDF extraction dependency (pypdf) is not installed on the server."
        ) from exc

    try:
        reader = PdfReader(str(pdf_path))
    except PdfReadError as exc:
        raise BadRequestError("The PDF file appears corrupted or unreadable.") from exc
    except Exception as exc:
        raise BadRequestError("Unable to parse the selected PDF file.") from exc

    if reader.is_encrypted:
        try:
            decrypted = reader.decrypt("")
        except Exception:
            decrypted = 0
        if not decrypted:
            raise AppError(
                "Password-protected or encrypted PDFs cannot be summarized. "
                "Please unlock the PDF and try again.",
                status_code=422,
                code="PDF_ENCRYPTED",
            )

    try:
        page_count = len(reader.pages)
    except Exception as exc:
        raise BadRequestError("Could not read PDF page structure.") from exc

    if page_count <= 0:
        raise BadRequestError("The selected PDF contains no pages.")

    if page_count > max_pages:
        raise AppError(
            f"PDF has {page_count} pages, exceeding the limit of {max_pages} pages.",
            status_code=422,
            code="PDF_PAGE_LIMIT_EXCEEDED",
        )

    pages: list[ExtractedPageText] = []
    total_chars = 0
    for idx, page in enumerate(reader.pages, start=1):
        try:
            raw_text = page.extract_text() or ""
        except Exception:
            raw_text = ""
        normalized = normalize_extracted_text(raw_text)
        pages.append(
            ExtractedPageText(
                page_number=idx,
                text=normalized,
                char_count=len(normalized),
            )
        )
        total_chars += len(normalized)

    avg_chars = total_chars / max(page_count, 1)
    is_scanned_likely = total_chars == 0 or avg_chars < MIN_CHARS_PER_PAGE_FOR_TEXT
    warnings: list[str] = []
    ocr_used = False

    if is_scanned_likely:
        ocr = ocr_provider or UnavailableOcrProvider()
        if ocr.is_available:
            ocr_pages = await ocr.extract_text(pdf_path, page_count=page_count)
            ocr_total = sum(p.char_count for p in ocr_pages)
            if ocr_total > total_chars:
                pages = ocr_pages
                total_chars = ocr_total
                ocr_used = True
                is_scanned_likely = ocr_total == 0
        elif total_chars == 0:
            raise AppError(
                "This PDF appears to be scanned or image-only with no selectable text. "
                "Server-side OCR is not enabled yet.",
                status_code=422,
                code="PDF_IMAGE_ONLY",
            )
        else:
            warnings.append(
                "Low selectable text detected; some pages may be scanned images and "
                "could not be read because server-side OCR is not enabled."
            )

    if total_chars == 0:
        raise AppError(
            "No readable text was found in this PDF.",
            status_code=422,
            code="PDF_NO_TEXT",
        )

    return ExtractedPdfDocument(
        file_name=file_name,
        file_size_bytes=file_size_bytes,
        page_count=page_count,
        pages=pages,
        total_chars=total_chars,
        is_scanned_likely=is_scanned_likely,
        ocr_used=ocr_used,
        warnings=warnings or None,
    )


def chunk_extracted_pages(
    pages: list[ExtractedPageText],
    *,
    max_chunks: int,
    target_chars: int = DEFAULT_CHUNK_TARGET_CHARS,
    overlap_chars: int = DEFAULT_CHUNK_OVERLAP_CHARS,
) -> tuple[list[DocumentChunk], bool]:
    """Group normalized pages into token-aware chunks preserving page ranges.

    Returns `(chunks, was_truncated)`.
    """
    non_empty = [page for page in pages if page.char_count > 0]
    if not non_empty:
        return [], False

    chunks: list[DocumentChunk] = []
    buffer_parts: list[str] = []
    buffer_len = 0
    start_page: int | None = None
    end_page = non_empty[0].page_number
    was_truncated = False

    def flush_buffer() -> None:
        nonlocal buffer_parts, buffer_len, start_page
        if not buffer_parts or start_page is None:
            return
        combined = "\n\n".join(buffer_parts).strip()
        chunks.append(
            DocumentChunk(
                chunk_index=len(chunks) + 1,
                start_page=start_page,
                end_page=end_page,
                text=combined,
                estimated_tokens=max(1, len(combined) // APPROX_CHARS_PER_TOKEN),
            )
        )
        tail = combined[-overlap_chars:].strip() if overlap_chars > 0 and len(combined) > overlap_chars else ""
        buffer_parts = [f"[Continued context]\n{tail}"] if tail else []
        buffer_len = len(buffer_parts[0]) if buffer_parts else 0
        start_page = None

    for page in non_empty:
        page_text = page.text
        # Split oversized single page into slices so no single chunk exceeds target_chars.
        slice_start = 0
        while slice_start < len(page_text):
            slice_text = page_text[slice_start : slice_start + target_chars]
            slice_start += target_chars
            labeled = f"[Page {page.page_number}]\n{slice_text}"

            if buffer_len > 0 and buffer_len + len(labeled) + 2 > target_chars:
                flush_buffer()
                if len(chunks) >= max_chunks:
                    was_truncated = True
                    return chunks, was_truncated

            if start_page is None:
                start_page = page.page_number
            end_page = page.page_number
            buffer_parts.append(labeled)
            buffer_len += len(labeled) + 2

    if buffer_parts:
        if len(chunks) < max_chunks:
            flush_buffer()
        else:
            was_truncated = True

    return chunks, was_truncated
