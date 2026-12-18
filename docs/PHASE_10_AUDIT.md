# Phase 10 — Guides & Recovery Content Audit (`d:\TechHub`)

**Audit Date:** 2026-12-19  
**Scope:** FastAPI Backend (`d:\TechHub\backend`) + Flutter App (`d:\TechHub\flutter_app`)  
**Baseline Automated Checks:** Backend `pytest -q`: `23 passed`; Flutter `guides_*` tests: `14/14 passed` (mocked HTTP only); no dedicated `backend/tests/test_guides.py`.

---

## 1. Executive Audit Summary

Phase 10 currently provides a clean skeleton (`GET /api/v1/guides`, `GET /api/v1/guides/{slug}`, Drift `schemaVersion = 3` cache/bookmarks/step-progress, and `GuidesScreen` / `GuideDetailScreen`), **but fails major functional and content requirements** of the Phase 10 specification:

| Area | Status | Evidence & Findings |
|---|---|---|
| Backend guide data model (`RecoveryGuide`) | **PARTIALLY COMPLETE** | Only has `slug`, `platform` (`whatsapp\|instagram\|snapchat\|android`), `title`, `summary`, `disclaimer`, `steps_json`, `android_min_sdk`, `is_published`, `sort_order`. Missing: `category_slug`, `category_name`, `difficulty`, `estimated_read_minutes`, `is_featured`, `cover_image_url`, `default_language`, `translations_json` (for `en`/`bn`/`hi`), `warnings_json`, `prerequisites_json`, `related_slugs_json`. |
| Backend guide endpoints & filtering | **PARTIALLY COMPLETE** | Only `GET /api/v1/guides?platform=...` and `GET /api/v1/guides/{slug}` exist. Missing: categories endpoint, search (`?q=`), category filter (`?category=`), featured filter (`?featured=`), difficulty filter, sort ordering, language selection (`?lang=en\|bn\|hi` with fallback indicator), paginated listing endpoint (preserving backwards-compatible `list[RecoveryGuideOut]` on `GET /api/v1/guides`), and authenticated guide bookmark & reading-progress sync endpoints. |
| Seeded guide catalog & multilingual content (`en`/`bn`/`hi`) | **PARTIALLY COMPLETE** | `scripts/seed.py` seeds **only 1 guide** (`whatsapp-google-drive-restore`) in English only. None of the 8 recovery/safety categories (`whatsapp-recovery`, `google-drive-recovery`, `photos-gallery-recovery`, `android-data-recovery`, `account-recovery`, `file-management`, `device-backup`, `privacy-security`) or Bengali/Hindi guide translations exist. |
| Backend guide unit/API tests | **NOT IMPLEMENTED** | Zero `test_guides.py` tests in `backend/tests/`. Only minimal catalog/differentiation smoke checks touch guides. |
| Flutter Guides UI & navigation | **PARTIALLY COMPLETE** | `GuidesScreen` and `GuideDetailScreen` exist with GoRouter routes (`/guides`, `/guides/category/:platform`, `/guides/:slug`), offline banner, search bar, bookmark chip, plain-text step reader, `share_plus`, copyable settings intent chip, and step checklist. Missing: category discovery section, featured guides section, difficulty + estimated reading time badges, warnings & prerequisites sections, related guides navigation, language fallback badge (`actualLanguage` vs requested locale), pagination/load-more, and cloud sync for bookmarks/progress. |
| Drift offline cache (`schemaVersion = 3`) | **PARTIALLY COMPLETE** | `CachedGuides` uses `{slug}` as single PK without `language` — switching between English, Bengali, and Hindi cannot safely cache per-language payloads or track missing-translation fallback metadata, categories, difficulty, warnings, prerequisites, or related slugs. |
| Guide safety & accuracy rules | **COMPLETE** (for the 1 existing guide) | Uses plain-text `steps_json` (zero HTML/JS injection risk), includes honest disclaimer, and avoids guaranteeing deleted-data recovery. Needs to be applied consistently across all new seeded multilingual guides. |

---

## 2. Detailed Backend Findings (`app/modules/guides/*`, `scripts/seed.py`)

1. **Backwards Compatibility Constraint:** Existing Flutter clients (and `API_CONTRACT.md`) expect `GET /api/v1/guides` to return `list[RecoveryGuideOut]` and `GET /api/v1/guides/{slug}` to return `RecoveryGuideOut`.
   - Extending `RecoveryGuideOut` with additive fields (having sensible defaults in schema and migration) + optional query filters (`?platform=`, `?category=`, `?q=`, `?featured=`, `?difficulty=`, `?lang=`, `?sort=`, `?limit=`, `?offset=`) preserves backwards compatibility while enabling full Phase 10 capabilities.
   - Adding `GET /api/v1/guides/catalog` (or `/api/v1/guides/paginated`) returns `PaginatedResponse[RecoveryGuideOut]` + categories metadata cleanly without breaking callers expecting `list[RecoveryGuideOut]` on `/guides`.
2. **Per-User Bookmarks & Progress:**
   - Currently `GuideBookmarks` and `GuideReadingStates` exist ONLY in Flutter Drift (`schemaVersion = 3`), with no PostgreSQL tables or authenticated `/api/v1/guides/bookmarks` and `/api/v1/guides/{slug}/progress` endpoints.

---

## 3. Detailed Flutter Findings (`lib/features/guides/*`)

1. **Category & Featured Discovery:** `GuidesScreen` currently filters only by 4 hardcoded enum values (`whatsapp`, `instagram`, `snapchat`, `android`), ignoring `Google Drive`, `Photos & Gallery`, `Account Recovery`, `File Management`, `Device Backup`, and `Privacy & Security`.
2. **Rich Guide Detail Sections:** `GuideDetailScreen` renders title, summary, disclaimer, step progress, and steps — missing estimated reading time, difficulty chip, prerequisites list, safety warnings card, and tappable related guides list.
3. **Multilingual Fallback Clarity:** Currently `GuideDetailScreen` hardcodes showing `guideServerContentNote` whenever `locale != 'en'`. Once backend returns `requested_language`, `actual_language`, and `is_fallback_language`, Flutter can pass the user's locale (`en`/`bn`/`hi`), cache per `(slug, actual_language)`, show translated content directly when available, and show the fallback badge *only* when a translation is missing!
4. **Pagination / Load More:** `GuidesController` loads all guides in one call with no incremental pagination support.

---

## 4. Audit Checklist Classification

| Requirement | Status |
|---|---|
| List & detail API endpoints (`/guides`, `/guides/{slug}`) | PARTIALLY COMPLETE (missing search, category, featured, lang, sort, difficulty, pagination) |
| Category list & filtering (8 core categories) | NOT IMPLEMENTED |
| Multilingual content (`en`, `bn`, `hi`) & fallback indicator | NOT IMPLEMENTED |
| Guide warnings, prerequisites, difficulty, read time, related slugs | NOT IMPLEMENTED |
| Bookmark & reading progress backend sync | NOT IMPLEMENTED (local Drift only) |
| Flutter Guides home, featured, categories, filter, pagination | PARTIALLY COMPLETE |
| Flutter safe plain-text step reader + share + copy settings action | COMPLETE |
| Offline Drift cache (language-aware + stale eviction) | PARTIALLY COMPLETE (`schemaVersion = 3` single-language PK `{slug}`) |
| Guide content accuracy & anti-scam disclaimers | PARTIALLY COMPLETE (1 seeded guide only; 8-category catalog missing) |
| Backend Phase 10 API/seed/auth tests | NOT IMPLEMENTED |
| Live backend + Android device testing | NOT TESTED |
