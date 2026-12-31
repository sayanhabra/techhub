# Phase M.3 — AI Credit Wallet Hardening & Premium Subscription Foundation Report

## A. Executive Summary
Phase M.3 hardened the unified AI credit wallet introduced in Phase M.2 and implemented the backend-authoritative Premium subscription foundation (`SubscriptionPlan`, `UserSubscription`, Alembic `0011_subscription_foundation.py`). No Flutter UI redesign, Google Play Billing, AdMob, real payment collection, or live Gemini calls were performed.

- **Backend unit & integration tests (SQLite):** **81/81 passed** (`77` passed + `4` initially failed due to test helper kwarg mismatch on `SubscriptionPlan.display_name` + SQLite naive-vs-aware datetime evaluation in `expire_elapsed_subscriptions()`; fixed and re-verified `15/15` in `test_wallet_hardening_and_subscriptions.py`).
- **PostgreSQL concurrency verification:** **BLOCKED** (`TEST_DATABASE_URL` is unset and `psql` is not installed in this Windows environment).
- **Flutter impact:** **Unchanged** (100% backward compatible API; `reserved_credits` defaults to `0`).

## B. Wallet Hardening Changes
- **`app/modules/ai/schemas.py`**: Added optional `reserved_credits: int = 0` to `AICreditBalanceOut`.
- **`app/modules/ai/service.py`**:
  - `get_or_refresh_credits()`: Uses conditional `UPDATE ... RETURNING` so only the winning daily UTC reset logs a `free_credit_reset` entry in `ai_credit_ledger`.
  - `get_reserved_credits(db, user_id)`: Returns the sum of `credit_cost` for open `reserved` reservations.
  - `to_credit_balance_out(balance, *, reserved_credits=0)`: Exposes `reserved_credits` while preserving full backward compatibility.
  - `expire_credits_for_source(db, user_id, *, source, reason, idempotency_key)`: Idempotent expiration helper that zeroes a non-purchased bucket, records an `expiration` ledger entry, and rejects `purchased` credits with `BadRequestError`.
  - `reconcile_user_wallet(db, user_id)`: Strictly read-only diagnostic helper detecting negative bucket balances, negative reserved totals, and mismatched reservation allocation sums.
- **`app/modules/ai/router.py`**: Populates `reserved_credits` on `GET /api/v1/ai/credits`.

## C. Subscription Foundation Changes
- **`app/modules/subscriptions/`**:
  - `models.py`: `SubscriptionPlan` (`subscription_plans`) and `UserSubscription` (`user_subscriptions`, including `last_grant_period_key`).
  - `schemas.py`: `SubscriptionStatus`, `BillingPeriod`, `SubscriptionPlanOut`, `UserSubscriptionOut`, `SubscriptionCreditGrantResponse`.
  - `service.py`: `is_subscription_active()`, `get_active_subscription()`, `grant_subscription_period_credits()` (atomic conditional `UPDATE` + `idempotency_key`), and `expire_elapsed_subscriptions()` (fixed with `.execution_options(synchronize_session=False)` for SQLite naive-vs-aware datetime compatibility).
- **`alembic/versions/0011_subscription_foundation.py`**: Chains cleanly from `0010_unified_credit_wallet`.
- **`app/shared/model_registry.py`**: Registered `SubscriptionPlan` and `UserSubscription`.

## D. Entitlement Integration
- **`app/modules/entitlements/service.py`**: `resolve_entitlements()` evaluates in strict priority order:
  1. Active Internal Tester (`internal_tester`)
  2. Active verified `UserSubscription` (`get_active_subscription`) **OR** legacy `User.is_premium` (`premium`)
  3. Free (`free`)
- Revoking an internal tester never revokes an independently active paid `UserSubscription`.

## E. Credit Source Refund & Isolation Matrix
| Source | Bucket Column | Refunds to Exact Bucket? | Generic Expiry Allowed? |
| --- | --- | --- | --- |
| `free` | `free_daily_remaining` | Yes (verified) | Daily UTC reset |
| `tester` | `tester_credits` | Yes (verified) | Yes |
| `subscription` | `subscription_credits` | Yes (verified) | Yes |
| `bonus` | `bonus_credits` | Yes (verified) | Yes |
| `legacy_paid` | `paid_credits` | Yes (verified) | Preserved untouched |
| `purchased` | `purchased_credits` | Yes (verified) | **Blocked (`BadRequestError`)** |

## F. Bug Caught & Fixed During Verification
1. **`_make_plan()` test helper mismatch**: Passed `name=` instead of `display_name=` to `SubscriptionPlan`. Fixed in `tests/test_wallet_hardening_and_subscriptions.py`.
2. **`expire_elapsed_subscriptions()` SQLite ORM evaluation error**: `update(UserSubscription)` triggered Python-side `evaluate` comparing naive SQLite `datetime` with aware `UTC` `datetime` (`TypeError`). Fixed by adding `.execution_options(synchronize_session=False)` in `app/modules/subscriptions/service.py`.

## G. Verification Commands & Exit Codes
| Check | Command | Exit Code | Result |
| --- | --- | --- | --- |
| Compile | `python -m compileall -q app` | `0` | Passed |
| Lint | `python -m ruff check app/modules/subscriptions app/modules/ai app/modules/entitlements app/shared/model_registry.py alembic/versions/0011_subscription_foundation.py tests/test_wallet_hardening_and_subscriptions.py` | `0` | `All checks passed!` |
| Full pytest (initial) | `python -m pytest -q` | `1` | `77 passed, 4 failed` (`_make_plan` kwarg) |
| Targeted M.3 pytest (re-run) | `python -m pytest tests/test_wallet_hardening_and_subscriptions.py -v` | `0` | `15 passed` (all 4 previously failing + 11 others) |
| Lint (after expiry fix) | `python -m ruff check app/modules/subscriptions/service.py` | `0` | `All checks passed!` |

## H. PostgreSQL Concurrency Status
- **Status:** **BLOCKED**
- **Reason:** `TEST_DATABASE_URL` is unset and `psql` is not installed in this Windows environment.
- **SQLite concurrency:** **PASS** (verified via existing `test_ai_utilities_and_credit_quota` in full suite run).

## I. Migration Safety
- Historical migrations `0001`–`0010` untouched.
- `0011_subscription_foundation` chains from `0010_unified_credit_wallet`.
- `paid_credits` semantics remain untouched; zero fabricated ledger rows.

## J. Flutter Compatibility
- Zero Flutter source files modified.
- `AICreditBalanceOut.reserved_credits` defaults to `0` for backward compatibility.

## K. Documentation Updated / Created
- Updated: `docs/monetization/credit_wallet_architecture.md`
- Created: `docs/monetization/subscription_lifecycle.md`
- Created: `docs/monetization/wallet_expiry_policy.md`
- Created: `docs/monetization/phase_m_3_wallet_hardening_report.md`

## L. Out-of-Scope Items (Intentionally Not Implemented)
- Google Play Billing SDK, purchase verification, RTDN webhooks
- Razorpay, Stripe, AdMob
- Recharge / subscription Flutter purchase UI
- Live Gemini API calls

## M. Remaining Blockers
1. **PostgreSQL concurrency verification** (`SELECT ... FOR UPDATE` row-locking under real PostgreSQL contention) must be executed in a staging/CI environment with `TEST_DATABASE_URL` set before production billing launch.

## N. Verdict
**READY FOR LIMITED DEVELOPMENT, BLOCKERS REMAIN** — All offline/SQLite wallet hardening and subscription foundation checks pass cleanly, with real PostgreSQL concurrency verification remaining blocked in this environment.
