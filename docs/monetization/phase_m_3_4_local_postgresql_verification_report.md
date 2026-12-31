# Phase M.3.4 — Local PostgreSQL Authentication & Financial Verification Report

## 1. Status Summary
- **Production database (Neon `neondb`):** Confirmed **untouched**.
- **Local PostgreSQL 17 Windows service:** `postgresql-x64-17` is installed and `Running` on `127.0.0.1:5432` (`C:\Program Files\PostgreSQL\17\bin\psql.exe`).
- **Authentication status:** No password or `TEST_DATABASE_URL` is configured in this shell session (`fe_sendauth: no password supplied`). Passwords were **never** requested in chat, printed, or bypassed.
- **PostgreSQL execution status:** **BLOCKED** pending the developer running the safe local verification script with their own PostgreSQL 17 credentials.

## 2. Hard Isolation Safeguards Added
1. **`backend/tests/test_postgres_wallet_concurrency.py`**: Added `_assert_isolated_test_pg_url()` which refuses to execute against any non-local host or non-test database name (verified blocking Neon and `postgres` DBs).
2. **`backend/scripts/verify_local_pg_m34.ps1`**: Verifies:
   - `TEST_DATABASE_URL` host is strictly `127.0.0.1`
   - Database name is strictly `techhub_m34_test`
   - Queries actual `current_database()`, `inet_server_addr()`, `inet_server_port()`, and `version()` before running any migration
   - Never prints credentials
   - Runs `alembic upgrade head`, `downgrade 0010_unified_credit_wallet`, `upgrade head`, `pytest tests/test_postgres_wallet_concurrency.py -v`, and full `pytest -q`

## 3. Safe Developer Setup Instructions (Do Not Share Passwords in Chat)
Run in your own local PowerShell window:

```powershell
$pgBin = "C:\Program Files\PostgreSQL\17\bin"

# 1. Authenticate locally and create a dedicated test role + disposable DB
& "$pgBin\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "CREATE ROLE techhub_test_role LOGIN PASSWORD '<choose-local-password>';"
& "$pgBin\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "CREATE DATABASE techhub_m34_test OWNER techhub_test_role;"

# 2. Configure session-only TEST_DATABASE_URL (never put in production .env)
$env:TEST_DATABASE_URL = "postgresql+asyncpg://techhub_test_role:<choose-local-password>@127.0.0.1:5432/techhub_m34_test"

# 3. Run the guarded verification script
Set-Location "d:\TechHub\backend"
.\scripts\verify_local_pg_m34.ps1

# 4. Tear down after verification
& "$pgBin\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "DROP DATABASE IF EXISTS techhub_m34_test;"
& "$pgBin\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "DROP ROLE IF EXISTS techhub_test_role;"
```

### Safe Windows Password Recovery (If Local `postgres` Password Is Forgotten)
1. Open **Services** or an elevated PowerShell prompt and note `C:\Program Files\PostgreSQL\17\data\pg_hba.conf`.
2. **Temporarily** back up `pg_hba.conf`, change the `127.0.0.1/32` line from `scram-sha-256` to `trust` (do **not** change `0.0.0.0/0` or expose port 5432), and restart `postgresql-x64-17`.
3. Run: `& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -h 127.0.0.1 -U postgres -d postgres -c "ALTER USER postgres WITH PASSWORD '<new-strong-password>';"`
4. **Immediately** restore the backed-up `pg_hba.conf` (`scram-sha-256`) and restart `postgresql-x64-17`.

## 4. Verification Results From This Session
- **Production DB untouched:** Confirmed.
- **Offline / SQLite full backend regression (Phase M.3.3 baseline, no app code modified in M.3.4):** `94 passed, 5 skipped (PG), 0 failed` (exit `0`).
- **PostgreSQL 17 live concurrency & migration execution:** **BLOCKED** (awaiting developer running `verify_local_pg_m34.ps1` locally).
- **Security:** Isolation guards confirmed rejecting Neon and `postgres` database URLs.

## 5. Remaining Blockers
- Execute `backend/scripts/verify_local_pg_m34.ps1` locally against `techhub_m34_test` and record the actual PostgreSQL 17 output before enabling real-money Google Play Billing.

## 6. Final Verdict
**READY FOR LIMITED DEVELOPMENT, BLOCKERS REMAIN**
