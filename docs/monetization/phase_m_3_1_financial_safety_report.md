# Phase M.3.1 — Financial Safety, PostgreSQL Concurrency & Regression Verification Report

## A. Executive Summary
Phase M.3.1 audited the Phase M.2/M.3 unified AI credit wallet, subscription foundation, entitlements, migrations `0010`–`0011`, Flutter parsers, and security boundaries.

- **Completed:**
  - Hardened `refund_ai_credits()` so delayed refunds after daily UTC reset (`free`) or bucket expiry (`tester`/`subscription`) cannot inflate or resurrect expired credits (`status="skipped_expired"`, `amount=0`).
  - Verified pre-`0010` historical balance preservation (`paid_credits` preserved untouched, zero fabricated ledger rows) and `0009 → 0010 → 0011 → 0010 → 0011` migration roundtrip.
  - Verified legacy `User.is_premium` access boundaries and flagged 3 direct `user.is_premium` checks bypassing `resolve_entitlements()`.
  - Verified SQLite concurrency (`2` concurrent `4`-credit reservations vs `5` credits → exactly `1` succeeds, `1` fails, balance `1`).
  - Verified full backend regression: **`89 passed`, `0 failed`, `0 skipped` (exit `0`)**.
- **Blocked:**
  - **PostgreSQL concurrency verification** (`TEST_DATABASE_URL_SET=False`, `PSQL=False`, `DOCKER=False`).

## B. Actual Files Inspected and Changed
- **Inspected:**
  - `backend/app/modules/ai/{models,schemas,service,router}.py`
  - `backend/app/modules/subscriptions/{models,schemas,service}.py`
  - `backend/app/modules/entitlements/{service,router}.py`
  - `backend/app/modules/admin/router.py`
  - `backend/app/modules/auth/{models,schemas}.py`
  - `backend/app/modules/users/{router,schemas}.py`
  - `backend/alembic/versions/{0010_unified_credit_wallet,0011_subscription_foundation}.py`
  - `flutter_app/lib/core/entitlements/entitlement_model.dart`
  - `flutter_app/lib/features/ai_document_lab/domain/entities/document_lab_activity.dart`
- **Changed:**
  - `backend/app/modules/ai/service.py` — delayed-refund safety checks in `refund_ai_credits()` for post-reset `free` and post-expiry `tester`/`subscription` buckets.
  - `backend/tests/test_phase_m_3_1_financial_safety.py` — new test suite (8 tests covering delayed refunds, mixed-source partial expiry, settlement-after-refund, cross-user refund isolation, pre-`0010` migration safety + `0011` roundtrip, SQLite concurrency race, and privilege escalation).
  - `docs/monetization/{credit_wallet_architecture,subscription_lifecycle,wallet_expiry_policy}.md` — updated.
  - `docs/monetization/phase_m_3_1_financial_safety_report.md` — created.

## C. Full Backend Regression
| Check | Command | Exit Code | Result |
| --- | --- | --- | --- |
| Compile | `python -m compileall -q app` | `0` | Passed |
| Full Ruff | `ruff check app tests alembic` | `1` | `145` pre-existing issues (mostly `E501` in legacy `0005`–`0007` migrations & Phase 14 files) |
| M.3.1 Ruff | `ruff check app/modules/ai/service.py tests/test_phase_m_3_1_financial_safety.py` | `0` | `All checks passed!` |
| Baseline pytest | `pytest -q` (before M.3.1 edits) | `0` | `81 passed, 0 failed, 0 skipped` |
| Intermediate pytest | `pytest -q` (with new M.3.1 tests) | `1` | `88 passed, 1 failed` (`sqlite:///` vs `sqlite+aiosqlite:///`) |
| **Final full pytest** | `pytest -q` | **`0`** | **`89 passed, 0 failed, 0 skipped` (113.21s)** |

## D. Wallet Lifecycle Verification
- **Deduction priority:** `free → tester → subscription → bonus → legacy_paid → purchased`.
- **Delayed refund after daily UTC reset (`free`):** Skipped; logs `status="skipped_expired"`, `amount=0`; `free_daily_remaining` never exceeds daily cap.
- **Delayed refund after bucket expiry (`tester`/`subscription`):** Skipped; logs `status="skipped_expired"`, `amount=0`; expired credits are never resurrected.
- **Delayed refund for `purchased` / `bonus` / `legacy_paid`:** Restored exactly to original bucket.
- **Mixed-source reservation with partial-period expiry:** Expired subscription bucket skipped while `purchased` bucket restored cleanly.
- **Settlement after refund / refund after settlement / duplicate refund / duplicate settlement:** Strictly no-op.
- **Cross-user refund attempt:** Blocked by atomic `WHERE user_id = :caller_id`.

## E. Historical Migration Safety
- Verified on an isolated SQLite database upgraded from `0009_deactivate_removed_catalog`:
  - Legacy `paid_credits=42`, `free_daily_remaining=3` preserved untouched across `0010` and `0011`.
  - All 4 new columns initialized to `0`.
  - Zero fabricated ledger entries (`COUNT(*) == 0`).
  - `paid_credits` is never reclassified as `purchased_credits`.

