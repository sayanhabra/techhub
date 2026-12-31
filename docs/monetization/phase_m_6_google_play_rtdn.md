# Phase M.6 — Google Play RTDN & Monetization Lifecycle Synchronization

## 1. Architecture
- **Webhook endpoint:** `POST /api/v1/monetization/google-play/rtdn`
- **Authentication:** Google Cloud Pub/Sub OIDC bearer JWT verified via `google.oauth2.id_token.verify_oauth2_token()` (signature, issuer, audience, expiry, `email_verified`, and service-account email). End-user JWTs are **not** used.
- **Core rule:** RTDN is a **state-change signal**, never a replacement for authoritative Google Play purchase verification.

## 2. Database Migration (`0015_google_play_rtdn_events`)
- Table `google_play_rtdn_events`: unique `pubsub_message_id`, `package_name`, `event_category`, `notification_type`, `event_time_ms`, indexed `purchase_token_hash` (**never** stores raw purchase tokens), `external_order_id`, indexed `processing_status`, `attempt_count`, `last_error_code`, `processed_at`.

## 3. Notification Handling
| Category | Behavior |
| --- | --- |
| `testNotification` | Recorded as `ignored_test` — never alters entitlements or wallet |
| `subscriptionNotification` | Re-fetches authoritative state via Google Play provider outside DB locks; respects out-of-order `event_time_ms` guard; grants due monthly credits idempotently when `active`/`grace_period` |
| `oneTimeProductNotification` | Matches `CreditPurchase` by `purchase_token_hash`; retries pending consumption without double-granting; unknown tokens marked `unmatched` |
| `voidedPurchaseNotification` | Subscriptions marked `revoked` (unrelated purchased credits preserved). Credit purchases marked `revoked` + `reconciliation_required` when credits were already granted (**never** creates negative balances or touches free/sub/tester/bonus credits) |
| Unsupported | Persisted safely as `unsupported` |

## 4. Idempotency & Retry
- Unique `pubsub_message_id` prevents duplicate processing.
- `failed_retryable` events are retried on redelivery with incremented `attempt_count`.
- `get_reconciliation_summary(db)` provides a strictly read-only summary of `failed_retryable`, `unmatched`, `reconciliation_required`, and `consume_pending_retry` rows.

## 5. Required Google Cloud / Play Console Setup
1. Create a Cloud Pub/Sub topic (e.g. `techhub-play-rtdn`) and grant Play Console publisher role.
2. Create a Pub/Sub **push** subscription targeting `https://<api-host>/api/v1/monetization/google-play/rtdn` with OIDC authentication enabled.
3. Configure backend environment variables (never commit):
   - `GOOGLE_PLAY_RTDN_ENABLED=true`
   - `GOOGLE_PLAY_RTDN_PACKAGE_NAME=com.techhub.techhub_app`
   - `GOOGLE_PLAY_PUBSUB_AUDIENCE=https://<api-host>/api/v1/monetization/google-play/rtdn`
   - `GOOGLE_PLAY_PUBSUB_SERVICE_ACCOUNT_EMAIL=<push-sa>@<project>.iam.gserviceaccount.com`
4. Run `.\scripts\setup_and_verify_postgres.ps1` locally to verify migration `0015` on `techhub_m34_test`.
