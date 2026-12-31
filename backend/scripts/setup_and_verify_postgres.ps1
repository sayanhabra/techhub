# Automates isolated local PostgreSQL 17 test setup and executes verify_local_pg_m34.ps1.
# - Connects exclusively to 127.0.0.1:5432 and database 'techhub_m34_test'.
# - Never modifies backend/.env, never touches Neon, never drops/recreates existing DBs.
# - Never prints passwords or credential-bearing URLs.
# - Restores temporary process environment variables on exit.
$ErrorActionPreference = "Stop"

function Read-PlainFromSecureString {
    param([Parameter(Mandatory = $true)][System.Security.SecureString]$SecureValue)
    $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureValue)
    try {
        return [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    } finally {
        [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
}

function Invoke-PgScalar {
    param(
        [Parameter(Mandatory = $true)][string]$PsqlPath,
        [Parameter(Mandatory = $true)][string]$HostName,
        [Parameter(Mandatory = $true)][int]$Port,
        [Parameter(Mandatory = $true)][string]$User,
        [Parameter(Mandatory = $true)][string]$Database,
        [Parameter(Mandatory = $true)][string]$Query
    )
    $raw = & $PsqlPath -X -w -h $HostName -p $Port -U $User -d $Database `
        -v ON_ERROR_STOP=1 -At -c $Query 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "PostgreSQL query failed (exit code $LASTEXITCODE)."
    }
    if ($null -eq $raw) {
        return ""
    }
    return ([string]::Join("", @($raw))).Trim()
}

$pgBin = "C:\Program Files\PostgreSQL\17\bin"
$psql = Join-Path $pgBin "psql.exe"
$pgHost = "127.0.0.1"
$pgPort = 5432
$adminUser = "postgres"
$testRole = "techhub_test_role"
$testDb = "techhub_m34_test"
$verifyScript = Join-Path $PSScriptRoot "verify_local_pg_m34.ps1"

$prevPgPass = $env:PGPASSWORD
$prevDbUrl = $env:DATABASE_URL
$prevMigUrl = $env:MIGRATION_DATABASE_URL
$prevTestUrl = $env:TEST_DATABASE_URL
$adminPass = $null
$rolePass = $null

try {
    Write-Host "=== 1. CHECK POSTGRESQL 17 INSTALLATION & SERVICE ==="
    if (-not (Test-Path $psql)) {
        Write-Error "ABORT: PostgreSQL 17 psql.exe not found at '$psql'."
        exit 1
    }
    $svc = Get-Service -Name "postgresql-x64-17" -ErrorAction SilentlyContinue
    if (-not $svc -or $svc.Status -ne "Running") {
        Write-Error "ABORT: Windows service 'postgresql-x64-17' is not running."
        exit 1
    }
    if (-not (Test-Path $verifyScript)) {
        Write-Error "ABORT: Required verification script not found: '$verifyScript'."
        exit 1
    }
    Write-Host "PostgreSQL 17 binary and running service confirmed."

    Write-Host "=== 2. LOCAL ADMIN AUTHENTICATION ($pgHost`:$pgPort) ==="
    $secAdmin = Read-Host "Local PostgreSQL '$adminUser' password (input hidden)" -AsSecureString
    $adminPass = Read-PlainFromSecureString -SecureValue $secAdmin
    $env:PGPASSWORD = $adminPass

    $verText = ""
    try {
        $verText = Invoke-PgScalar -PsqlPath $psql -HostName $pgHost -Port $pgPort `
            -User $adminUser -Database "postgres" -Query "SHOW server_version_num;"
    } catch {
        Write-Error "ABORT: Authentication to local PostgreSQL failed."
        exit 1
    }
    if ([string]::IsNullOrWhiteSpace($verText)) {
        Write-Error "ABORT: Could not read PostgreSQL server_version_num."
        exit 1
    }
    $verNum = [int]$verText
    if ($verNum -lt 170000 -or $verNum -ge 180000) {
        Write-Error "ABORT: Expected PostgreSQL 17 on $pgHost`:$pgPort (got server_version_num=$verNum)."
        exit 1
    }
    Write-Host "Authenticated to local PostgreSQL 17 (server_version_num=$verNum)."

    Write-Host "=== 3. VERIFY / CREATE ROLE '$testRole' ==="
    $roleExists = Invoke-PgScalar -PsqlPath $psql -HostName $pgHost -Port $pgPort `
        -User $adminUser -Database "postgres" `
        -Query "SELECT EXISTS(SELECT 1 FROM pg_roles WHERE rolname = '$testRole');"

    if ($roleExists -eq "t") {
        Write-Host "Role '$testRole' already exists (preserved)."
        $canLogin = Invoke-PgScalar -PsqlPath $psql -HostName $pgHost -Port $pgPort `
            -User $adminUser -Database "postgres" `
            -Query "SELECT COALESCE((SELECT rolcanlogin::text FROM pg_roles WHERE rolname = '$testRole'), 'false');"
        if ($canLogin -ne "true") {
            Write-Error "ABORT: Existing role '$testRole' does not have LOGIN privilege."
            exit 1
        }
        $secRole = Read-Host "Existing password for '$testRole' (input hidden)" -AsSecureString
        $rolePass = Read-PlainFromSecureString -SecureValue $secRole
    } else {
        Write-Host "Role does not exist. Creating disposable test role..."
        $secRole = Read-Host "Choose a local password for new role '$testRole' (input hidden)" -AsSecureString
        $rolePass = Read-PlainFromSecureString -SecureValue $secRole
        if ([string]::IsNullOrEmpty($rolePass)) {
            Write-Error "ABORT: Role password cannot be empty."
            exit 1
        }
        $sqlPass = $rolePass.Replace("'", "''")
        $createRoleSql = "CREATE ROLE $testRole LOGIN PASSWORD '$sqlPass';"
        $createRoleSql | & $psql -X -w -h $pgHost -p $pgPort -U $adminUser -d postgres `
            -v ON_ERROR_STOP=1 -q | Out-Null
        $createRoleSql = $null
        $sqlPass = $null
        if ($LASTEXITCODE -ne 0) {
            Write-Error "ABORT: Failed to create role '$testRole'."
            exit 1
        }
        Write-Host "Role created successfully."
    }

    Write-Host "=== 4. VERIFY / CREATE DISPOSABLE DATABASE '$testDb' ==="
    $dbExists = Invoke-PgScalar -PsqlPath $psql -HostName $pgHost -Port $pgPort `
        -User $adminUser -Database "postgres" `
        -Query "SELECT EXISTS(SELECT 1 FROM pg_database WHERE datname = '$testDb');"

    if ($dbExists -ne "t") {
        Write-Host "Database does not exist. Creating disposable test database..."
        & $psql -X -w -h $pgHost -p $pgPort -U $adminUser -d postgres `
            -v ON_ERROR_STOP=1 -q -c "CREATE DATABASE $testDb OWNER $testRole;" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Error "ABORT: Failed to create database '$testDb'."
            exit 1
        }
        Write-Host "Database created successfully."
    } else {
        $dbOwner = Invoke-PgScalar -PsqlPath $psql -HostName $pgHost -Port $pgPort `
            -User $adminUser -Database "postgres" `
            -Query "SELECT COALESCE((SELECT pg_get_userbyid(datdba) FROM pg_database WHERE datname = '$testDb'), '');"
        Write-Host "Database '$testDb' already exists with owner '$dbOwner' (never dropped/recreated)."
        if ($dbOwner -ne $testRole) {
            Write-Error "ABORT: Database '$testDb' exists but is owned by '$dbOwner' (expected '$testRole')."
            exit 1
        }
    }

    # Verify the test role can actually authenticate to techhub_m34_test before running verification.
    $env:PGPASSWORD = $rolePass
    $adminPass = $null
    $pingDb = ""
    try {
        $pingDb = Invoke-PgScalar -PsqlPath $psql -HostName $pgHost -Port $pgPort `
            -User $testRole -Database $testDb -Query "SELECT current_database();"
    } catch {
        Write-Error "ABORT: Role '$testRole' could not authenticate to '$testDb'."
        exit 1
    }
    if ($pingDb -ne $testDb) {
        Write-Error "ABORT: Expected database '$testDb' (got '$pingDb')."
        exit 1
    }
    Write-Host "Verified role '$testRole' connects cleanly to '$testDb' on $pgHost`:$pgPort."

    # Build URL-encoded connection string for this process only (never printed).
    $encUser = [System.Uri]::EscapeDataString($testRole)
    $encPass = [System.Uri]::EscapeDataString($rolePass)
    $rolePass = $null
    $localUrl = "postgresql+asyncpg://${encUser}:${encPass}@${pgHost}:${pgPort}/${testDb}"
    $encPass = $null

    $env:TEST_DATABASE_URL = $localUrl
    $env:DATABASE_URL = $localUrl
    $env:MIGRATION_DATABASE_URL = $localUrl
    $localUrl = $null

    Write-Host "=== 5. RUN EXISTING VERIFICATION SCRIPT ==="
    & $verifyScript
    $verifyExit = $LASTEXITCODE
    if ($verifyExit -ne 0) {
        Write-Error "Verification script failed with exit code $verifyExit."
        exit $verifyExit
    }
    Write-Host "Local PostgreSQL 17 setup and financial verification PASSED."
    exit 0
} finally {
    $adminPass = $null
    $rolePass = $null
    $env:PGPASSWORD = $prevPgPass
    $env:DATABASE_URL = $prevDbUrl
    $env:MIGRATION_DATABASE_URL = $prevMigUrl
    $env:TEST_DATABASE_URL = $prevTestUrl
}
