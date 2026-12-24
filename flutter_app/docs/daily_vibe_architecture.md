# TechHub+ DailyVibe — Architecture & Foundation (Phase 13.1)

DailyVibe is a standalone engagement section inside TechHub+ for daily quotes, status images, and social sharing across **English (`en`)**, **Bengali (`bn`)**, and **Hindi (`hi`)**.

> **Seed Content Disclaimer:** All 30 quotes in `backend/app/modules/daily_vibe/seed_data.py` (10 categories × 3 languages) are original, unattributed samples created solely for **initial development**. No famous quotes are copied and no author names are fabricated (`author_name = NULL`, `source_type = 'seed'`).

---

## 1. Backend Architecture (`backend/app/modules/daily_vibe/`)

| File | Responsibility |
|---|---|
| `models.py` | SQLAlchemy 2.0 models: `QuoteCategory`, `Quote`, `QuotePreference`, `QuoteReport`, `QuoteGenerationJob` |
| `schemas.py` | Pydantic v2 request/response schemas (`APIModel`) |
| `cache.py` | Redis-ready TTL cache protocol + `build_feed_cache_key(lang, category, tone, date_key, limit, offset)` + `InMemoryDailyVibeCache` default |
| `seed_data.py` | 10 categories (en/bn/hi), 30 original seed quotes, NFKC SHA-256 `compute_content_hash`, idempotent `seed_daily_vibe()` |
| `service.py` | Feed listing with deterministic daily highlight, categories with published counts, quote detail, report submission, honest HTTP 501 AI generation stub |
| `router.py` | Mounted at `/api/v1/daily-vibe` |

### Alembic Migration
- `backend/alembic/versions/0005_daily_vibe_foundation.py` (revises `0004_guides_multilingual_and_progress`)
- Tables: `quote_categories`, `quotes`, `quote_preferences`, `quote_reports`, `quote_generation_jobs`
- Key constraints: `UNIQUE(language, content_hash)` on `quotes`, `CHECK` constraints for languages (`en`, `bn`, `hi`), statuses, reasons, and notification hour/minute bounds, foreign keys to `quote_categories.id`, `users.id`, and `quotes.id`.

### API Endpoints (`/api/v1/daily-vibe`)
| Method | Path | Auth | Behavior |
|---|---|---|---|
| `GET` | `/daily-vibe/feed` | Public | Paginated feed + deterministic `daily_quote` cached by `(lang, category, tone, date)` |
| `GET` | `/daily-vibe/categories` | Public | Active localized categories with published quote counts |
| `GET` | `/daily-vibe/quotes/{id}` | Public | Single published quote by UUID |
| `POST` | `/daily-vibe/generate` | Required (JWT) | Rate-limited; initializes existing `AICreditBalance`, records non-prompt audit job (`prompt_chars` only, 0 credits charged), returns HTTP 501 honestly |
| `POST` | `/daily-vibe/quotes/{id}/report` | Optional JWT | Rate-limited content report submission |

### Redis Readiness
- `redis` Python package is not currently listed in `requirements.txt`. `cache.py` defines the `DailyVibeCache` protocol and canonical key pattern `daily_vibe:feed:{lang}:{category}:{tone}:{YYYY-MM-DD}:{limit}:{offset}` backed by `InMemoryDailyVibeCache`. Adding `redis>=5.0` and a Redis adapter swaps in transparently when `REDIS_URL` is configured.

---

## 2. Flutter Architecture (`flutter_app/lib/features/daily_vibe/`)

```text
lib/features/daily_vibe/
├── data/
│   ├── datasources/
│   │   ├── daily_vibe_drift_tables.dart
│   │   ├── daily_vibe_local_datasource.dart
│   │   └── daily_vibe_remote_datasource.dart
│   └── repositories/
│       └── daily_vibe_repository_impl.dart
├── domain/
│   ├── entities/
│   │   ├── quote_design_entity.dart
│   │   ├── quote_entity.dart
│   │   └── quote_interaction_entity.dart
│   ├── enums/
│   │   └── daily_vibe_enums.dart
│   └── repositories/
│       └── daily_vibe_repository.dart
└── presentation/
    └── providers/
        └── daily_vibe_providers.dart
```

### Categories (10 Core MVP)
`love`, `life`, `motivation`, `friendship`, `sad-emotional`, `success`, `self-love`, `attitude`, `family`, `happiness`.

### Offline Storage Strategy
- **Prepared Drift v6 tables** (`daily_vibe_drift_tables.dart`): `DailyVibeCachedQuotes`, `DailyVibeFavorites`, `DailyVibeRecentQuotes`, `DailyVibeDesignDrafts`, `DailyVibePreferencesTable`.
- Not yet attached to `AppDatabase` (`schemaVersion => 5`) because `build_runner` is skipped during Phase 13.1.
- Active `SharedPrefsDailyVibeLocalDatasource` implements the full `DailyVibeLocalDatasource` contract today without touching `app_database.g.dart`.

