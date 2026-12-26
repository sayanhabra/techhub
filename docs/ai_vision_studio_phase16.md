# TechHub+ AI Vision Studio — Architecture & Phase 16.12 Audit Report

> **Verification status:** All backend and Flutter code listed below has been **statically verified** (`compileall`, `ruff check`, `flutter gen-l10n`, `flutter analyze`). **Automated tests, physical-device QA, and live paid AI API calls were intentionally NOT executed in Phase 16.12.**

## 1. Module Architecture
AI Vision Studio is an independent feature-first module layered over shared TechHub+ infrastructure:

- **Flutter:** `flutter_app/lib/features/ai_vision_studio/`
  - `domain/` — `VisionTool`, `VisionRemoteCatalog`, `VisionImageInput`, `VisionHistoryItem`, `VisionRetentionPolicy`
  - `data/` — catalog, remote datasources, isolate preprocessor (`VisionImagePreprocessor`), `VisionHistoryStore` (`SharedPreferences`, owner-scoped, ref-counted file cleanup), `vision_export_service.dart` (TXT/DOCX/JSON/PNG/JPEG + `SharePlus`, no multilingual PDF)
  - `presentation/` — `VisionStudioDashboardScreen`, `VisionHistoryScreen`, `VisionToolWorkspace`, `VisionImageComparison`, `VisionImageInputWorkspace`, `VisionResultView`, `VisionReceiptCard`, Riverpod providers, and `vision_studio_local_bridge.dart`
- **FastAPI Backend:** `backend/app/modules/ai_vision_studio/`
  - `registry.py`, `pricing.py`, `cost_router.py`, `telemetry.py`, `security.py`, `router.py`
  - Services: `intelligence_service.py`, `ocr_service.py`, `commerce_service.py`, `creative_service.py`, `studio_providers.py`
  - Mounted under `/api/v1/ai/vision`

## 2. Shared Infrastructure Integration
- **Main Dashboard:** Single `VisionStudioEntryCard` on `home_screen.dart` (no duplicate navigation entries).
- **Routes & Deep Links:** `/ai-vision-studio`, `/ai-vision-studio/history`, `/ai-vision-studio/favorites` in `app_routes.dart` / `app_router.dart`.
- **Credit Wallet & Subscriptions:** Reuses `documentLabCreditBalanceProvider` (Flutter) and `app/modules/ai/service.py` (`get_or_refresh_credits`, `reserve_ai_credits`) (Backend). Existing production subscription prices are unchanged.
- **Image Tools Reuse:** Local background removal & deterministic enhancements bridge to existing `lib/features/image_tools/background_remover/` and `lib/features/image_tools/editor/` (0 credits).
- **AI Writing Lab Reuse:** `vision_export_service.dart` reuses `WritingExport.txt` and `WritingExport.docx` for UTF-8 Bengali/Hindi-safe exports.
- **Localization:** 120 `vision*` keys verified with exact parity across `app_en.arb`, `app_bn.arb`, and `app_hi.arb` (`missingBn=0`, `missingHi=0`).

## 3. Feature Availability Strategy
- **Fully implemented local tools (0 credits):** `color_palette_extractor`, `product_photo_enhancer`, `background_remover`, `lighting_fixer`, `social_crop_advisor`.
- **Implemented cloud vision / OCR tools (Gemini OpenAI-compatible gateway):** Multimodal analysis, caption, Q&A, scene/object analysis, smart OCR, handwriting, image translation, receipt scanner, product description, product listing, product photo analysis, visual ad copy, alt text, creative text.
- **Provider-dependent generative tools (`HTTP 501`, 0 credits charged):** `portrait_retoucher`, `style_transfer`, `image_upscaler` (`/studio/background-generate`, `/studio/restyle`, `/generate-image`). Marked unavailable until a dedicated image generation/editing provider is configured.

## 4. Required Backend Environment Configuration
Reuses existing TechHub+ AI gateway environment variables (no new mandatory secrets):
- `AI_PROVIDER` (default `stub`; set `openai_compatible` for live Gemini)
- `AI_API_BASE_URL` (OpenAI-compatible Gemini endpoint)
- `AI_DEFAULT_MODEL` (configured Flash/Flash-Lite model)
- `AI_API_KEY` (backend-only secret — never committed or exposed in Flutter)
- `AI_FREE_DAILY_CREDITS` (existing wallet allowance)

