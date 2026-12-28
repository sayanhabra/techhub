# Phase M.1 — Complete Premium Subscription, AI Credit Recharge & Monetization Audit

> **Audit Mode:** Strictly read-only inspection of actual source code, Alembic migrations, Android manifests, `pubspec.yaml`, and tests. No code modified, no live payments, no paid AI calls, no secrets printed.

---

## A. Executive Summary

**Can TechHub+ currently earn revenue?**
1. **Premium Subscription:** **NO** — Not implemented (no billing SDK, no subscription plans/tables, no purchase verification APIs, no paywall checkout flow).
2. **Extra AI Credit Purchase (Recharge):** **NO** — Not implemented (no credit-pack registry, no consumable purchase flow, no Google Play Developer API verification).
3. **Advertisements (AdMob):** **NO** — Not implemented (only a development placeholder widget inside DailyVibe feed; no `google_mobile_ads` SDK or ad unit IDs).

TechHub+ **does** have a solid **server-authoritative entitlement foundation** (`internal_testers` + `User.is_premium` boolean), a **shared AI credit wallet** (`ai_credit_balances` with daily free + `paid_credits`), atomic reservation/refund logic across all 4 AI Labs and DailyVibe, and an admin-only manual credit grant endpoint.

---

## B. Complete Feature Status Matrix

| Feature | Flutter | Backend | Database | Tests | Overall Status |
| --- | --- | --- | --- | --- | --- |
| Free daily AI credit allowance | Balance read via `GET /api/v1/ai/credits` | `get_or_refresh_credits()` | `ai_credit_balances.free_daily_remaining` | `test_ai.py` | **IMPLEMENTED** |
| Shared AI credit wallet (read) | Reused across labs & Profile | `GET /api/v1/ai/credits` | `ai_credit_balances` | `test_ai.py` | **IMPLEMENTED** |
| Separate purchased / sub / tester credit buckets | Combined total only | Mixed into single `paid_credits` column | No ledger / separate columns | None for bucket isolation | **NOT IMPLEMENTED** |
| Credit transaction / ledger history | None | `AIUsageLog` (usage only, not grants/purchases/refunds) | `ai_usage_logs` | Partial | **PARTIALLY IMPLEMENTED** |
| Refund on failed AI generation | Displays error | `refund_ai_credits()` / `_refund_credits()` **(refunds free credits into `paid_credits` bug!)** | `ai_credit_balances` | Partial | **PARTIALLY IMPLEMENTED** |
| Premium subscription plans & checkout | None | None | Only `users.is_premium` bool | None | **NOT IMPLEMENTED** |
| Subscription status / expiry / grace period | Reads `entitlementProvider` | `resolve_entitlements()` reads `User.is_premium` | No subscription table | `test_entitlements.py` | **PARTIALLY IMPLEMENTED** |
| Restore purchases | None | None | None | None | **NOT IMPLEMENTED** |
| Extra AI credit packs & recharge | None | Admin-only `POST /api/v1/admin/users/{id}/ai-credits` | No `credit_packs` / `purchases` table | None | **NOT IMPLEMENTED** |
| Google Play Billing SDK | Absent from `pubspec.yaml` & `AndroidManifest.xml` | Absent | Absent | None | **NOT IMPLEMENTED** |
| Google Play Developer API verification & RTDN | None | None | None | None | **NOT IMPLEMENTED** |
| Advertisements (AdMob) | `DailyVibeFeedAdSlot` placeholder only | Feature flag only | None | None | **UI ONLY** |
| Internal tester entitlement (Phase 17.14) | `entitlementProvider` | `app/modules/entitlements/` | `internal_testers` (`0008`) | `test_entitlements.py`, `entitlement_service_test.dart` | **IMPLEMENTED** |

---

## C. Subscription Audit
- **Flutter:** No subscription overview, comparison, monthly/yearly plan selector, pricing, checkout, manage/cancel, restore purchase, grace-period, or billing history screens exist. `ProfileScreen` displays an entitlement summary card backed by `entitlementProvider`.
- **Backend:** No `subscriptions` module, no plan catalog, no expiry/renewal/cancellation/grace-period columns, no billing provider integration. `resolve_entitlements()` in `backend/app/modules/entitlements/service.py` checks `User.is_premium` (a boolean on `users`).

---

## D. AI Wallet Audit
- **Model:** `AICreditBalance` (`ai_credit_balances`) in `backend/app/modules/ai/models.py`:
  - `user_id` (unique FK → `users.id`)
  - `free_daily_remaining` (int, default `5`)
  - `last_free_reset_date` (date, UTC daily reset)
  - `paid_credits` (int, default `0`)
- **Audit Log:** `AIUsageLog` (`ai_usage_logs`) logs `task_type`, `provider`, `model_name`, `input_chars`, `output_chars`, `credits_charged`, `writing_fingerprint`, `estimated_cost_usd` — **does not** log purchases, admin grants, tester grants, or refunds.
- **Confirmed Defect:** `refund_ai_credits()` (`backend/app/modules/ai/service.py:151`) and `_refund_credits()` (`backend/app/modules/daily_vibe/service.py:318`) unconditionally add refunded credits to **`paid_credits`**, even when `reserve_ai_credits()` originally deducted from **`free_daily_remaining`**. This converts expiring free daily credits into permanent `paid_credits` whenever an upstream AI call fails or is rejected by moderation.

