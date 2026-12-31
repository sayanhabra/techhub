# Phase M.4 — Google Play Premium Subscription Implementation

## 1. Architecture Summary
Extends the existing TechHub+ subscription foundation (`0011_subscription_foundation`) and unified AI credit wallet (`0010_unified_credit_wallet`) without creating a parallel wallet or entitlement system.

- **Android package name:** `com.techhub.techhub_app` (`internal` flavor adds `.internal`).
- **Configured product identifiers (env-overridable):**
  - `TECHHUB_PREMIUM_PRODUCT_ID=techhub_premium`
  - `TECHHUB_PREMIUM_MONTHLY_BASE_PLAN_ID=monthly`
  - `TECHHUB_PREMIUM_YEARLY_BASE_PLAN_ID=yearly`
- **Placeholder monthly credit allowances (dev/test only):**
  - `PREMIUM_MONTHLY_AI_CREDITS=100`
  - `PREMIUM_YEARLY_MONTHLY_AI_CREDITS=100` (yearly does **not** grant 1,200 upfront)

## 2. Database Migration (`0012_google_play_sub_fields`)
- `subscription_plans`: added `base_plan_id`.
- `user_subscriptions`: added `google_play_product_id`, `base_plan_id`, `purchase_token_hash` (unique + indexed SHA-256 hex digest), `external_order_id`, `acknowledgement_state`, `last_verified_at`.
- Raw purchase tokens are **never** stored in plaintext logs or returned by API responses.

## 3. Backend Provider Abstraction & API Routes
- `backend/app/modules/subscriptions/providers.py`:
  - `SubscriptionVerificationProvider` (ABC)
  - `GooglePlaySubscriptionProvider` (fail-closed adapter for `purchases.subscriptionsv2.get`, requires service-account credentials)
  - `MockSubscriptionProvider` (deterministic offline testing; **forbidden in production** via `validate_production_secrets()` and runtime guard)
  - `parse_google_play_subscription_v2()` (official Google Play v2 state mapping)
- `backend/app/modules/subscriptions/router.py` (mounted under `/api/v1`):
  - `GET /api/v1/subscriptions/plans`
  - `GET /api/v1/subscriptions/current` (authenticated)
  - `POST /api/v1/subscriptions/google-play/verify` (authenticated, rate-limited)
  - `POST /api/v1/subscriptions/google-play/restore` (authenticated, rate-limited; never transfers ownership)

## 4. Flutter Billing Layer & Premium UI
- `lib/features/subscriptions/`:
  - `domain/subscription_models.dart`
  - `data/subscription_repository.dart`
  - `data/billing_store_client.dart` (abstract `BillingStoreClient` + safe `UnavailableBillingStoreClient` default ready for `in_app_purchase`)
  - `presentation/controllers/subscription_controller.dart` (Riverpod 3 `Notifier`: verify-before-complete, duplicate callback guard, entitlement refresh, listener cleanup)
  - `presentation/screens/premium_subscription_screen.dart` (light/dark themes, store-provided prices only, hero card, monthly/yearly cards, restore button, current status, internal tester notice, recurring billing disclosure)

## 5. Entitlement Priority & Credit Rules
1. Active Internal Tester
2. Active verified `UserSubscription` (`active`, `grace_period`, unexpired `cancelled`)
3. Legacy `User.is_premium` fallback (never grants subscription credits)
4. Free user

- Credits are granted **once per monthly period** (`period_key = YYYY-MM`) into `subscription_credits` via existing `grant_subscription_period_credits()`.
- `purchased_credits`, `free_daily_remaining`, `tester_credits`, and legacy `paid_credits` survive expiry/revocation untouched.

## 6. Google Play Console Setup Still Required (Out of Scope / Later)
1. Create subscription product `techhub_premium` with base plans `monthly` and `yearly` in Google Play Console.
2. Configure service account with Android Publisher API permissions (`GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` secret in backend env).
3. Add `in_app_purchase` implementation of `BillingStoreClient` once Play Console products and sandbox testers are ready.
4. Implement RTDN Pub/Sub webhook handler and Phase M.5 consumable AI credit recharge.

## 7. Security Decisions
- User identity strictly from JWT (no client `user_id`, `status`, `price`, or `expiry`).
- Cross-user purchase token replay/restore (and `linkedPurchaseToken` replay) rejected with HTTP `409`.
- `purchase_token_hash` enforces DB-level uniqueness.
- Optional at-rest Fernet encryption (`purchase_token_encrypted` + `purchase_token_key_id`, migration `0013_sub_token_encryption`) implemented in `token_crypto.py` (uses `cryptography` when installed and `SUBSCRIPTION_TOKEN_ENCRYPTION_KEY` is configured; zero custom crypto; never exposed in API schemas).
- Mock provider rejected in production both at `Settings` validation and runtime.

## 8. Phase M.4.1 Real Google Play Billing Adapter
- **Backend (`providers.py`):**
  - Calls official `GET .../applications/{pkg}/purchases/subscriptionsv2/tokens/{tok}` via `httpx.AsyncClient`.
  - Calls official `POST .../applications/{pkg}/purchases/subscriptions/{prod}/tokens/{tok}:acknowledge` after verified `active`/`grace_period` purchase (retryable on failure: keeps `needs_acknowledgement=True` and `acknowledgement_state="ACKNOWLEDGEMENT_STATE_PENDING"`).
  - Selects the matching `lineItems` entry when multiple line items exist and validates `linkedPurchaseToken` ownership.
  - Fails closed when `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` or `google-auth` is missing.
- **Flutter (`google_play_billing_store_client.dart`):**
  - Added `in_app_purchase: ^3.3.2` (`in_app_purchase_android: 0.5.5`).
  - Queries `techhub_premium`, extracts exact Android `subscriptionOfferDetails` per `basePlanId` (`monthly` / `yearly`) with localized store pricing and `offerToken`.
  - Launches `GooglePlayPurchaseParam` with the selected `offerToken`.
  - Calls `completePurchase()` **only** after FastAPI verifies the purchase token.
  - Automatically falls back to `UnavailableBillingStoreClient` on non-Android platforms.
