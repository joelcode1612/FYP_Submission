# SiteWise reduced demonstration installation, Windows PowerShell 5.1 / 7.
# Fresh database only. Never drops, overwrites, or resumes a partial database.
[CmdletBinding()]
param(
    [string]$RepositoryRoot = $PSScriptRoot,
    [string]$AdminUser = 'postgres',
    [string]$PsqlPath = 'C:\Program Files\PostgreSQL\18\bin\psql.exe'
)
$PSNativeCommandUseErrorActionPreference = $false
$ErrorActionPreference = 'Stop'
$Database = 'Final_Location_Analysis'
$HostName = '127.0.0.1'
$Port = 5432
$root = (Resolve-Path -LiteralPath $RepositoryRoot).Path
if (-not (Test-Path -LiteralPath $PsqlPath -PathType Leaf)) {
    $cmd = Get-Command psql.exe -ErrorAction SilentlyContinue
    if ($null -eq $cmd) { throw 'PostgreSQL client missing. Install PostgreSQL 18 or pass -PsqlPath.' }
    $PsqlPath = $cmd.Source
}
# Explicit manifest: no accidental SQL scripts, full-package installer or test fixtures.
$files = @(
    'backend/baseline/00_extensions.sql',
    'backend/baseline/01_roles.sql',
    'backend/baseline/02_schemas_types.sql',
    'backend/baseline/02b_functions.sql',
    'backend/baseline/03_tables_core.sql',
    'backend/baseline/04_tables_spatial.sql',
    'backend/baseline/05_constraints_indexes.sql',
    'backend/baseline/06_functions.sql',
    'backend/baseline/07_views_triggers.sql',
    'backend/baseline/08_rls_grants.sql',
    'backend/baseline/09_seed_reference.sql',
    'backend/baseline/10_tracking_heads.sql',
    'backend/baseline/11_verification.sql',
    'backend/baseline/12_M2V3.sql',
    'backend/baseline/13_qg_recovery_acknowledgements.sql',
    'backend/baseline/14_qg_prompt_version_capacity.sql',
    'backend/baseline/14b_cq_publication_targets.sql',
    'data/spatial/install_reduced_spatial.sql',
    'backend/baseline/15_verify_reduced_installation.sql'
)
foreach ($relative in (@('data/spatial/create_reduced_database.sql') + $files)) {
    $path = Join-Path $root $relative
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Required file missing: $relative. No database has been created."
    }
}
if (-not (Test-Path -LiteralPath (Join-Path $root 'backend/src/sitewise/services/qg_recovery_acknowledgement.py') -PathType Leaf)) {
    throw 'Matching recovery backend source is missing. Integrate the agent changes before installing. No database has been created.'
}
$common = @('-X','-w','-h',$HostName,'-p',"$Port",'-U',$AdminUser,'-v','ON_ERROR_STOP=1')
function Read-PgScalar([string]$Db, [string]$Sql) {
    $lines = @(& $PsqlPath @common -d $Db -qAt -c $Sql)
    $exit = $LASTEXITCODE
    if ($exit -ne 0) { throw "PostgreSQL preflight failed (exit $exit)." }
    return (($lines -join "`n").Trim())
}
function Invoke-Pg([string]$Db, [string[]]$ExtraArgs) {
    & $PsqlPath @common -d $Db @ExtraArgs | Out-Host
    $exit = $LASTEXITCODE
    if ($exit -ne 0) { throw "PostgreSQL command failed (exit $exit)." }
}
$previousPassword = $env:PGPASSWORD
$previousEncoding = $env:PGCLIENTENCODING
$previousOutputEncoding = [Console]::OutputEncoding
$securePassword = $null
$ptr = [IntPtr]::Zero
$created = $false
try {
    $env:PGCLIENTENCODING = 'UTF8'
    [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    # Reuse PGPASSWORD if already set; otherwise prompt once.
    if ([string]::IsNullOrEmpty($env:PGPASSWORD)) {
        $securePassword = Read-Host "PostgreSQL password for $AdminUser" -AsSecureString
        $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
        $env:PGPASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
        $ptr = [IntPtr]::Zero
    }
    $version = Read-PgScalar 'postgres' 'SHOW server_version_num;'
    if ([int]$version -lt 180000 -or [int]$version -ge 190000) { throw "Expected PostgreSQL 18 on ${HostName}:$Port; server_version_num=$version." }
    $admin = Read-PgScalar 'postgres' 'SELECT rolsuper FROM pg_roles WHERE rolname = current_user;'
    if ($admin -ne 't') { throw 'Use a local installation administrator (superuser) for the baseline. Do not grant superuser to runtime roles.' }
    $available = Read-PgScalar 'postgres' "SELECT count(*) FROM pg_available_extensions WHERE name IN ('postgis','postgis_raster','postgis_topology','pgrouting','pgcrypto','hstore','fuzzystrmatch');"
    if ($available -ne '7') { throw "Seven extension packages required; found $available. Install missing PostgreSQL 18 extension packages first." }
    $exists = Read-PgScalar 'postgres' "SELECT EXISTS(SELECT 1 FROM pg_database WHERE datname='Final_Location_Analysis');"
    if ($exists -ne 'f') { throw "Database $Database already exists. Nothing will be imported or overwritten. Use a reviewed upgrade procedure for existing databases." }
    Write-Host "Creating $Database on ${HostName}:$Port (reduced demo only)..."
    Invoke-Pg 'postgres' @('-f',(Join-Path $root 'data/spatial/create_reduced_database.sql'))
    $created = $true
    foreach ($relative in $files) {
        Write-Host "Applying $relative ..." -ForegroundColor Cyan
        Invoke-Pg $Database @('-f',(Join-Path $root $relative))
    }
    Write-Host 'Reduced database SQL verification passed.' -ForegroundColor Green
    Write-Host 'Next: configure backend/.env, provision demo identities, run application verification and owner E2E tests.'
} catch {
    if ($created) { Write-Warning "Installation stopped. $Database is retained and may be partially initialized. Do not rerun or delete it blindly." }
    throw
} finally {
    if ($ptr -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
    if ($null -ne $securePassword) { $securePassword.Dispose() }
    $env:PGPASSWORD = $previousPassword
    $env:PGCLIENTENCODING = $previousEncoding
    [Console]::OutputEncoding = $previousOutputEncoding
}
