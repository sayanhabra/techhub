# Phase 16.15 offline verification

26 December 2026 · Windows · Asia/Kolkata

## Decision

Phase 17 can proceed independently when authorized. Phase 17 has not started. Hold production sign-off. No Gemini, paid AI, or image generation/editing APIs were used. No billing or provider changes were made. Offline results establish deterministic behavior only.

## Backend

Python compileall on app and tests and Ruff on app/modules/ai_vision_studio and tests/test_ai_vision_studio.py passed. Full SQLite pytest passed 59/59 with outbound socket connections blocked except loopback. The initial network guard also blocked Windows asyncio loopback and was corrected before the successful runs.

The 14-route stub smoke test checks HTTP 200, mock flag, zero cost and data. Eleven distinct routes used by the twelve workspaces also replayed deterministic JSON through strict provider parsing, with a fake provider substituted before any requests. Each rejected invalid language and invalid image input, handled simulated timeout, empty and malformed output, and then charged only for the valid result. This covers common validation. It does not exhaust every individual option or prove live model accuracy.

| Workspace | Route | Live Gemini |
|---|---|---|
| Scene Explainer | analyze | Previous success, historical only |
| Table Extractor | table | Previous success, historical only |
| Object Detector | scene | BLOCKED — API quota exhausted |
| Quality Inspector | analyze | BLOCKED — API quota exhausted |
| Smart OCR | ocr | BLOCKED — API quota exhausted |
| Handwriting Reader | handwriting | BLOCKED — API quota exhausted |
| Receipt Scanner | receipt | BLOCKED — API quota exhausted |
| Product Listing Vision | product-listing | BLOCKED — API quota exhausted |
| Brand Asset Checker | product-photo | BLOCKED — API quota exhausted |
| Alt Text Generator | alt-text | BLOCKED — API quota exhausted |
| Image Caption Studio | caption | BLOCKED — API quota exhausted |
| Visual Translator | translate-image | BLOCKED — API quota exhausted |

The two historical results are carried forward from the user's record. No new live calls were made. Quality Inspector shares Scene Explainer's analysis contract and Brand Asset Checker uses product-photo analysis. Dedicated quality and brand assessment behavior remains unproven.

## Local tools and Flutter

- Color Palette Extractor found the dominant blue in a 20 × 20 partially transparent PNG. A separate palette file export was not established.
- Social Crop Advisor returned decodable 100 × 100 image bytes from a 200 × 100 image. Gallery delivery was not tested.
- Product Photo Enhancer and Lighting Fixer both open the shared offline Image Editor. Synthetic contrast/saturation and brightness adjustments changed the expected pixels. Both PNG file exports decoded at 120 × 80 and preserved transparent and opaque pixels. No separate automatic enhancement presets were established.
- Background Remover lacks a bundled verified segmentation model. Real cutouts, boundary quality and alpha export are blocked.
- All five local catalog estimates are now zero. The local tests use no provider or billing client. No physical-device balance measurement was made.
- Portrait Retoucher, Style Transfer and Image Upscaler still route to Coming Soon.

The workspace matrix covers 12 tools × 3 languages × 2 layouts (360 × 720 dark and 900 × 720 light). Shared result view tests exercise loading, timeout text, empty sections, Unicode, clipboard, save and share callbacks. Storage tests cover owner isolation, favorites, retention and TXT/JSON Unicode exports. Neither native Android delivery nor every tool-specific result-to-export flow was exercised. ADB listed no attached device. Screen reader testing remains outstanding.

## Credits and security

Successful mock deductions and provider rollback passed. Two concurrent 2-credit SQLite reservations against a 3-credit balance produced one success and one rejection, leaving 1 credit. This tests atomic reservation, not full simultaneous provider requests. The duplicate guard passed in isolation. No call site in the Vision routes was found. Retry protection remains a release risk. Unconfigured studio endpoints returned 501. No separate persisted balance comparison was made for every disabled UI tool.

Auth, owner isolation, MIME mismatch, malformed files, bounded uploads, WebP decompression bomb and rate limiting tests passed. A pattern scan of Flutter lib found no common embedded Gemini or OpenAI key patterns. This is not a complete binary or secret audit. Metadata filtering and default retention tests passed. Temporary file deletion and production log retention still require operational review.

The Dockerfile starts Uvicorn without a worker count. Verify actual deployment replicas and environment before release. Keep one worker until distributed rate limiting and idempotency are implemented. Add an edge upload limit. Recheck concurrency on the production database.

## Build and verification record

Flutter pub get --offline and gen-l10n succeeded. Full flutter test passed 246/246. The initial run detected three local credit estimate mismatches across locales and an unrelated PDF filename collision. The PDF test passed on rerun without code changes, so the timing risk remains. After a braces-only lint fix, flutter analyze reported no issues and all six focused tests passed again. The matrix also checked localized Run semantics and missing-image rejection.

Temporary files used D: and reversible NTFS compression saved about 1.2 GB in C: Gradle transforms. The extra cache copy was removed. Keep build commands sequential. On this Flutter SDK, --no-pub skipped release-specific regeneration and retained the integration_test plugin. The successful release command was flutter build appbundle --release. No live provider was used. The suite tested disabled routes only in-process against the stub ASGI app.

Artifact times use Asia/Kolkata and reflect local filesystem modification times.

- D:\TechHub\flutter_app\build\app\outputs\flutter-apk\app-debug.apk — 210,845,632 bytes, 26 Dec 2026 22:55:46. SHA-256 8391C64BCD16D22295A5C7D29FC7DF2912E4BED06D7CF5D3A756C2B687B5B170
- D:\TechHub\flutter_app\build\app\outputs\bundle\release\app-release.aab — 98,416,794 bytes, 26 Dec 2026 23:24:20. SHA-256 FD543D2C321BC23E189C6DC9CAFB2E7DEC00140F593C6DE7211A5C21C215A002

JDK jarsigner returned jar verified. Warnings include a self-signed certificate with no trusted chain, no signature timestamp and unsigned POSIX attributes. No Play Console key comparison or upload was performed.

