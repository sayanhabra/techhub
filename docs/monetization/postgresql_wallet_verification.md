# TechHub+ PostgreSQL Wallet Verification Guide & Status

## 1. Current Environment Discovery (Phase M.3.3)
- **Production `DATABASE_URL` (`backend/.env`):** Points to Neon PostgreSQL (`neondb`) — **NEVER** use for destructive or concurrency tests.
- **Local PostgreSQL 17 Windows service:** **`postgresql-x64-17` is installed and `Running` on `127.0.0.1:5432`.**
  - Binary: `C:\Program Files\PostgreSQL\17\bin\psql.exe`
- **Blocker:** `TEST_DATABASE_URL` and `PGPASSWORD` are unset, so password-authenticated connection to `127.0.0.1:5432` failed with `fe_sendauth: no password supplied`.
- **Docker:** Not installed.
- **PostgreSQL concurrency verification status:** **BLOCKED** (awaiting local PostgreSQL 17 credentials / `TEST_DATABASE_URL`).

Do **not** modify `pg_hba.conf`, bypass authentication, or report PostgreSQL concurrency as passed based on SQLite test results.

## 2. Test Suite Location
`backend/tests/test_postgres_wallet_concurrency.py`

Covered scenarios (5 tests, automatically skipped when `TEST_DATABASE_URL` is unset or non-PostgreSQL):
1. `test_pg_concurrent_two_4_credit_reservations_against_5` — 2 × 4 credits vs 5 balance → 1 success, 1 `QuotaExceededError`, remaining `1`.
2. `test_pg_ten_concurrent_requests_and_duplicate_idempotency` — 10 concurrent 1-credit requests vs 3 balance → 3 successes, 7 rejections, remaining `0`.
3. `test_pg_concurrent_wallet_creation_and_daily_reset` — 4 concurrent wallet creations + 4 concurrent UTC resets → exactly 1 `free_credit_reset` ledger entry.
4. `test_pg_concurrent_duplicate_refund_and_settlement_race` — 2 simultaneous refunds + trailing settlement → exactly 1 refund, terminal status `refunded`.
5. `test_pg_concurrent_expiry_and_grants` — concurrent expiry, monthly tester grant, and subscription period grant → exactly 1 of each.

## 3. Exact Reproducible Commands (Using Local PostgreSQL 17)
```powershell
$pgBin = "C:\Program Files\PostgreSQL\17\bin"
$env:PGPASSWORD = "<local-postgres-password>"
& "$pgBin\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "CREATE DATABASE techhub_m33_test;"

Set-Location "d:\TechHub\backend"
$env:TEST_DATABASE_URL = "postgresql+asyncpg://postgres:<local-postgres-password>@127.0.0.1:5432/techhub_m33_test"
$env:DATABASE_URL = $env:TEST_DATABASE_URL
.venv\Scripts\python.exe -m alembic upgrade head
.venv\Scripts\python.exe -m pytest tests/test_postgres_wallet_concurrency.py -v
```

Tear down after verification:
```powershell
& "$pgBin\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "DROP DATABASE IF EXISTS techhub_m33_test;"
```