---

## E. Extra Credit Recharge Audit
- **Flutter:** No credit-pack screen, model, repository, product query, consumable purchase flow, pending state, or recharge navigation exists.
- **Backend:** Only an **admin-only** manual grant endpoint exists: `POST /api/v1/admin/users/{user_id}/ai-credits` (`backend/app/modules/admin/router.py:187`, `GrantAICreditsRequest` `1..10000`). No `credit_packs` table, purchase token verification, duplicate token protection, reversal/refund handling, or RTDN webhooks exist.

---

## F. Google Play Billing Audit
- **`flutter_app/pubspec.yaml`:** No `in_app_purchase`, `in_app_purchase_android`, or `purchases_flutter`.
- **`flutter_app/android/app/src/main/AndroidManifest.xml`:** No `<uses-permission android:name="com.android.vending.BILLING" />`.
- **Product IDs:** None defined in source code.
- **Verification:** No Google Play Developer API client or service-account env config exists in backend.

---

## G. Advertisement Audit
- **`flutter_app/pubspec.yaml`:** No `google_mobile_ads` dependency.
- **`AndroidManifest.xml`:** No `com.google.android.gms.ads.APPLICATION_ID` meta-data.
- **UI placeholder only:** `flutter_app/lib/features/daily_vibe/presentation/widgets/daily_vibe_feed_ad_slot.dart` renders `"Development ad slot placeholder — no ad SDK or production IDs configured."`, gated by `dailyVibeEntitlementProvider.shouldShowFeedAds`.
- **Ad gating foundation:** `adsEnabledProvider` (`flutter_app/lib/core/entitlements/entitlement_service.dart:41`) correctly suppresses ads for verified `premium` and `internal_tester` sessions.

---

## H. Internal Tester Audit (Phase 17.14)
- **Table:** `internal_testers` (migration `0008_internal_testers.py`) with `user_id`, `enabled`, `expires_at`, `ai_credit_allowance`, `last_grant_month` (`YYYY-MM`), `revoked_at`, `created_by`.
- **Server-authoritative:** Client flags (`INTERNAL_TESTING=true`) never grant access. Admin routes enforce `Depends(require_admin)`.
- **Idempotency:** Monthly grants use atomic `UPDATE ... WHERE last_grant_month IS NULL OR last_grant_month != :grant_month`.
- **Caveat:** `grant_monthly_tester_credits()` deposits monthly tester credits into the shared `paid_credits` column, so tester grants and future purchased credits are **not** tracked in separate buckets.

---

## I. Per-Module Credit Consumption Audit

| Module | Backend Credit Mechanism | Shared Wallet (`ai_credit_balances`) | Refund on Failure | Notes |
| --- | --- | --- | --- | --- |
| **AI Document Lab (15 tools)** | `reserve_ai_credits` / `refund_ai_credits` | Yes | Yes (bug: refunds to `paid_credits`) | PDF/Resume/Invoice local parts are free |
| **AI Writing Lab (20 tools)** | `reserve_ai_credits` | Yes | Via shared reservation | Server-authoritative pricing |
| **AI Vision Studio (20 tools)** | `reserve_ai_credits` | Yes | Via shared reservation | 5 local tools cost 0 credits |
| **AI Productivity Lab (20 tools)** | `reserve_ai_credits` | Yes | Via shared reservation | Local editing/history cost 0 credits |
| **DailyVibe AI Quote Generator** | Atomic `UPDATE ai_credit_balances` + `_refund_credits` | Yes | Yes (bug: refunds to `paid_credits`) | Feed browsing is always free (0 credits); idempotent job dedup |

---

## J. Actual API Endpoints

| Method | Route | Auth | Purpose |
| --- | --- | --- | --- |
| `GET` | `/api/v1/ai/credits` | User JWT | Read `free_daily_remaining`, `last_free_reset_date`, `paid_credits`, `total_available` |
| `GET` | `/api/v1/account/entitlements` | User JWT | Server-authoritative `access_level`, premium flags, `ads_enabled`, credit balance/limit |
| `GET/POST/PATCH/DELETE` | `/api/v1/admin/internal-testers*` | Admin JWT | Manage internal testers & idempotent monthly grants |
| `POST` | `/api/v1/admin/users/{user_id}/ai-credits` | Admin JWT | Manual admin credit grant (`1..10000`) |
| `POST` | `/api/v1/daily-vibe/generate` | User JWT | Idempotent AI quote generation (`QUOTE_CREDIT_COST = 1`) |

**Missing:** All public subscription plan, purchase verification, restore purchase, credit-pack catalog, credit purchase verification, billing history, and RTDN webhook endpoints.

---

