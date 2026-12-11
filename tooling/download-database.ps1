<#
.SYNOPSIS
    Downloads and verifies the SiteWise database release assets.

.DESCRIPTION
    Uses the authenticated GitHub CLI (gh) to download the approved database
    release from a private repository directly into data/spatial. It verifies
    every numbered SQL file against data_manifest.csv (size and SHA-256), skips
    files that already match, and exits non-zero when anything is missing or
    corrupted. No token, password or database credential is stored in this file.

    The release must already exist. This script never creates a repository,
    release, duplicate archive or Git object containing SQL records.

.PARAMETER Repository
    Owner/name of the private database repository. Default is the proposed
    repository; access must still be granted by the owner.

.PARAMETER Tag
    Explicit release version. Default: sitewise-database-v1-preview.

.PARAMETER ReserveBytes
    Extra free-space reserve required before downloading missing assets.

.PARAMETER SkipLightweightResources
    Skip the check that the release also carries the lightweight installer
    resources. Those files are normally supplied by the source repository.

.NOTES
    Exit codes
      0  all required assets are present and verified
      1  a required asset is missing, corrupted or inaccessible
      2  insufficient local storage or missing GitHub CLI authentication
#>
#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$Repository = 'joelcode1612/FYP_Submission_Database',
    [string]$Tag = 'sitewise-database-v1-preview',
    [long]$ReserveBytes = 1073741824,
    [switch]$SkipLightweightResources
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$root = Split-Path -Parent $PSScriptRoot
$spatialDir = Join-Path $root 'data\spatial'
$dataDir = Join-Path $spatialDir 'data'
$tempDir = Join-Path $spatialDir '.release-download'
$manifestFinal = Join-Path $spatialDir 'data_manifest.csv'

function Write-Step {
    param([string]$Message, [string]$Colour = 'Gray')
    Write-Host $Message -ForegroundColor $Colour
}

function Invoke-GhCapture {
    param([string[]]$Arguments)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $lines = @(& gh @Arguments 2>&1)
        $code = $LASTEXITCODE
        if ($null -eq $code) { $code = 0 }
        return [pscustomobject]@{ ExitCode = [int]$code; Output = $lines }
    }
    finally {
        $ErrorActionPreference = $previous
    }
}

