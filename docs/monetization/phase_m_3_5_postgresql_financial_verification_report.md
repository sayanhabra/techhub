# Phase M.3.5 — PostgreSQL Financial Verification Report

## 1. Executive Summary
Phase M.3.5 audited database URL resolution across Alembic, FastAPI, `conftest.py`, and the PostgreSQL concurrency tests and **uncovered a critical isolation bug** in the prior `verify_local_pg_m34.ps1` script:

- `backend/alembic/env.py` calls `resolve_migration_database_url()`, which prioritizes **`MIGRATION_DATABASE_URL`** over `DATABASE_URL` (`-x db_url > alembic.ini > MIGRATION_DATABASE_URL > DATABASE_URL`).
- Because `backend/.env` defines `MIGRATION_DATABASE_URL` pointing to **Neon production (`neondb`)**, setting only `$env:DATABASE_URL` would have allowed Alembic to silently target Neon!

`backend/scripts/verify_local_pg_m34.ps1` has now been hardened to:
1. Prompt securely via `Read-Host -AsSecureString` (URL-encoding credentials, never printing raw URLs).
2. Override **all three** env vars (`DATABASE_URL`, `MIGRATION_DATABASE_URL`, `TEST_DATABASE_URL`) in a `try/finally` block that restores prior values on exit.
3. Pass `-x db_url=...` explicitly to every `alembic` command.
4. Abort on any Neon host, any host other than `127.0.0.1`, any port other than `5432`, any DB other than `techhub_m34_test`, any PostgreSQL major version other than `17`, or any skipped PostgreSQL test.

Because local PostgreSQL 17 credentials are not configured in this non-interactive shell, live PostgreSQL 17 execution remains **BLOCKED** pending local execution by the developer.

## 2. PostgreSQL Version & Isolated Database Verification
- Local Windows service `postgresql-x64-17` is `Running` on `127.0.0.1:5432`.
- Binary: `C:\Program Files\PostgreSQL\17\bin\psql.exe`.
- Neon production (`neondb`) was **never** accessed or modified.

## 3. Effective Database Configuration Audit
| Component | Source Precedence | Can Fall Back to Neon `.env`? |
| --- | --- | --- |
| `alembic/env.py` | `-x db_url > alembic.ini > MIGRATION_DATABASE_URL > DATABASE_URL` | **Fixed in script** (all 3 overridden + `-x db_url` passed) |
| `tests/conftest.py` | Sets `ENVIRONMENT=test`, `DATABASE_URL=sqlite+aiosqlite:///:memory:`, `_env_file=None` | No |
| `tests/test_postgres_wallet_concurrency.py` | Strictly `TEST_DATABASE_URL` + `_assert_isolated_test_pg_url()` | No (aborts on non-local host or non-test DB) |
| FastAPI app (`app/core/config.py`) | `DATABASE_URL` env var over `.env` | Shadowed inside `verify_local_pg_m34.ps1` |

## 4. Authentication Result
- `TEST_DATABASE_URL_SET=False`, `PGPASSWORD_SET=False`.
- `psql` check against `techhub_test_role@127.0.0.1:5432/techhub_m34_test` returned `fe_sendauth: no password supplied`.
- Passwords were never requested in chat, printed, or bypassed.

## 5. Migration Upgrade/Downgrade Result
- **PostgreSQL 17:** **BLOCKED** (ready to run via `backend/scripts/verify_local_pg_m34.ps1`).
- **SQLite roundtrip (`0009 → 0010 → 0011 → 0010 → 0011`):** Previously verified **PASS** (Phase M.3.1–M.3.3).

## 6. PostgreSQL Concurrency Test Results
- **Status:** **BLOCKED** (`5` tests implemented in `backend/tests/test_postgres_wallet_concurrency.py`, not yet executed against live PostgreSQL 17).

## 7. Financial Invariant Audit (Offline/SQLite Verified)
- No negative balances, no double-deduction of reserved credits, `purchased_credits` preserved across daily reset and subscription expiry, source-aware refunds, `skipped_expired` audit metadata with `orig=<N>`, read-only reconciliation.

## 8. Full Backend Regression
- No application source code (`app/`) or test code (`tests/`) was changed in Phase M.3.5.
- Latest completed full-suite run (Phase M.3.3): **`94 passed, 5 skipped (PG), 0 failed`**, exit `0`.

## 9. Ruff and Compile Results
- No Python files modified in Phase M.3.5.

## 10. Flutter Compatibility
- Unchanged (zero Flutter edits; existing Flutter regression results inherited).

## 11. Security Audit
- Critical `MIGRATION_DATABASE_URL` fallback risk caught and eliminated in `verify_local_pg_m34.ps1`.
- Script uses `SecureString`, URL-encoding, `mask_database_url()`, and `try/finally` env restoration.

## 12. Files Changed
- `backend/scripts/verify_local_pg_m34.ps1` (hardened)
- `docs/monetization/phase_m_3_5_postgresql_financial_verification_report.md` (created)
- `docs/monetization/postgresql_test_setup.md` (created)
- `docs/monetization/wallet_architecture.md` (created)

## 13. Remaining Blockers
- Run `d:\TechHub\backend\scripts\verify_local_pg_m34.ps1` locally with your PostgreSQL 17 `techhub_test_role` credentials (entered securely at the prompt) to execute the live PostgreSQL 17 migration roundtrip and 5 concurrency tests.

## 14. Final Verdict
**READY FOR LIMITED DEVELOPMENT, BLOCKERS REMAIN**