## K. Actual Database Models and Migrations
- Migrations present: `0001_initial_schema.py` through `0009_deactivate_removed_catalog.py`.
- Relevant tables: `users` (`is_premium`), `ai_credit_balances`, `ai_usage_logs`, `internal_testers`.
- Missing tables: `subscription_plans`, `user_subscriptions`, `credit_packs`, `billing_transactions` / `purchase_events`, `credit_ledger`.

---

## L. Existing Test Coverage
- `backend/tests/test_entitlements.py` — verifies auth guards (`401`/`403`), client-flag spoof rejection, tester lifecycle, idempotent monthly grants, expiry, and revocation.
- `backend/tests/test_ai.py` — AI credits and gateway basics.
- `flutter_app/test/core/entitlements/entitlement_service_test.dart` — fail-closed client entitlement selector.
- **Missing:** Subscription lifecycle tests, Google Play receipt verification tests, duplicate purchase token tests, refund-bucket correctness tests, credit-pack purchase tests, AdMob tests.

---

## M. Missing Implementation (Prioritized)
- **P0 — Critical before accepting payments:**
  1. Google Play Billing SDK (`in_app_purchase`) + `com.android.vending.BILLING` permission.
  2. Server-side Google Play Developer API purchase verification (never trust client receipts).
  3. Database tables: `subscription_plans`, `user_subscriptions`, `credit_packs`, `billing_transactions`, `credit_ledger` (with unique `purchase_token` constraint).
  4. Fix `refund_ai_credits()` / `_refund_credits()` so free-credit deductions refund back to `free_daily_remaining`, not `paid_credits`.
  5. Separate credit buckets: `free_daily_remaining`, `subscription_credits`, `tester_credits`, `purchased_credits`.
- **P1 — Required for reliable monetization:**
  6. Real-time Developer Notifications (RTDN) webhook for renewals, cancellations, grace periods, refunds, and chargebacks.
  7. Flutter Subscription Paywall, Credit Recharge Store, Restore Purchases, and Billing History screens.
  8. AdMob SDK integration (`google_mobile_ads`) + test/prod ad unit configuration + consent flow.
- **P2 — Recommended:**
  9. Reconcile expired/revoked subscriptions via periodic backend job.
  10. Admin billing audit dashboard.
- **P3 — Future:**
  11. Promotional codes, regional pricing experiments, referral bonus credits.

---

## N. Security Risks (Confirmed)
1. **Free-to-Paid Credit Laundering Bug (Medium/High):** `refund_ai_credits()` and `_refund_credits()` unconditionally refund into `paid_credits` regardless of which bucket was deducted during reservation.
2. **Mixed Credit Buckets (Medium):** Tester monthly grants and future purchased credits share `paid_credits`, making chargeback/refund clawbacks and expiry policies impossible to audit accurately.
3. **No Purchase Idempotency Table:** There is no `billing_transactions` table enforcing unique Google Play `purchase_token` values yet.

---

## O. Recommended Implementation Roadmap
- **Phase M.2** — Monetization Architecture, DB Schema (`subscription_plans`, `user_subscriptions`, `credit_packs`, `billing_transactions`, `credit_ledger`), & Fix Refund-Bucket Bug.
- **Phase M.3** — AI Credit Wallet Hardening (separate credit buckets + full ledger + concurrency tests).
- **Phase M.4** — Google Play Billing SDK & Server-Side Purchase Verification / RTDN Webhooks.
- **Phase M.5** — Premium Subscription & Extra Credit Recharge UI + Restore Purchases + Billing History.
- **Phase M.6** — AdMob SDK Integration & Consent Management (suppressed for Premium & Internal Testers).
- **Phase M.7** — Play Console License Tester Sandbox Verification & Release Readiness.

---

## P. Final Verdict — Explicit Answers

1. **Can a normal production user purchase Premium today?** **No.**
2. **Can a normal production user buy extra AI credits today?** **No.**
3. **Can a Free user purchase only extra AI credits without subscribing?** **Not implemented yet** (no purchase flow or credit-pack table).
4. **Can a Premium user purchase additional credits after exhausting the monthly allowance?** **Not implemented yet.**
5. **Are all four AI Labs connected to the same wallet?** **Yes** — all use `ai_credit_balances` (`reserve_ai_credits`).
6. **Is DailyVibe connected to the same wallet?** **Yes** — `POST /api/v1/daily-vibe/generate` deducts from and refunds to `ai_credit_balances`.
7. **Are purchased credits separate from subscription credits?** **No** — `ai_credit_balances` only has `free_daily_remaining` and `paid_credits`.
8. **Are failed AI generations refunded?** **Yes, with a confirmed bug** — refunds always go to `paid_credits` even if deducted from `free_daily_remaining`.
9. **Is Google Play purchase verification implemented?** **No.**
10. **Are real advertisements implemented?** **No** — only a placeholder widget (`DailyVibeFeedAdSlot`).
11. **What must be completed before public launch?** Fix the refund-bucket bug, separate credit buckets with a ledger, implement Google Play Billing + server verification + RTDN webhooks, add subscription/recharge/history UI, configure Firebase (`google-services.json`), and integrate AdMob with consent.
