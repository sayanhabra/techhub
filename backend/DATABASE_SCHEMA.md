# TechHub+ Backend – Database Schema

**DBMS:** PostgreSQL 17.6 (`postgresql+asyncpg`) in development/production; SQLite (`sqlite+aiosqlite`) supported for isolated tests.  
**ORM:** SQLAlchemy 2.0 (`Base` in [app/shared/models.py](file:///d:/TechHub/backend/app/shared/models.py))  
**Total ORM Tables:** `18` application tables + `alembic_version`

---

## Shared Mixins & PostgreSQL-Specific Types

- **`UUIDPrimaryKeyMixin`:** `id` (`Uuid(as_uuid=True)`, primary key, `default=uuid.uuid4`).
- **`TimestampMixin`:** `created_at` & `updated_at` (`DateTime(timezone=True)`, UTC).
- **`JSONBType`:** `postgresql.JSONB().with_variant(sa.JSON(), "sqlite")` — maps to native `JSONB` in PostgreSQL (`categories`/`tools.config_json`, `feature_flags.payload_json`, `tool_history.metadata_json`, `recovery_guides.steps_json`) and `JSON` in SQLite.

---

## Tables, Foreign Keys, Constraints & Indexes

| Table | Model (`module`) | Key Columns | Foreign Keys (`ondelete`) | Unique Constraints / Indexes |
|---|---|---|---|---|
| `users` | `User` (`auth`) | `email`, `password_hash`, `full_name`, `role`, `is_active`, `is_premium`, `last_login_at` | — | Unique index `ix_users_email` (`email`) |
| `refresh_tokens` | `RefreshToken` (`auth`) | `user_id`, `token_hash`, `device_name`, `expires_at`, `revoked_at` | `user_id -> users.id` (`CASCADE`) | Unique index `ix_refresh_tokens_token_hash`; `ix_refresh_tokens_user_id`; `ix_refresh_tokens_user_active` (`user_id`, `revoked_at`) |
| `user_preferences` | `UserPreference` (`users`) | `user_id`, `theme_mode`, `language_code`, `default_pdf_quality`, `default_image_quality`, `notifications_enabled`, `analytics_opt_in` | `user_id -> users.id` (`CASCADE`) | Unique index `ix_user_preferences_user_id` (`user_id`) |
| `categories` | `Category` (`catalog`) | `slug`, `name`, `description`, `icon_name`, `accent_hex`, `sort_order`, `is_active` | — | Unique index `ix_categories_slug` (`slug`) |
| `tools` | `Tool` (`catalog`) | `category_id`, `slug`, `name`, `short_description`, `icon_name`, `execution_mode`, `is_premium`, `is_featured`, `is_active`, `min_app_version`, `sort_order`, `config_json` (`JSONB`) | `category_id -> categories.id` (`CASCADE`) | Unique index `ix_tools_slug`; `ix_tools_category_id`; `ix_tools_category_active` (`category_id`, `is_active`) |
| `feature_flags` | `FeatureFlag` (`catalog`) | `key`, `is_enabled`, `description`, `payload_json` (`JSONB`) | — | Unique index `ix_feature_flags_key` (`key`) |
| `user_favorites` | `UserFavorite` (`sync`) | `user_id`, `target_type`, `target_id`, `label` | `user_id -> users.id` (`CASCADE`) | `uq_user_favorite_target` (`user_id`, `target_type`, `target_id`); `ix_user_favorites_user_id`; `ix_user_favorites_user_type` |
| `tool_history` | `ToolHistory` (`sync`) | `user_id`, `tool_slug`, `action_label`, `file_count`, `bytes_processed` (`BIGINT`), `bytes_saved` (`BIGINT`), `duration_ms`, `metadata_json` (`JSONB`) | `user_id -> users.id` (`CASCADE`) | `ix_tool_history_user_id`; `ix_tool_history_tool_slug`; `ix_tool_history_user_created` (`user_id`, `created_at`) |
| `notes` | `Note` (`sync`) | `user_id`, `client_id`, `title`, `content`, `color_hex`, `is_pinned`, `is_archived`, `is_deleted` | `user_id -> users.id` (`CASCADE`) | `uq_notes_user_client_id` (`user_id`, `client_id`); `ix_notes_user_id`; `ix_notes_user_pinned` (`user_id`, `is_pinned`, `updated_at`) |
| `recovery_guides` | `RecoveryGuide` (`guides`) | `slug`, `platform`, `title`, `summary`, `disclaimer`, `steps_json` (`JSONB`), `android_min_sdk`, `is_published`, `sort_order` | — | Unique index `ix_recovery_guides_slug`; `ix_recovery_guides_platform` |
| `media_categories` | `MediaCategory` (`media`) | `slug`, `name`, `media_type`, `sort_order`, `is_active` | — | Unique index `ix_media_categories_slug`; `ix_media_categories_media_type` |
| `media_items` | `MediaItem` (`media`) | `category_id`, `title`, `media_type`, `s3_object_key`, `thumbnail_object_key`, `mime_type`, `file_size_bytes`, `duration_seconds`, `resolution`, `license_type`, `attribution`, `download_count`, `is_premium`, `is_active` | `category_id -> media_categories.id` (`CASCADE`) | `ix_media_items_category_id`; `ix_media_items_media_type`; `ix_media_items_type_active` (`media_type`, `is_active`) |
| `offers` | `Offer` (`offers`) | `title`, `description`, `offer_type`, `operator`, `coupon_code`, `affiliate_url`, `source_name`, `badge_text`, `is_verified`, `is_trending`, `is_active`, `expires_at`, `click_count` | — | `ix_offers_offer_type`; `ix_offers_operator`; `ix_offers_active_expiry` (`is_active`, `expires_at`) |
| `device_tokens` | `DeviceToken` (`notifications`) | `user_id` (nullable), `fcm_token`, `platform`, `app_version`, `is_active` | `user_id -> users.id` (`CASCADE`) | Unique constraint/index on `fcm_token` *(see discrepancy note below)*; `ix_device_tokens_user_id`; `ix_device_tokens_user_active` |
| `notification_logs` | `NotificationLog` (`notifications`) | `user_id` (nullable; `NULL` = broadcast), `title`, `body`, `deep_link`, `is_read` | `user_id -> users.id` (`CASCADE`) | `ix_notification_logs_user_id` |
| `notification_reads` | `NotificationRead` (`notifications`) | `notification_id`, `user_id` | `notification_id -> notification_logs.id` (`CASCADE`), `user_id -> users.id` (`CASCADE`) | `uq_notification_read_user` (`notification_id`, `user_id`); `ix_notification_reads_notification_id`; `ix_notification_reads_user_id`; `ix_notification_reads_user_notif` |
| `ai_credit_balances` | `AICreditBalance` (`ai`) | `user_id`, `free_daily_remaining`, `last_free_reset_date` (`DATE`), `paid_credits` | `user_id -> users.id` (`CASCADE`) | Unique index `ix_ai_credit_balances_user_id` |
| `ai_usage_logs` | `AIUsageLog` (`ai`) | `user_id`, `task_type`, `provider`, `model_name`, `input_chars`, `output_chars`, `credits_charged`, `estimated_cost_usd` (`NUMERIC(10,6)`) | `user_id -> users.id` (`CASCADE`) | `ix_ai_usage_logs_user_id`; `ix_ai_usage_user_created` (`user_id`, `created_at`) |

---

## `NotificationRead` Purpose

`notification_logs` stores both personal notifications (`user_id = <uuid>`) and broadcast notifications (`user_id IS NULL`). Storing `is_read` only on `notification_logs` would cause one user marking a broadcast read to mark it read for **all** users. `NotificationRead` (`notification_reads`) records `(notification_id, user_id)` read receipts with a unique constraint `uq_notification_read_user` so broadcast read state is isolated per user.

---

## Migration History (Alembic)

1. **`0001_initial_schema`** ([0001_initial_schema.py](file:///d:/TechHub/backend/alembic/versions/0001_initial_schema.py)): Creates the initial 17 tables (`users` through `ai_usage_logs`).
2. **`0002_notification_reads`** ([0002_notification_reads.py](file:///d:/TechHub/backend/alembic/versions/0002_notification_reads.py)): Adds `notification_reads` table and its indexes (current `head`, bringing total ORM tables to `18`).

---

## Known ORM vs Migration Discrepancies

1. **`device_tokens.fcm_token` Index vs Unique Constraint:** [0001_initial_schema.py](file:///d:/TechHub/backend/alembic/versions/0001_initial_schema.py#L298) creates a unique index `ix_device_tokens_fcm_token`, whereas [DeviceToken.fcm_token](file:///d:/TechHub/backend/app/modules/notifications/models.py#L22) declares `unique=True` without `index=True`. `alembic.autogenerate.compare_metadata` reports this as `remove_index(ix_device_tokens_fcm_token)` / `add_constraint(UniqueConstraint('fcm_token'))`.
2. **`server_default` vs Python `default=` (62 columns):** [0001_initial_schema.py](file:///d:/TechHub/backend/alembic/versions/0001_initial_schema.py) defines database-level `server_default` values on 62 columns, while the SQLAlchemy ORM models define Python-side `default=` only (note `alembic/env.py` uses `compare_server_default=False` by default, so standard autogenerate ignores this unless `compare_server_default=True` is turned on).
3. **`UserPreference.default_image_quality`:** Uses `mapped_column(default=85, nullable=False)` without explicit `Integer` column type (relies on `Mapped[int]` type mapping).