## F. Legacy Premium Entitlement Audit
- Normal users **cannot** mutate `User.is_premium` (`PATCH /users/me` accepts only `full_name`).
- `User.is_premium` **cannot** trigger subscription credit grants.
- `resolve_entitlements()` evaluates: Active Internal Tester → Active `UserSubscription` or legacy `User.is_premium` → Free.
- **Direct `user.is_premium` bypasses discovered (flagged for Phase M.4 cleanup):**
  - `app/modules/ai_productivity_lab/service.py:87`
  - `app/modules/ai_writing_lab/policy.py:32,61`
  - `app/modules/media/service.py:117`
  These bypass `resolve_entitlements()` so active `UserSubscription` / `InternalTester` users won't get Premium access on those three paths until migrated.

## G. Subscription Lifecycle Verification
- Unique `code` on `subscription_plans`; `billing_period` (`monthly`/`yearly`); `last_grant_period_key` enforces one grant per billing period alongside `idempotency_key` in `ai_credit_ledger`.
- `active`, `grace_period`, and unexpired `cancelled` grant Premium; elapsed `cancelled`, `pending`, `expired`, and `revoked` do not.
- `expire_elapsed_subscriptions()` transitions elapsed rows to `expired` with `auto_renewing=False` while preserving `purchased_credits` spendable.
- Revoking an internal tester never revokes an independently active paid `UserSubscription`.

## H. Ledger Consistency and Reconciliation
- Every mutation writes its balance update and ledger row inside the same SQLAlchemy transaction.
- `reconcile_user_wallet()` is strictly read-only.
- `reserved_credits` is exposed separately from `total_available` (never double-counted).

## I. Concurrency Verification
```text
SQLite concurrency: PASS
PostgreSQL concurrency: BLOCKED
```
- **SQLite verified:** Two concurrent `4`-credit reservations against `5` credits → exactly `1` succeeded, `1` raised `QuotaExceededError`, remaining `free_daily_remaining == 1`.
- **PostgreSQL blocked reason:** `TEST_DATABASE_URL_SET=False`, `PSQL=False`, `DOCKER=False` in this Windows environment.
- **Reproducible command once PostgreSQL is available:**
  ```powershell
  $env:TEST_DATABASE_URL="postgresql+asyncpg://postgres:postgres@localhost:5432/techhub_test"
  pytest tests/test_phase_m_3_1_financial_safety.py tests/test_wallet_hardening_and_subscriptions.py tests/test_unified_credit_wallet.py -v
  ```

## J. Migration 0010 and 0011 Verification
- Verified `0009 → 0010 → 0011 → 0010 → 0011` on an isolated temporary SQLite database.
- `subscription_plans` and `user_subscriptions` tables registered cleanly; legacy wallet preserved untouched across roundtrip.
- Note: Downgrading `0010` in production would drop `ai_credit_ledger` and `ai_credit_reservations` (financial history), so production rollbacks must be forward-fix only.

## K. Flutter Compatibility
- **No Flutter code changes needed.**
- Verified `DocumentLabCreditSummary.fromJson()` (`free_daily_remaining`, `paid_credits`, `total_available`) and `EntitlementModel.fromJson()` (`ai_credit_balance`, `access_level`, `premium_enabled`, etc.) remain 100% backward compatible.

## L. Security Findings
- Normal user `PATCH /api/v1/users/me` with `is_premium: true, role: "admin"` leaves both unchanged (`False`, `"user"`).
- Normal user `POST /api/v1/admin/users/{id}/ai-credits` → `403`.
- Normal user `POST /api/v1/admin/internal-testers/{id}/grant-credits` → `403`.
- No public HTTP endpoint exists for subscription credit grants or credit expiration.
- Cross-user reservation refunds are blocked atomically (`WHERE user_id = :caller_id`).
- Ledger rows never store AI prompts, documents, images, tokens, or payment secrets.

## M. Remaining Blockers
- **Code blockers:** Migrate 3 legacy direct `user.is_premium` checks (`ai_productivity_lab/service.py:87`, `ai_writing_lab/policy.py:32,61`, `media/service.py:117`) to `resolve_entitlements()`.
- **Environment blockers:** No PostgreSQL instance / Docker / `TEST_DATABASE_URL` in this Windows environment to run real `SELECT ... FOR UPDATE` PostgreSQL concurrency verification.
- **Product policy decisions:** Finalize commercial subscription plan pricing/credit allowances and whether `bonus_credits` expire on a schedule.
- **Production deployment requirements:** Execute PostgreSQL concurrency verification in staging/CI and confirm forward-only backup strategy before running `0010`/`0011` on Neon production.

## N. Final Verdict
**READY FOR LIMITED DEVELOPMENT, BLOCKERS REMAIN**