### Riverpod Providers
`dailyVibeLocalDatasourceProvider`, `dailyVibeRemoteDatasourceProvider`, `dailyVibeRepositoryProvider`, `dailyVibePreferencesProvider`, `dailyVibeSelectedLanguageProvider`, `dailyVibeSelectedCategoriesProvider`, `dailyVibeNotificationPreferencesProvider`, `dailyVibeCategoriesProvider`, `dailyVibeFeedProvider`, `dailyVibeDailyQuoteProvider`, `dailyVibeFavoritesProvider`, `dailyVibeHistoryProvider`, `dailyVibeDesignerProvider`, `dailyVibeGenerationProvider`.

---

## 3. Privacy & MVP Boundaries
- Gallery photos selected in future designer phases (`localBackgroundImagePath`) remain strictly on-device and are never uploaded.
- Private AI prompt text is **never stored** in `quote_generation_jobs` (only `prompt_chars`).
- Favorites, recently viewed history, design drafts, and preferences stay strictly local during MVP (no cloud sync).

---

## 4. Phase 13.2 — Quote Feed, Categories, Preferences & Favorites
- **Backend upgrades:**
  - Added optional `q` substring filter on `GET /api/v1/daily-vibe/feed` (parameterized, never logged, bypasses feed cache for search queries).
  - Added `GET /api/v1/daily-vibe/random` (public, returns random published quote filtered by language & optional category; zero AI credits).
  - Applied `read_rate_limit` to `/feed` and `/random` using existing `rate_limit` infrastructure.
  - Updated deterministic `daily_quote` seed to include `tone`.
