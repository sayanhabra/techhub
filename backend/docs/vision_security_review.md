# AI Vision Studio — Security Review & Threat Model (Phase 16.11)

> **Scope note:** This is a defensive engineering review and hardening pass. It does **not** claim that TechHub+ is hacker-proof or completely immune to attack. No automated tests or destructive security scans were run during this phase.

## 1. Threat Model

| Threat | Affected Component | Existing Protection | Implemented Mitigation (Phase 16.11) | Residual Risk | Required Future Work |
|---|---|---|---|---|---|
| Unbounded upload / RAM exhaustion (DoS) | `router.py` upload endpoints | Post-read 10 MiB check in `validate_uploaded_image_bytes` | Added chunked `read_upload_bounded()` (`64 KiB` chunks, closes file immediately above 10 MiB) across all Vision upload routes | Concurrent large uploads can still pressure a single Render worker | Add reverse-proxy / ASGI body-size limit (`client_max_body_size`) |
| WebP decompression bomb | `security.py` header validation | PNG & JPEG dimension checks (`<= 4096 px`, `<= 16.7 MP`) | Added `_parse_webp_dimensions()` for `VP8X`, `VP8 `, and `VP8L` chunks | Malformed chunk layouts not fully decoded server-side | Add sandboxed decode check if server-side raster editing is ever added |
| MIME spoofing & corrupt files | `security.py` | Binary magic-byte inspection (`JPEG`, `PNG`, `WebP`) + mismatch rejection | Preserved; `sanitize_filename()` added to strip path traversal (`..`, `/`, `\`) | Polyglot files with valid image headers could still pass header checks | Re-encode images server-side or client-side (Flutter preprocessor already re-encodes) |
| Indirect prompt injection via images / OCR | `intelligence_service.py`, `ocr_service.py`, `commerce_service.py`, `creative_service.py` | System prompt instructs model to treat image text as untrusted data; strict Pydantic JSON output validation; zero tool-calling / code-exec / URL-fetch privileges | Verified no image content can read secrets, mutate credits, invoke privileged operations, or access other users' data | **Prompt injection cannot be completely eliminated** in LLMs (model output text can still be influenced) | Keep strict UI rendering (plain text, never HTML/JS eval) and server-side validation |
| Unauthorized cross-user access | Backend endpoints & Flutter local history | All cloud AI endpoints require `Depends(get_current_user)`; Flutter history is strictly keyed by `ownerUserId` with cross-owner write rejection | Verified all paid/cloud Vision endpoints require JWT auth; `VisionHistoryItem.sanitizeMetadata()` strips sensitive keys | Local device root/backup access can read `SharedPreferences` | Encrypt sensitive local OCR records at rest if high-sensitivity storage is required |
| Credit bypass / double deduction / negative balance | `app/modules/ai/service.py`, `cost_router.py` | Atomic SQL reservation inside transaction; `db.rollback()` refunds on failure | Added `VisionIdempotencyGuard` and `VisionCircuitBreaker` in Phase 16.10 | Both guards and `InMemorySlidingWindowLimiter` are **single-worker process-local** | Migrate rate limiter, idempotency guard, and circuit breaker to Redis before multi-worker scaling |
| Sensitive data leakage in logs | `telemetry.py`, `vision_history_item.dart` | No raw images, base64, OCR text, prompts, or API keys logged | Verified `emit_vision_telemetry()` logs only operational metrics & counts | Third-party SDKs or proxy access logs could capture headers if misconfigured | Periodic log audit & retention policy enforcement |

## 2. Security Hardening Summary

### Fixed Vulnerabilities
1. **Unbounded `UploadFile.read()` in `router.py`:** Replaced all `await file.read()` calls with `await read_upload_bounded(file)` so oversized payloads are aborted during streaming without buffering entire files in memory.
2. **Missing WebP dimension parsing in `security.py`:** Added `_parse_webp_dimensions()` covering `VP8X`, `VP8 `, and `VP8L` so WebP images enforce the same `4096 px` / `16.7 MP` limits as PNG and JPEG.
3. **Filename sanitization helper:** Added `sanitize_filename()` in `security.py` to strip directory traversal sequences and unsafe characters before any filename is used in exports or temp handling.

### Verified Controls
- **Authentication:** Every cloud AI execution route (`/analyze`, `/caption`, `/ask`, `/scene`, `/ocr`, `/handwriting`, `/translate-image`, `/receipt`, `/product-description`, `/product-listing`, `/product-photo`, `/visual-ad`, `/studio/background-generate`, `/studio/restyle`, `/alt-text`, `/creative-text`, `/generate-image`) requires `Depends(get_current_user)`.
- **Public read-only routes:** Only `/features`, `/pricing`, and `/studio/capabilities` are unauthenticated and return static non-sensitive metadata (rate-limited via `vision_features_limit`).
- **API keys:** Kept backend-only inside server environment config; never returned in API responses or embedded in Flutter.
- **No silent expensive fallback:** Unconfigured image generation/editing endpoints fail honestly with `HTTP 501` and charge `0` credits.
- **Data minimization:** Flutter client preprocesses & strips EXIF metadata before upload; original uploaded images are never persisted in history by default.

### Infrastructure Limitations
- `InMemorySlidingWindowLimiter`, `VisionCircuitBreaker`, and `VisionIdempotencyGuard` are **single-worker, process-local**. Multi-instance deployments require Redis for distributed enforcement.
- Request body limits rely on application-level streaming reads; adding an edge/proxy cap (e.g., Cloudflare / Nginx) provides earlier protection.
- Local history is stored in `SharedPreferences` (not encrypted at rest); sensitive OCR results default to `persistByDefault: false` with a 7-day cap if explicitly saved.

### Deferred Production Improvements
- Redis-backed distributed rate limiting, idempotency keys, and circuit breaker state.
- Encrypted local storage for opt-in sensitive OCR/receipt records.
- Automated security regression tests and dependency vulnerability scanning in CI.
- Explicit user-facing disclosure check regarding third-party AI provider data retention/training policies.
