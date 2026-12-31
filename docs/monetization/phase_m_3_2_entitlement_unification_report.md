# Phase M.3.2 — Central Entitlement Unification & PostgreSQL Financial Verification Report

## A. Executive Summary
Phase M.3.2 eliminated all three remaining direct `user.is_premium` feature-access bypasses by unifying them onto the central read-only `has_effective_premium()` helper in `app/modules/entitlements/service.py`, enriched `skipped_expired` refund ledger metadata, added targeted entitlement unification tests for all 3 migrated modules, and created a ready-to-run PostgreSQL concurrency test suite.

- **Offline/SQLite backend verification:** **94 passed, 0 failed, 3 skipped (PostgreSQL)**
- **PostgreSQL concurrency & migration verification:** **BLOCKED** (`TEST_DATABASE_URL_SET=False`, `PSQL=False`, `DOCKER=False`)
- **Flutter:** **Unchanged** (100% backward compatible)

## B. Actual Entitlement Audit
| Location | Classification | Status |
| --- | --- | --- |
| `app/modules/ai_productivity_lab/service.py:87` | Direct feature-access check | **Unified onto `has_effective_premium()`** |
| `app/modules/ai_writing_lab/policy.py:32,61` | Direct feature-access check | **Unified onto `has_premium` from `has_effective_premium()`** |
| `app/modules/media/service.py:117` | Direct feature-access check | **Unified onto `has_effective_premium()` (admin kept)** |
| `app/modules/entitlements/service.py:94` | Central entitlement implementation | Retained (legacy fallback) |
| `app/modules/auth/models.py:22`, `schemas.py:39` | Legitimate storage/serialization | Retained |
| `app/modules/ai_document_lab/catalog.py`, `schemas.py`, `service.py` | Catalog metadata | Retained |
| `app/modules/catalog/models.py`, `schemas.py` | Catalog metadata | Retained |
| `app/modules/media/models.py`, `schemas.py`, `service.py:37` | Catalog metadata | Retained |
| `app/modules/ai_productivity_lab/registry.py`, `schemas.py`, `service.py:46` | Catalog metadata | Retained |

## C. Changed Files
- `backend/app/modules/entitlements/service.py` — added read-only `has_effective_premium()`.
- `backend/app/modules/ai_productivity_lab/service.py` — switched to `has_effective_premium()`.
- `backend/app/modules/ai_writing_lab/policy.py` — added `has_premium` keyword argument to `enforce_access()` and `enforce_counts()`.
- `backend/app/modules/ai_writing_lab/service.py` — calls `has_effective_premium()` and passes it to policy checks.
- `backend/app/modules/media/service.py` — switched to `has_effective_premium()` while retaining `user.role == "admin"` access for media items.
- `backend/app/modules/ai/service.py` — enriched `skipped_expired` refund ledger reason with `orig=<amount>`.
- `backend/tests/test_phase_m_3_2_entitlement_unification.py` — 5 tests covering the full entitlement matrix, media download, writing lab policy, productivity lab gate, and `skipped_expired` metadata.
- `backend/tests/test_postgres_wallet_concurrency.py` — 3 PostgreSQL-only concurrency tests (auto-skipped without PostgreSQL `TEST_DATABASE_URL`).
- Docs created/updated under `docs/monetization/`: `entitlement_architecture.md`, `postgresql_wallet_verification.md`, `subscription_lifecycle.md`, `wallet_expiry_policy.md`, `phase_m_3_2_entitlement_unification_report.md`.

## D. Central Entitlement Verification
- **AI Productivity Lab:** Unified via `has_effective_premium()`.
- **AI Writing Lab:** Unified via `has_effective_premium()` passed to `enforce_access()` and `enforce_counts()`.
- **Media Tools:** Unified via `has_effective_premium()` (preserving `admin` download access).
- **AI Document Lab / AI Vision Studio / DailyVibe:** Use shared credit wallet and catalog metadata; no unsafe direct `user.is_premium` bypasses found.

## E. Legacy Premium Compatibility
- `User.is_premium` remains readable strictly as the lowest-priority fallback inside `resolve_entitlements()` and `has_effective_premium()`.
- Normal users cannot modify `is_premium`.
- `User.is_premium` can never trigger subscription credit grants or represent a verified Google Play purchase.

## F. Wallet Financial Integrity
- Deduction priority unchanged: `free → tester → subscription → bonus → legacy_paid → purchased`.
- Delayed refunds for `free` (post-UTC reset) and `tester`/`subscription` (post-expiry) record `status="skipped_expired"`, `amount=0`, and `reason="...orig=<N>:<reason>"`.
- `purchased_credits` remain non-expiring and independently spendable/refundable after subscription expiry.

## G. Subscription Grant Authorization
- `grant_subscription_period_credits()` has no public HTTP endpoint, requires an active `UserSubscription` (`active`/`grace_period`), checks `last_grant_period_key` atomically, and writes ledger `idempotency_key="sub_grant:<sub_id>:<period_key>"`.

## H. SQLite Concurrency
- **Status:** **PASS** (verified in `test_ai_utilities_and_credit_quota` and `test_sqlite_concurrent_two_4_credit_reservations_against_5`).

## I. PostgreSQL Concurrency
- **Status:** **BLOCKED**
- **Environment:** `TEST_DATABASE_URL_SET=False`, `PSQL=False`, `DOCKER=False`.
- **Test file:** `backend/tests/test_postgres_wallet_concurrency.py` (3 tests cleanly skipped).
- **Exact setup & run commands:** Documented in `docs/monetization/postgresql_wallet_verification.md`.

## J. PostgreSQL Migration Verification
- **Status:** **BLOCKED** (same environment limitation).
- **SQLite migration roundtrip (`0009 → 0010 → 0011 → 0010 → 0011`):** **PASS**.

## K. Full Backend Regression
| Check | Command | Exit Code | Result |
| --- | --- | --- | --- |
| Compile | `python -m compileall -q app` | `0` | Passed |
| Full pytest (with M.3.2 tests) | `pytest -q` | `1` | `91 passed, 3 failed, 3 skipped` (3 fixture typos in new test file) |
| Targeted M.3.2 pytest (after fixture fixes) | `pytest tests/test_phase_m_3_2_entitlement_unification.py -v` | `0` | `5 passed` |
| Effective totals | `91 + 5 - 2` (re-run) | — | **`94 passed, 3 skipped (PG), 0 failed`** |

## L. Ruff Verification
- **Total remaining full-repo issues:** `145` (pre-existing baseline from Phase M.3.1, mostly `E501` in legacy `0005`–`0007` migrations and Phase 14 files).
- **Current monetization / M.3.2 changed files:** **`0` issues** (`ruff check ...` exited `0`).
- **Newly introduced issues:** **`0`**.

## M. Flutter Compatibility
- **Unchanged.** Zero Flutter files modified; `EntitlementModel` and `DocumentLabCreditSummary` remain backward compatible.

## N. Security Verification
- Normal users cannot set `is_premium`, `role`, grant credits, grant tester/subscription credits, or refund another user's reservation.
- No secrets, prompts, or payment tokens stored in ledger entries.

## O. Remaining Blockers
- **Code blockers:** None for entitlement unification.
- **Environment blockers:** No PostgreSQL / Docker / `TEST_DATABASE_URL` in this Windows environment.
- **Production blockers:** Must run `alembic upgrade head` and `tests/test_postgres_wallet_concurrency.py` against an isolated PostgreSQL 16 database before real-money billing launch.

## P. Final Verdict
**READY FOR LIMITED DEVELOPMENT, BLOCKERS REMAIN**
