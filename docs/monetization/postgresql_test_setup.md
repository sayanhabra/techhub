# TechHub+ Safe Local PostgreSQL 17 Test Setup

## 1. Prerequisites
- Local PostgreSQL 17 service `postgresql-x64-17` running on `127.0.0.1:5432`.
- Never use `backend/.env` (`neondb` on Neon) for tests.

## 2. One-Time Local Role & Disposable Database
Run locally in PowerShell (do not paste passwords into chat):

```powershell
$pgBin = "C:\Program Files\PostgreSQL\17\bin"
& "$pgBin\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "CREATE ROLE techhub_test_role LOGIN PASSWORD '<choose-local-password>';"
& "$pgBin\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "CREATE DATABASE techhub_m34_test OWNER techhub_test_role;"
```

## 3. Run Hardened Verification Script
```powershell
Set-Location "d:\TechHub\backend"
.\scripts\verify_local_pg_m34.ps1
```
The script will prompt securely for the role and password (`Read-Host -AsSecureString`), URL-encode them, override `DATABASE_URL`, `MIGRATION_DATABASE_URL`, and `TEST_DATABASE_URL` for the process only, pass `-x db_url=...` to Alembic, verify PostgreSQL 17 on `127.0.0.1:5432/techhub_m34_test`, run migration roundtrip + PostgreSQL concurrency tests (failing if any are skipped) + full pytest, and restore your previous environment variables on exit.

## 4. Clean Up
```powershell
& "$pgBin\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "DROP DATABASE IF EXISTS techhub_m34_test;"
& "$pgBin\psql.exe" -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "DROP ROLE IF EXISTS techhub_test_role;"
```
