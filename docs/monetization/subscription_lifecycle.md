# TechHub+ Subscription Lifecycle (Phase M.3 Foundation)

## 1. Purpose
Introduces the backend-authoritative `SubscriptionPlan` and `UserSubscription` models (`alembic/versions/0011_subscription_foundation.py`) to support future Google Play Billing (Phase M.4) without coupling entitlements to any payment provider SDK yet.

## 2. Models
- **`SubscriptionPlan` (`subscription_plans`)**: Defines `code`, `display_name`, `description`, `billing_period` (`monthly` | `yearly`), `monthly_ai_credits`, `google_play_product_id`, and `active`.
- **`UserSubscription` (`user_subscriptions`)**: Tracks `user_id`, `plan_id`, `status`, `provider` (defaults to `google_play`, supports `manual_test`), `provider_subscription_reference`, `current_period_start`, `current_period_end`, `auto_renewing`, `cancelled_at`, and `last_grant_period_key`.

## 3. Status Semantics (`is_subscription_active`)
| Status | Active? | Notes |
| --- | --- | --- |
| `active` | Yes (while `current_period_end` is null or in the future) | Standard paid-through access |
| `grace_period` | Yes (while `current_period_end` is null or in the future) | Temporary billing retry grace window |
| `cancelled` | Yes **only** while `current_period_end > now` | Paid-through access continues until period ends |
| `pending` | No | Awaiting verified activation |
| `expired` | No | Period elapsed; `expire_elapsed_subscriptions()` transitions rows here |
| `revoked` | No | Immediately revoked |

## 4. Idempotent Period Credit Grants
`grant_subscription_period_credits(db, subscription_id, period_key)`:
- Allowed only for `active` or `grace_period` subscriptions whose period has not expired.
- Uses an atomic conditional `UPDATE` on `last_grant_period_key` plus `idempotency_key="sub_grant:<sub_id>:<period_key>"` in `ai_credit_ledger`.
- Duplicate calls for the same `period_key` return `already_granted=True` and `credits_granted=0`.
- Credits are deposited strictly into `subscription_credits` (never `purchased_credits` or `paid_credits`).

## 5. Expiry & Isolation Guarantees
- `expire_elapsed_subscriptions()` transitions elapsed `active`/`grace_period`/`cancelled` subscriptions to `expired` with `auto_renewing=False`.
- Expiring a subscription **never** deletes `purchased_credits`, `bonus_credits`, or `tester_credits`.
- Revoking an internal tester (`revoke_tester()`) **never** revokes an independently active paid `UserSubscription`.
- No unverified client payload can activate a subscription or trigger credit grants.

## 6. Legacy `User.is_premium` Compatibility & Unification (Phase M.3.2)
- Normal users **cannot** modify `User.is_premium` (`UpdateProfileRequest` only accepts `full_name`).
- `resolve_entitlements()` and `has_effective_premium()` evaluate: Active Internal Tester → Active `UserSubscription` → legacy `User.is_premium` → Free.
- `User.is_premium` **cannot** trigger subscription credit grants (`grant_subscription_period_credits()` requires a real `UserSubscription` row in `active`/`grace_period` status).
- **All three previously flagged bypasses were unified in Phase M.3.2:**
  - `app/modules/ai_productivity_lab/service.py` now calls `has_effective_premium()`.
  - `app/modules/ai_writing_lab/policy.py` + `service.py` now pass `has_premium=await has_effective_premium(...)`.
  - `app/modules/media/service.py` now calls `has_effective_premium()` (while keeping `user.role == "admin"` access for media items).