function Get-Sha256 {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Test-Asset {
    param(
        [string]$Path,
        [long]$ExpectedSize,
        [string]$ExpectedSha
    )
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    if ((Get-Item -LiteralPath $Path).Length -ne $ExpectedSize) { return $false }
    if ([string]::IsNullOrWhiteSpace($ExpectedSha)) { return $true }
    return ((Get-Sha256 -Path $Path) -eq $ExpectedSha.Trim().ToLowerInvariant())
}

Write-Step 'SiteWise database release download' 'White'
Write-Step ('  repository : {0}' -f $Repository) 'DarkGray'
Write-Step ('  release    : {0}' -f $Tag) 'DarkGray'

$ghCommand = Get-Command -Name 'gh' -ErrorAction SilentlyContinue
if ($null -eq $ghCommand) {
    Write-Step 'GitHub CLI (gh) is required but was not found on PATH.' 'Red'
    Write-Step 'Install gh and run "gh auth login" before downloading the database.' 'Yellow'
    exit 1
}

$auth = Invoke-GhCapture -Arguments @('auth', 'status')
if ($auth.ExitCode -ne 0) {
    Write-Step 'GitHub CLI is not authenticated.' 'Red'
    Write-Step 'Run "gh auth login" with access to the approved private database repository.' 'Yellow'
    exit 1
}

if (-not (Test-Path -LiteralPath $spatialDir)) {
    Write-Step ('Missing expected directory: {0}' -f $spatialDir) 'Red'
    exit 1
}
if (-not (Test-Path -LiteralPath $dataDir)) {
    New-Item -ItemType Directory -Path $dataDir -Force | Out-Null
}
if (Test-Path -LiteralPath $tempDir) {
    Remove-Item -LiteralPath $tempDir -Recurse -Force
}
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

try {
    $view = Invoke-GhCapture -Arguments @('release', 'view', $Tag, '--repo', $Repository, '--json', 'assets,tagName')
    if ($view.ExitCode -ne 0) {
        Write-Step ('Release {0} is not accessible in {1}.' -f $Tag, $Repository) 'Red'
        Write-Step 'Confirm the private repository exists and your gh account has read access.' 'Yellow'
        exit 1
    }
    $release = $view.Output -join "`n" | ConvertFrom-Json
    $assetNames = @($release.assets | ForEach-Object { $_.name })
    Write-Step ('Release assets visible: {0}' -f $assetNames.Count) 'DarkGray'

    if (-not ($assetNames -contains 'data_manifest.csv')) {
        Write-Step 'The release does not contain data_manifest.csv.' 'Red'
        exit 1
    }

    $manifestDownload = Invoke-GhCapture -Arguments @(
        'release', 'download', $Tag, '--repo', $Repository,
        '--pattern', 'data_manifest.csv', '--dir', $tempDir, '--clobber'
    )
    if ($manifestDownload.ExitCode -ne 0) {
        Write-Step 'data_manifest.csv could not be downloaded.' 'Red'
        exit 1
    }
    $manifestTemp = Join-Path $tempDir 'data_manifest.csv'
    if (-not (Test-Path -LiteralPath $manifestTemp)) {
        Write-Step 'The manifest download did not produce data_manifest.csv.' 'Red'
        exit 1
    }

    $rows = @(Import-Csv -LiteralPath $manifestTemp)
    $expected = @($rows | Where-Object { $_.sql_file_name -and $_.sql_file_name.Trim() -ne '' })
    if ($expected.Count -eq 0) {
        Write-Step 'The downloaded manifest contains no SQL asset rows.' 'Red'
        exit 1
    }

    $missingFromRelease = @($expected | Where-Object { $assetNames -notcontains $_.sql_file_name.Trim() } | ForEach-Object { $_.sql_file_name.Trim() })
    $lightweight = @('schema.sql', 'install.sql', 'verify_installation.sql', 'README.md')
    if (-not $SkipLightweightResources) {
        $missingFromRelease += @($lightweight | Where-Object { $assetNames -notcontains $_ })
    }
    if ($missingFromRelease.Count -gt 0) {
        Write-Step ('Release is missing {0} required assets, e.g. {1}' -f $missingFromRelease.Count, ($missingFromRelease | Select-Object -First 5 -join ', ')) 'Red'
        exit 1
    }

    $needsDownload = @()
    foreach ($row in $expected) {
        $name = $row.sql_file_name.Trim()
        $size = [long]$row.file_size_bytes
        $sha = $row.file_sha256
        $path = Join-Path $dataDir $name
        if (-not (Test-Asset -Path $path -ExpectedSize $size -ExpectedSha $sha)) {
            $needsDownload += [pscustomobject]@{ Name = $name; Size = $size; Sha = $sha }
        }
    }

    $missingBytes = [long](($needsDownload | Measure-Object -Property Size -Sum).Sum)
    $drive = New-Object System.IO.DriveInfo((Get-Item -LiteralPath $dataDir).Root.Name)
    $freeBytes = [long]$drive.AvailableFreeSpace
    if ($freeBytes -lt ($missingBytes + $ReserveBytes)) {
        Write-Step ('Insufficient storage: free {0} bytes, require {1} bytes plus {2} byte reserve.' -f $freeBytes, $missingBytes, $ReserveBytes) 'Red'
        exit 2
    }

    Write-Step ('SQL assets already verified: {0}' -f ($expected.Count - $needsDownload.Count)) 'Green'
    Write-Step ('SQL assets to download: {0} ({1} bytes)' -f $needsDownload.Count, $missingBytes) 'Yellow'

    $failures = @()
    $index = 0
    foreach ($asset in $needsDownload) {
        $index++
        $target = Join-Path $dataDir $asset.Name
        Write-Step ('[{0}/{1}] {2}' -f $index, $needsDownload.Count, $asset.Name) 'DarkGray'
        $get = Invoke-GhCapture -Arguments @(
            'release', 'download', $Tag, '--repo', $Repository,
            '--pattern', $asset.Name, '--dir', $dataDir, '--clobber'
        )
        if ($get.ExitCode -ne 0 -or -not (Test-Asset -Path $target -ExpectedSize $asset.Size -ExpectedSha $asset.Sha)) {
            $failures += $asset.Name
        }
    }

    if ($failures.Count -gt 0) {
        Write-Step ('Download or verification failed for {0} assets, e.g. {1}' -f $failures.Count, ($failures | Select-Object -First 5 -join ', ')) 'Red'
        exit 1
    }

    Move-Item -LiteralPath $manifestTemp -Destination $manifestFinal -Force
}
finally {
    if (Test-Path -LiteralPath $tempDir) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force
    }
}

Write-Step ('Verified {0} SQL files in {1}' -f $expected.Count, $dataDir) 'Green'
Write-Step 'Database acquisition complete. Do not commit the SQL files to Git.' 'Green'
exit 0
