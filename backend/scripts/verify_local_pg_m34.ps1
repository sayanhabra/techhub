# Safe local PostgreSQL 17 isolation, migration, and concurrency verification script.
# CRITICAL: Overrides DATABASE_URL, MIGRATION_DATABASE_URL, AND TEST_DATABASE_URL AND passes
# `-x db_url=...` to Alembic so backend/.env (Neon production) can NEVER be targeted.
# Restores previous process environment variables in finally{}. Never prints credentials.
$ErrorActionPreference = "Stop"

$prevDbUrl = $env:DATABASE_URL
$prevMigUrl = $env:MIGRATION_DATABASE_URL
$prevTestUrl = $env:TEST_DATABASE_URL

try {
    if (-not $env:TEST_DATABASE_URL) {
        Write-Host "TEST_DATABASE_URL is not set."
        $pgUser = Read-Host "Local PostgreSQL test role (e.g. techhub_test_role)"
        $secPass = Read-Host "Password for '$pgUser' (input hidden)" -AsSecureString
        $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secPass)
        try {
            $plainPass = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
        } finally {
            [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
        }
        $encUser = [System.Uri]::EscapeDataString($pgUser)
        $encPass = [System.Uri]::EscapeDataString($plainPass)
        $plainPass = $null
        $env:TEST_DATABASE_URL = "postgresql+asyncpg://${encUser}:${encPass}@127.0.0.1:5432/techhub_m34_test"
    }

    try {
        $uri = [System.Uri]($env:TEST_DATABASE_URL -replace "^postgresql\+asyncpg://", "postgresql://")
    } catch {
        Write-Error "ABORT: Could not parse TEST_DATABASE_URL as a valid URI."
        exit 1
    }

    $targetHost = $uri.Host.ToLowerInvariant()
    $targetPort = if ($uri.Port -gt 0) { $uri.Port } else { 5432 }
    $targetDb = $uri.AbsolutePath.TrimStart("/")

    if ($targetHost -like "*neon.tech*") {
        Write-Error "ABORT: Refusing to target a Neon host!"
        exit 1
    }
    if ($targetHost -ne "127.0.0.1") {
        Write-Error "ABORT: Isolation check failed. Host must be strictly 127.0.0.1 (got '$targetHost')."
        exit 1
    }
    if ($targetPort -ne 5432) {
        Write-Error "ABORT: Isolation check failed. Port must be 5432 (got $targetPort)."
        exit 1
    }
    if ($targetDb -ne "techhub_m34_test") {
        Write-Error "ABORT: Isolation check failed. Database must be strictly 'techhub_m34_test' (got '$targetDb')."
        exit 1
    }

    # Override ALL database URL variables for this process so backend/.env is completely shadowed.
    $env:DATABASE_URL = $env:TEST_DATABASE_URL
    $env:MIGRATION_DATABASE_URL = $env:TEST_DATABASE_URL

    Set-Location "d:\TechHub\backend"
    $py = if (Test-Path ".venv\Scripts\python.exe") { ".venv\Scripts\python.exe" } else { "python" }

    Write-Host "=== 1. VERIFY CONNECTED HOST, PORT, DB, ROLE & PG 17 VERSION (NO SECRETS) ==="
    $checkPy = @'
import asyncio
import ipaddress
import os
from sqlalchemy import text
from sqlalchemy.ext.asyncio import create_async_engine
from app.core.db_url import mask_database_url, resolve_migration_database_url

raw = os.environ["TEST_DATABASE_URL"]
resolved = resolve_migration_database_url(
    database_url=os.environ["DATABASE_URL"],
    migration_database_url=os.environ["MIGRATION_DATABASE_URL"],
    x_db_url=raw,
)
print("MASKED_TARGET=", mask_database_url(resolved))

async def main():
    url = raw.replace("postgresql://", "postgresql+asyncpg://", 1)
    eng = create_async_engine(url)
    async with eng.connect() as conn:
        row = (await conn.execute(text(
            "SELECT current_database(), current_user, inet_server_addr()::text, "
            "inet_server_port(), current_setting('server_version_num')::int, version()"
        ))).one()
        print("CONNECTED_DB=", row[0])
        print("CONNECTED_ROLE=", row[1])
        print("SERVER_ADDR=", row[2])
        print("SERVER_PORT=", row[3])
        print("SERVER_VERSION_NUM=", row[4])
        print("PG_VERSION=", row[5])
        assert row[0] == "techhub_m34_test", f"Unexpected DB: {row[0]}"
        assert row[1] == "techhub_test_role", f"Unexpected role: {row[1]}"
        server_ip = ipaddress.ip_interface(str(row[2])).ip
        assert server_ip == ipaddress.ip_address("127.0.0.1"), (
            f"Unexpected server address: {server_ip}"
        )
        assert row[3] == 5432, f"Unexpected port: {row[3]}"
        assert 170000 <= row[4] < 180000, f"Expected PostgreSQL 17, got version_num={row[4]}"
    await eng.dispose()

asyncio.run(main())
'@
    $checkPy | & $py -
    if ($LASTEXITCODE -ne 0) {
        throw "Python database configuration validation failed (exit code $LASTEXITCODE)."
    }

    Write-Host "=== 2. ALEMBIC UPGRADE HEAD (EXPLICIT -x db_url) ==="
    & $py -m alembic -x "db_url=$env:TEST_DATABASE_URL" upgrade head
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Write-Host "=== 3. ALEMBIC DOWNGRADE 0010 -> RE-UPGRADE HEAD ==="
    & $py -m alembic -x "db_url=$env:TEST_DATABASE_URL" downgrade 0010_unified_credit_wallet
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    & $py -m alembic -x "db_url=$env:TEST_DATABASE_URL" upgrade head
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Write-Host "=== 4. POSTGRESQL CONCURRENCY TESTS (FAIL IF ANY SKIPPED) ==="
    $pgOut = & $py -m pytest tests/test_postgres_wallet_concurrency.py -v 2>&1
    $pgExit = $LASTEXITCODE
    $pgOut | ForEach-Object { Write-Host $_ }
    if ($pgExit -ne 0) { exit $pgExit }
    if ($pgOut -match "skipped") {
        Write-Error "ABORT: One or more required PostgreSQL tests were skipped!"
        exit 1
    }

    Write-Host "=== 5. FULL BACKEND PYTEST SUITE ==="
    & $py -m pytest -q
    exit $LASTEXITCODE
} finally {
    $env:DATABASE_URL = $prevDbUrl
    $env:MIGRATION_DATABASE_URL = $prevMigUrl
    $env:TEST_DATABASE_URL = $prevTestUrl
}