See [vision_cost_optimization.md](file:///d:/TechHub/backend/docs/vision_cost_optimization.md) for pricing/limits and [vision_security_review.md](file:///d:/TechHub/backend/docs/vision_security_review.md) for the threat model.

## 5. Android Permissions & Storage Review
- `AndroidManifest.xml` declares only `INTERNET` and legacy `WRITE_EXTERNAL_STORAGE` (`maxSdkVersion="29"` for Android 9/10 MediaStore compatibility).
- No broad `READ_EXTERNAL_STORAGE` or `MANAGE_EXTERNAL_STORAGE` permissions are requested.
- Gallery selection uses modern intent/photo-picker flows; system camera intent is used without unnecessary broad `CAMERA` permission declarations.
- Temporary preprocessed images live in app cache and are never stored permanently as raw uploads in history.

## 6. Image Retention Policy
- **Text-only results:** 90 days local retention.
- **Generated / edited images:** 30 days local retention with ref-counted file cleanup.
- **Sensitive OCR / receipts:** 7 days max, `persistByDefault: false`.
- **Original uploaded images:** Never retained in history by default (`Duration.zero`).
- **Favorites:** Kept until explicitly removed by the user.

## 7. Complete 20-Tool Implementation Audit Matrix

| # | Tool ID | Category | Flutter | Backend | Local | Cloud | Provider Dep. | Credits | L10n (`en/bn/hi`) | History | Export | Security | Testing Status |
|---:|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `scene_explainer` | Intelligence | Catalog + shared UI | `POST /analyze` | No | Yes | Gemini multimodal | 2 | Yes | Yes | TXT/DOCX/JSON | Auth + bounded upload + WebP/PNG/JPG check | Static only |
| 2 | `object_detector` | Intelligence | Catalog + shared UI | `POST /scene` | No | Yes | Gemini multimodal | 2 | Yes | Yes | TXT/DOCX/JSON | Auth + bounded upload | Static only |
| 3 | `color_palette_extractor` | Intelligence | Catalog | Local spec | Yes | No | None | 0 | Yes | Yes | JSON | Local-only | Static only |
| 4 | `quality_inspector` | Intelligence | Catalog + shared UI | `POST /analyze` | No | Yes | Gemini multimodal | 1 | Yes | Yes | TXT/DOCX/JSON | Auth + bounded upload | Static only |
| 5 | `smart_ocr` | OCR & Text | Catalog + shared UI | `POST /ocr` | No | Yes | Gemini multimodal | 2 | Yes | Opt-in (7d) | TXT/DOCX/JSON | Auth + untrusted-text prompt | Static only |
| 6 | `handwriting_reader` | OCR & Text | Catalog + shared UI | `POST /handwriting` | No | Yes | Gemini multimodal | 2 | Yes | Opt-in (7d) | TXT/DOCX/JSON | Auth + untrusted-text prompt | Static only |
| 7 | `receipt_scanner` | OCR & Text | Catalog + `VisionReceiptCard` | `POST /receipt` | No | Yes | Gemini multimodal | 2 | Yes | Opt-in (7d) | TXT/DOCX/JSON | Auth + Decimal validation | Static only |
| 8 | `table_extractor` | OCR & Text | Catalog | Pricing/spec only | No | Planned | Gemini multimodal | 3 (Premium) | Yes | Supported | TXT/DOCX/JSON | Planned | Static only |
| 9 | `product_photo_enhancer` | Business | Local bridge | Local spec | Yes | No | None | 0 | Yes | Yes | PNG/JPEG | Local-only | Static only |
| 10 | `product_listing_vision` | Business | Catalog + shared UI | `POST /product-listing` | No | Yes | Gemini multimodal | 2 | Yes | Yes | TXT/DOCX/JSON | Auth + bounded upload | Static only |
| 11 | `background_remover` | Business | Local bridge | Local spec | Yes | No | None | 0 | Yes | Yes | PNG | Local-only | Static only |
| 12 | `brand_asset_checker` | Business | Catalog + shared UI | `POST /product-photo` | No | Yes | Gemini multimodal | 2 | Yes | Yes | TXT/DOCX/JSON | Auth + bounded upload | Static only |
| 13 | `portrait_retoucher` | Photo Studio | Disabled placeholder | `HTTP 501` | No | No | Image editor (unset) | 3 (0 charged) | Yes | Ready | PNG/JPEG | No silent fallback | Static only |
| 14 | `lighting_fixer` | Photo Studio | Local bridge | Local spec | Yes | No | None | 0 | Yes | Yes | PNG/JPEG | Local-only | Static only |
| 15 | `style_transfer` | Photo Studio | Disabled placeholder | `HTTP 501` | No | No | Image gen (unset) | 4 (0 charged) | Yes | Ready | PNG/JPEG | No silent fallback | Static only |
| 16 | `image_upscaler` | Photo Studio | Disabled placeholder | `HTTP 501` | No | No | Image editor (unset) | 3 (0 charged) | Yes | Ready | PNG/JPEG | No silent fallback | Static only |
| 17 | `alt_text_generator` | Creative | Catalog + shared UI | `POST /alt-text` | No | Yes | Gemini multimodal | 1 | Yes | Yes | TXT/DOCX/JSON | Auth + bounded upload | Static only |
| 18 | `image_caption_studio` | Creative | Catalog + shared UI | `POST /caption` | No | Yes | Gemini multimodal | 1 | Yes | Yes | TXT/DOCX/JSON | Auth + bounded upload | Static only |
| 19 | `social_crop_advisor` | Creative | Catalog | Local spec | Yes | No | None | 0 | Yes | Yes | JSON | Local-only | Static only |
| 20 | `visual_translator` | Creative | Catalog + shared UI | `POST /translate-image` | No | Yes | Gemini multimodal | 2 | Yes | Yes | TXT/DOCX/JSON | Auth + untrusted-text prompt | Static only |

## 8. Known Limitations
- **Multilingual PDF export** is intentionally disabled in Vision Studio because the built-in PDF font cannot shape Bengali or Devanagari scripts.
- **No bundled Noto Bengali/Devanagari fonts** in `flutter_app/assets/`.
- **Single-worker guards:** `InMemorySlidingWindowLimiter`, `VisionCircuitBreaker`, and `VisionIdempotencyGuard` require Redis before scaling to multiple Render instances.
- **Dedicated image generation/editing provider** is not configured (`HTTP 501`, 0 credits charged).
- **Local history encryption:** Stored in `SharedPreferences` (owner-scoped, unencrypted at rest).
- **Dedicated tool detail screens:** Shared `VisionToolWorkspace` and `VisionImageComparison` widgets are ready; individual screen wiring per tool and Explore/global search deep indexing can be expanded in a subsequent phase.