- **Flutter screens & routes (all public, no auth wall for browsing):**
  - `/daily-vibe` → `DailyVibeHomeScreen` (Today's Quote hero card, language switcher, category chips, quick actions, search, pull-to-refresh, incremental `Load More`, offline cache banner, loading/empty/error states).
  - `/daily-vibe/favorites` → `DailyVibeFavoritesScreen` (tabbed offline Favorites + Recently Viewed History, search saved quotes, individual history entry removal, clear history).
  - `/daily-vibe/quotes/:id` → `DailyVibeQuoteDetailScreen` (full text, language/category chips, verified attribution only when non-null, favorite/copy/share/open-in-designer/report quote dialog).
  - `DailyVibeOnboardingSheet` — local-only first-time language & category selector.
- **Localization:** Full English (`en`), Bengali (`bn`), and Hindi (`hi`) via `DailyVibeStrings`.
- **Scope guard:** Tapping Create Quote / Open Designer saves a local draft and shows an honest notice that the full designer lands next. Tapping AI Quote explains that ordinary browsing uses zero AI credits and AI generation is not enabled yet.

---

## 5. Phase 13.3 — Quote Designer & Status Image Maker (`/daily-vibe/designer`)
- **Unified preview & export:** `QuoteCanvasWidget` wrapped in `RepaintBoundary` renders the exact same composition for preview and high-res export (`RenderRepaintBoundary.toImage(pixelRatio: targetWidth / previewWidth)`).
- **Canvas formats:** Story `1080 × 1920` (9:16), Square `1080 × 1080` (1:1), Landscape `1200 × 628` (1.91:1).
- **Backgrounds (zero unlicensed stock photos):** 6 procedural presets (solid, gradient, subtle dot pattern), solid color swatches, and local gallery photo picker (`imageFileServiceProvider`) with pan, zoom (`1.0–3.0×`), and overlay dim slider. Gallery photos remain strictly on-device and are never uploaded or copied permanently.
- **Typography (SIL-OFL via `google_fonts: ^8.2.1`):** English (`Inter`, `Lora`, `Poppins`, `Playfair Display`), Bengali (`Noto Sans Bengali`, `Noto Serif Bengali`), Hindi (`Noto Sans Devanagari`, `Noto Serif Devanagari`), font size, line spacing, alignment, shadow, color swatches, and drag-to-position text.
- **Decor, attribution & watermark:** Borders (`none`, `thin`, `doubleLine`, `rounded`), decorative shapes (`none`, `quotes`, `cornerArcs`, `softOrbs`), optional date, optional verified attribution (shown only when `authorName` is non-empty), and `TechHub+` watermark gated by existing `authControllerProvider.user?.isPremium` entitlement.
- **Editing UX:** Undo/redo stack (up to 30 steps), reset design, local draft save, `PopScope` unsaved-changes confirmation dialog, English/Bengali/Hindi localization via `QuoteDesignerStrings`.
- **Export & sharing:** PNG and JPEG (`Isolate.run` encoding via `package:image`), MediaStore-compatible gallery save (`gal`), Android system share sheet (`share_plus`), copy/share quote text, and unconditional temp file cleanup. Does **not** claim direct WhatsApp Status publishing.

---

## 6. Phase 13.4 — Daily Notifications & Retention (`/daily-vibe/settings`)
- **Plugin availability check:** Neither `flutter_local_notifications`, `timezone`, nor an analytics SDK is installed in `pubspec.yaml` / `pubspec.lock`. Implemented cleanly behind interfaces with honest defaults (`UnavailableDailyVibeNotificationScheduler`, `NoOpDailyVibeAnalyticsService`) — zero fake OS notifications or unresolvable imports.
- **Quiet hours & timezone math (`DailyVibeScheduleCalculator`):** Guarantees max 1 reminder per day, handles overnight quiet windows (e.g., `22:00 → 07:00`), shifts delivery outside quiet hours, uses local timezone offset, and declares no exact-alarm permissions.
- **Approved content only (`DailyVibeNotificationContentBuilder`):** Uses only locally cached `published` quotes matching preferred language/categories, falling back to a calm non-manipulative reflection message. Never invokes AI generation during notification delivery.
- **Deep linking (`DailyVibeNotificationPayload`):** Strict internal-route allowlist (`/daily-vibe/quotes/:id` or `/daily-vibe`) ready for both cold-start and background notification taps.
- **Privacy-safe analytics (`DailyVibeAnalyticsService`):** Tracks `notificationOptIn`, `notificationOptOut`, `notificationOpen`, and `reminderPreferenceChanged` with zero quote text or PII.
- **Permission discipline:** Permission is requested **only** when the user explicitly enables the daily reminder switch (Android 13+ aware). Disabling cancels immediately with zero repeated reminders.
- **Settings UI (`DailyVibeSettingsScreen`):** Reminder toggle, time picker, quiet hours toggle & start/end pickers, language & category preferences, permission status chip, and clear error/plugin-unavailable messages in `en`, `bn`, and `hi`.

---

## 7. Phase 13.5 — AI Quote Generation, Content Pipeline & Moderation
- **Backend migration (`0006_daily_vibe_ai_moderation`):** Extended `quotes` (`moderation_status`, `moderation_flags_json`, `reviewed_by_user_id`, `reviewed_at`, status check allowing `draft`, `pending_review`, `approved`, `rejected`, `published`, `archived`, `flagged`) and `quote_generation_jobs` (`idempotency_key` unique per user, `quote_length`, `provider`, `model_name`, `tokens_used`, `estimated_cost_usd`, `retry_count`).
- **Credit & refund policy (`POST /daily-vibe/generate`):**
  - Requires JWT auth + per-user rate limit (`ai_generate_rate_limit`) + global daily generation cap (`5000` jobs/UTC day).
  - Uses existing `AICreditBalance` (`1` credit per successful generation; no invented currency prices).
  - **Idempotency:** Retries with the same `(user_id, idempotency_key)` return the cached completed result with **`credits_charged: 0`**.
  - **Automatic refund:** Timeouts (25 s), provider errors, or moderation rejections automatically refund the reserved credit.
  - **Privacy:** Only `prompt_chars` is stored; private `topic_hint` text is never persisted or logged. Provider API keys remain strictly server-side.
- **Moderation & deduplication (`moderation.py`):** NFKC normalization, script sanity check (Bengali `U+0980–U+09FF`, Hindi `U+0900–U+097F`), exact SHA-256 deduplication, Jaccard near-duplicate detection (`>= 0.82`), and regex filters for hate/harassment, threats/violence, unsafe instructions, and deceptive attribution to real people.
- **Protected Admin Endpoints (`require_admin`):**
  - `GET /daily-vibe/admin/review-queue`
  - `POST /daily-vibe/admin/quotes/{quote_id}/review` (`approve`, `publish`, `reject`, `flag`)
  - `POST /daily-vibe/admin/batch-generate` (writes candidates to `pending_review`; never auto-publishes)
  - `GET /daily-vibe/admin/reports` & `POST /daily-vibe/admin/reports/{report_id}/review`
- **Public feed guarantee:** Only quotes with `publication_status == 'published'` AND `moderation_status == 'clean'` appear in `/feed`, `/random`, and `/quotes/{id}`.
- **Flutter UI (`/daily-vibe/ai` → `DailyVibeAiGeneratorScreen`):** Language, category, tone, length, optional prompt, credit indicator, generate/regenerate, loading/error states, explicit AI-generated label, Copy/Designer/Share, zero API keys in client.
- **Scheduled personalized AI generation:** Explicitly disabled / deferred beyond MVP.

---

## 8. Phase 13.6 — Monetization & Premium Template Infrastructure (`/daily-vibe/templates`)
- **Zero fake billing:** Reuses existing backend `UserPublicDto.isPremium` (`authControllerProvider`) and remote `FeatureFlag`s (`catalogBootstrapControllerProvider`: `ads_enabled`, `daily_vibe_enabled`, `subscriptions_enabled`). No hardcoded prices, no fake purchases, no unlimited AI promises.
- **Template & asset models (`daily_vibe_template_entity.dart`):** `DailyVibeTemplateCategory`, `TemplateAssetSource`, `BackgroundAsset`, `FontAsset` (all `SIL-OFL-1.1`), `DailyVibePremiumEntitlement`, `TemplateItem`, and `TemplatePack` (original procedural packs: `Essentials` free, `Editorial Studio` premium-labeled; zero arbitrary third-party downloads).
- **Free vs. Premium gates:** Daily feed, basic designer, basic backgrounds, favorites, copy/share, local export, and daily reminders stay free; premium template packs, exclusive typography, advanced decor, watermark removal, and bonus AI allowances are entitlement-gated cleanly via `dailyVibeEntitlementProvider`.
- **Non-intrusive ads (`DailyVibeFeedAdSlot`):** Feed-only (after every 5th card), renders `SizedBox.shrink()` unless `ads_enabled && !isPremiumUser`, never appears inside Designer/Export/Share, contains zero production ad unit IDs.
- **Monetization analytics (`DailyVibeAnalyticsEvent`):** `premiumTemplateViewed`, `premiumFeatureSelected`, `upgradeFlowOpened`, `templateApplied`, `exportCompleted`, `aiGenerationRequested` (privacy-safe attributes only, zero quote text or prompts).

---

## 9. Phase 13.7 — Application Integration, Analytics, Localization & Final Audit
- **App Integration:** Integrated via a single accessible `DailyVibePromoCard` on both `HomeScreen` and `ExploreScreen` (gated by `daily_vibe_enabled` remote feature flag). DailyVibe remains a standalone engagement section rather than duplicating entries inside the utility `ToolRegistry`.
- **Deep links & Routes (zero duplicates):**
  - `/daily-vibe` (`dailyVibe`) — Home & Quote Feed (public)
  - `/daily-vibe/favorites` (`dailyVibeFavorites`) — Offline Favorites & Recently Viewed History (public)
  - `/daily-vibe/quotes/:id` (`dailyVibeQuoteDetail`) — Quote Detail & Reporting (public)
  - `/daily-vibe/designer` (`dailyVibeDesigner`) — Offline Status Image Designer (public)
  - `/daily-vibe/settings` (`dailyVibeSettings`) — Reminders, Quiet Hours & Preferences (public)
  - `/daily-vibe/ai` (`dailyVibeAi`) — Custom AI Quote Generator (JWT auth required)
  - `/daily-vibe/templates` (`dailyVibeTemplates`) — Free & Premium Template Gallery (public preview, entitlement-gated apply)
- **Analytics (`DailyVibeAnalyticsEvent`):** Full privacy-safe event catalog covering `dailyVibeOpened`, `quoteViewed`, `categorySelected`, `quoteFavorited`, `quoteCopied`, `quoteShared`, `designCreated`, `exportCompleted`, `aiGenerationRequested`, `notificationOpen`, `notificationOptIn`, `notificationOptOut`, `reminderPreferenceChanged`, `premiumTemplateViewed`, `premiumFeatureSelected`, `upgradeFlowOpened`, and `templateApplied`. Zero quote text, prompts, gallery images, or PII logged.
- **Audit summary:** All imported Flutter packages (`flutter`, `flutter_riverpod`, `go_router`, `dio`, `drift`, `google_fonts`, `image`, `path_provider`, `share_plus`, `shared_preferences`, `techhub_app`) are declared directly in `pubspec.yaml`; all `TextEditingController`s, `ui.Image`s, and `TextPainter`s are disposed cleanly; hardcoded `'Templates'` labels localized in `en`/`bn`/`hi`; Bengali & Hindi typography uses SIL-OFL `Noto Sans/Serif` with generous line height (`1.45–1.5`).

---

## 10. Pending Work & Post-Implementation Testing Commands
- Install `flutter_local_notifications` + `timezone` (+ Android 13+ `POST_NOTIFICATIONS` permission) to activate live OS notification delivery.
- Attach `daily_vibe_drift_tables.dart` to `AppDatabase` (`schemaVersion => 6`), run `build_runner`, and switch `dailyVibeLocalDatasourceProvider` to Drift.
- Add billing/subscription SDK (when approved) and set `subscriptions_enabled = true`; add ad SDK with test unit IDs if enabling `ads_enabled`.
- Add `redis` adapter in `cache.py` when deploying with Redis.
- Verification commands (deferred until testing phase):
  - Backend: `alembic upgrade head`, `python scripts/seed.py`, `pytest`
  - Flutter: `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build apk --debug`
