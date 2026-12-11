<#
.SYNOPSIS
    Starts Unified SiteWise on port 8090; -Mobile also builds and launches Flutter.
.DESCRIPTION
    FastAPI serves the existing compiled Jaspr web frontend and REST API.
    Web-only mode runs FastAPI in the foreground, as before.
    Mobile mode requires an authorized Android device, synchronizes the local
    generated mobile configuration, runs flutter pub get, installs adb reverse,
    starts FastAPI, waits for /health, and runs Flutter in the foreground.
    Backend logs for mobile runs are saved in a unique temporary directory.
    No schema, data, authentication policies or application source are changed.
.PARAMETER DeviceId
    Android adb serial. Required when multiple authorized devices are attached.
.PARAMETER SkipPubGet
    Skip the explicit flutter pub get step in mobile mode (flutter run --no-pub).
    Use only if dependencies have already been resolved.
.PARAMETER HealthTimeoutSeconds
    Maximum time to wait for the backend health endpoint in mobile mode.
.EXAMPLE
    .\run-sitewise.ps1
.EXAMPLE
    .\run-sitewise.ps1 -Port 8090 -Mobile
.EXAMPLE
    .\run-sitewise.ps1 -Port 8090 -Mobile -DeviceId emulator-5554
.EXAMPLE
    .\run-sitewise.ps1 -AllowLan
.EXAMPLE
    .\run-sitewise.ps1 -CheckOnly
#>
#Requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateRange(1,65535)][int]$Port = 8090,
    [string]$BindHost = '127.0.0.1',
    [switch]$Mobile,
    [switch]$AllowLan,
    [switch]$CheckOnly,
    [ValidatePattern('^[A-Za-z0-9_.:\-]+$')][string]$DeviceId,
    [switch]$SkipPubGet,
    [ValidateRange(5,600)][int]$HealthTimeoutSeconds = 90
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$root = $PSScriptRoot
$backendDir = Join-Path $root 'backend'
$mobileDir = Join-Path $root 'fyp_mobile_app'
$distDir = Join-Path $root 'fyp_jaspr_web\build\jaspr'
$pythonExe = Join-Path $backendDir '.venv\Scripts\python.exe'
$authConfigGenerator = Join-Path $root 'fyp_jaspr_web\tool\gen_auth_config.js'
$mobileConfigGenerator = Join-Path $mobileDir 'tool\ensure_sitewise_dev_config.js'
$mobileConfigFile = Join-Path $mobileDir 'assets\config\sitewise_dev.json'
$normalStops = @(0, 130, -1073741510, 3221225786)

function Stop-WithError([string]$Message) { throw $Message }

# Windows PowerShell 5.1 can promote redirected native stderr to errors.
# Keep the preference local to the invocation and preserve the exit code.
function Invoke-NativeCapture {
    param([string]$FilePath, [string[]]$Arguments)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $lines = @(& $FilePath @Arguments 2>&1 | ForEach-Object { [string]$_ })
        $code = $LASTEXITCODE
        return [pscustomobject]@{ ExitCode = [int]$code; Lines = $lines }
    } finally { $ErrorActionPreference = $previous }
}

Write-Host 'Unified SiteWise launcher' -ForegroundColor Cyan
if ($AllowLan -and $BindHost -eq '127.0.0.1') { $BindHost = '0.0.0.0' }
if ($Mobile -and $BindHost -notin @('127.0.0.1','0.0.0.0','localhost','::','::1')) {
    Stop-WithError 'Mobile adb-reverse mode requires a loopback or wildcard backend bind.'
}
# Android forwards to the PC's IPv4 loopback. Avoid IPv6-only mobile binds.
if ($Mobile -and $BindHost -in @('localhost','::','::1')) {
    Stop-WithError 'For -Mobile use -BindHost 127.0.0.1 (default) or -AllowLan.'
}
if (-not (Test-Path -LiteralPath $pythonExe -PathType Leaf)) {
    Write-Host 'Create the backend environment first with .\install-sitewise.ps1.'
    Stop-WithError "Backend virtual environment missing: $pythonExe"
}
$nodeCommand = Get-Command node -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $nodeCommand) { Stop-WithError 'Node.js is required for public app configuration.' }
if (-not (Test-Path -LiteralPath (Join-Path $backendDir '.env') -PathType Leaf)) {
    Stop-WithError 'backend/.env is missing. Copy backend/.env.example and provision the required values.'
}
foreach ($generator in @($authConfigGenerator, $mobileConfigGenerator)) {
    if (-not (Test-Path -LiteralPath $generator -PathType Leaf)) { Stop-WithError "Missing configuration generator: $generator" }
    $result = Invoke-NativeCapture -FilePath $nodeCommand.Source -Arguments @($generator)
    $result.Lines | ForEach-Object { Write-Host $_ }
    if ($result.ExitCode -ne 0) { Stop-WithError "Configuration generator failed: $generator (exit $($result.ExitCode))" }
}
if (-not (Test-Path -LiteralPath (Join-Path $distDir 'index.html') -PathType Leaf)) {
    Write-Host 'Build the web frontend first: cd fyp_jaspr_web; dart run jaspr_cli:jaspr build'
    Stop-WithError "Compiled frontend not found: $distDir\index.html"
}
$spatialManifest = Join-Path $root 'data\spatial\data_manifest.csv'
if (-not (Test-Path -LiteralPath $spatialManifest)) {
    Write-Host 'WARNING: data/spatial/data_manifest.csv is absent. See docs/DATABASE_SETUP.md for the database installation procedure.' -ForegroundColor Yellow
}
$probe = Invoke-NativeCapture -FilePath $pythonExe -Arguments @('-c','import sitewise.main')
$probe.Lines | ForEach-Object { Write-Host "  $_" -ForegroundColor DarkGray }
if ($probe.ExitCode -ne 0) {
    Write-Host 'Repair the environment with .\install-sitewise.ps1 or pip install -e backend.'
    Stop-WithError 'The backend package cannot be imported by the virtual environment.'
}
# A Windows venv python.exe can be a redirector that starts the base Python
# executable as a child. The listening PID can therefore be a descendant.
function Test-LauncherProcessTree {
    param([int]$CandidatePid, [int]$RootPid)
    $seen = @{}
    while ($CandidatePid -gt 0 -and -not $seen.ContainsKey($CandidatePid)) {
        if ($CandidatePid -eq $RootPid) { return $true }
        $seen[$CandidatePid] = $true
        $processInfo = Get-CimInstance -ClassName Win32_Process -Filter "ProcessId = $CandidatePid" -ErrorAction SilentlyContinue
        if (-not $processInfo) { return $false }
        $CandidatePid = [int]$processInfo.ParentProcessId
    }
    return $false
}

function Assert-PortFree {
    $blocking = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue |
        Where-Object { $_.State -in 'Listen','Bound' }
    if ($blocking) {
        $holder = $blocking | Select-Object -First 1
        $holderName = try { (Get-Process -Id $holder.OwningProcess -ErrorAction Stop).ProcessName } catch { 'unknown' }
        Stop-WithError "Port $Port is held by $holderName (PID $($holder.OwningProcess)). Stop the existing server yourself or choose a different port."
    }
}
Assert-PortFree
if ($CheckOnly) {
    Write-Host 'Check-only: backend import, public configuration, compiled frontend and port checks passed.' -ForegroundColor Green
    Write-Host 'No server was started and no Android forwarding rule was changed.'
    exit 0
}

# Locate Android platform-tools without requiring adb to be on PATH.
$adbExe = $null
$adbCommand = Get-Command adb -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($adbCommand) { $adbExe = $adbCommand.Source }
if (-not $adbExe) {
    $sdkRoots = @($env:ANDROID_SDK_ROOT, $env:ANDROID_HOME)
    if ($env:LOCALAPPDATA) { $sdkRoots += (Join-Path $env:LOCALAPPDATA 'Android\Sdk') }
    foreach ($sdkRoot in $sdkRoots) {
        if (-not $sdkRoot) { continue }
        $candidate = Join-Path $sdkRoot 'platform-tools\adb.exe'
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { $adbExe = $candidate; break }
    }
}
$flutterExe = $null
$selectedDevice = $null
$reverseInstalled = $false
$reverseReady = $false
$server = $null
$logDir = $null
$exitCode = 0

try {
    if ($Mobile) {
        $flutterCommand = Get-Command flutter -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $flutterCommand) { Stop-WithError 'Flutter is not on PATH. Add the required Flutter SDK bin directory and retry.' }
        $flutterExe = $flutterCommand.Source
        if (-not $adbExe) { Stop-WithError 'Android adb not found. Install Android SDK platform-tools or add adb to PATH.' }
        if (-not (Test-Path -LiteralPath (Join-Path $mobileDir 'pubspec.yaml') -PathType Leaf)) { Stop-WithError 'Flutter mobile project is missing.' }
        $flutterVersion = Invoke-NativeCapture -FilePath $flutterExe -Arguments @('--version')
        $flutterVersion.Lines | ForEach-Object { Write-Host $_ }
        if ($flutterVersion.ExitCode -ne 0) { Stop-WithError 'Flutter SDK could not start.' }
    }

    if ($adbExe) {
        $deviceProbe = Invoke-NativeCapture -FilePath $adbExe -Arguments @('devices')
        if ($deviceProbe.ExitCode -ne 0 -and $Mobile) { Stop-WithError 'adb devices failed.' }
        $ready = @($deviceProbe.Lines | ForEach-Object {
            if ($_ -match '^([A-Za-z0-9_.:\-]+)\s+device\s*$') { $Matches[1] }
        })
        if ($DeviceId) {
            if ($ready -notcontains $DeviceId) { Stop-WithError "Device $DeviceId is not authorized or connected." }
            $selectedDevice = $DeviceId
        } elseif ($ready.Count -eq 1) {
            $selectedDevice = $ready[0]
        } elseif ($Mobile -and $ready.Count -gt 1) {
            Write-Host ('Authorized devices: ' + ($ready -join ', '))
            Stop-WithError 'Multiple Android devices detected. Run again with -DeviceId <serial>.'
        } elseif ($Mobile) {
            $deviceProbe.Lines | ForEach-Object { Write-Host $_ }
            Stop-WithError 'No authorized Android device. Start an emulator or connect and authorize your USB device first.'
        } elseif ($ready.Count -gt 1) {
            Write-Host 'Multiple Android devices attached; optional web-mode adb forwarding skipped.' -ForegroundColor Yellow
        }
    }

    if ($Mobile) {
        # The app reads its asset before Dart define fallbacks. Update ONLY the
        # three local networking settings; preserve public authentication keys.
        $origin = 'http://127.0.0.1:{0}' -f $Port
        $config = Get-Content -LiteralPath $mobileConfigFile -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($null -eq $config -or $config -isnot [pscustomobject]) { Stop-WithError 'Generated mobile configuration must be a JSON object.' }
        $config | Add-Member -NotePropertyName API_HOST_MODE -NotePropertyValue 'adb-reverse' -Force
        $config | Add-Member -NotePropertyName API_BASE_URL -NotePropertyValue $origin -Force
        $config | Add-Member -NotePropertyName WEB_BASE_URL -NotePropertyValue $origin -Force
        $json = $config | ConvertTo-Json -Depth 20
        [System.IO.File]::WriteAllText($mobileConfigFile, $json + [Environment]::NewLine, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "Mobile: $selectedDevice -> $origin (adb reverse)" -ForegroundColor Cyan
        if (-not $SkipPubGet) {
            Write-Host 'Resolving Flutter dependencies ...' -ForegroundColor Cyan
            Push-Location $mobileDir
            $previous = $ErrorActionPreference
            $ErrorActionPreference = 'Continue'
            try { & $flutterExe pub get; $pubCode = $LASTEXITCODE }
            finally { $ErrorActionPreference = $previous; Pop-Location }
            if ($pubCode -ne 0) { Stop-WithError "flutter pub get failed (exit $pubCode)." }
        } else { Write-Host 'Skipping explicit Flutter dependency resolution as requested.' }
    }

    if ($selectedDevice) {
        $portArg = "tcp:$Port"
        $existing = Invoke-NativeCapture -FilePath $adbExe -Arguments @('-s',$selectedDevice,'reverse','--list')
        $rule = @($existing.Lines | Where-Object { $_ -match ('(?:^|\s)' + [regex]::Escape($portArg) + '\s+\S+\s*$') })
        if ($existing.ExitCode -eq 0 -and $rule.Count -gt 0) {
            if ($rule.Count -eq 1 -and $rule[0] -match ('(?:^|\s)' + [regex]::Escape($portArg) + '\s+' + [regex]::Escape($portArg) + '\s*$')) {
                $reverseReady = $true
                Write-Host "Reusing existing adb reverse $portArg (will not remove it)." -ForegroundColor Green
            } else {
                if ($Mobile) { Stop-WithError "An existing adb reverse mapping uses $portArg differently. Resolve it manually." }
                Write-Host 'Existing adb reverse mapping conflicts; leaving it unchanged.' -ForegroundColor Yellow
            }
        } elseif ($existing.ExitCode -eq 0) {
            $reverse = Invoke-NativeCapture -FilePath $adbExe -Arguments @('-s',$selectedDevice,'reverse','--no-rebind',$portArg,$portArg)
            $reverse.Lines | ForEach-Object { Write-Host "  adb: $_" }
            if ($reverse.ExitCode -eq 0) { $reverseInstalled = $true; $reverseReady = $true }
            elseif ($Mobile) { Stop-WithError "adb reverse failed for $selectedDevice." }
            else { Write-Host 'Optional adb reverse failed.' -ForegroundColor Yellow }
        } elseif ($Mobile) { Stop-WithError 'Could not inspect adb reverse rules.' }
        else { Write-Host 'Optional adb reverse inspection failed.' -ForegroundColor Yellow }
    }
    if ($Mobile -and -not $reverseReady) { Stop-WithError 'Mobile mode requires a verified adb reverse rule.' }

    # The API resolves backend/.env from its working directory.
    $env:PYTHONPATH = Join-Path $backendDir 'src'
    $env:PYTHONUTF8 = '1'
    $env:NO_PROXY = 'localhost,127.0.0.1,::1'
    $env:no_proxy = $env:NO_PROXY
    Assert-PortFree
    Write-Host "Starting SiteWise: http://localhost:$Port (bind $BindHost)" -ForegroundColor Cyan
    Write-Host 'API docs: /docs  Health: /health'
    if ($BindHost -eq '0.0.0.0') {
        Write-Host 'WARNING: LAN binding exposes the API to reachable networks; review Windows Firewall.' -ForegroundColor Yellow
        Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
            Where-Object { $_.IPAddress -ne '127.0.0.1' } |
            ForEach-Object { Write-Host ('  LAN: http://{0}:{1}' -f $_.IPAddress,$Port) }
    }

    if (-not $Mobile) {
        Write-Host 'Web-only mode. Press Ctrl+C to stop.' -ForegroundColor DarkGray
        Push-Location $backendDir
        try {
            # Retain the original foreground web-only startup and live logs.
            & cmd.exe /c "`"$pythonExe`" -m uvicorn sitewise.main:app --host $BindHost --port $Port 2>&1"
            $exitCode = $LASTEXITCODE
        } finally { Pop-Location }
    } else {
        # Start only one backend, track the exact process we own, and keep its
        # output separate from interactive Flutter logs. Start the venv executable
        # directly; the health check allows its Windows redirector child.
        $logDir = Join-Path ([System.IO.Path]::GetTempPath()) ('sitewise-run-' + [guid]::NewGuid().ToString('N'))
        [void](New-Item -ItemType Directory -Path $logDir)
        $stdoutLog = Join-Path $logDir 'backend.stdout.log'
        $stderrLog = Join-Path $logDir 'backend.stderr.log'
        $server = Start-Process -FilePath $pythonExe -ArgumentList @('-m','uvicorn','sitewise.main:app','--host',$BindHost,'--port',([string]$Port)) `
            -WorkingDirectory $backendDir -RedirectStandardOutput $stdoutLog -RedirectStandardError $stderrLog -WindowStyle Hidden -PassThru
        Write-Host "Backend PID: $($server.Id)" -ForegroundColor DarkGray
        Write-Host "Backend logs: $logDir" -ForegroundColor DarkGray
        Write-Host "Waiting for backend /health (up to $HealthTimeoutSeconds seconds) ..."
        $deadline = [DateTime]::UtcNow.AddSeconds($HealthTimeoutSeconds)
        $healthy = $false
        while ([DateTime]::UtcNow -lt $deadline) {
            $server.Refresh()
            if ($server.HasExited) { Stop-WithError "Backend exited before health check (exit $($server.ExitCode))." }
            try {
                $response = Invoke-WebRequest -Uri "http://127.0.0.1:$Port/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
                if ($response.StatusCode -eq 200) {
                    # A different process could have won the port race. Do not
                    # treat that unrelated server as our successful startup.
                    $listener = @(Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
                        Where-Object { Test-LauncherProcessTree -CandidatePid $_.OwningProcess -RootPid $server.Id })
                    if ($listener.Count -gt 0) { $healthy = $true; break }
                }
            } catch { }
            Start-Sleep -Milliseconds 500
        }
        if (-not $healthy) { Stop-WithError 'Backend did not become healthy. Inspect the backend logs.' }
        Write-Host 'Backend health verified. Building, installing and launching Flutter ...' -ForegroundColor Green
        Write-Host 'Flutter controls: r = hot reload, R = hot restart, q = quit. The launcher stops its backend when Flutter exits.'
        Push-Location $mobileDir
        $previous = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            # Foreground flutter run keeps hot reload and keyboard controls.
            # pub get was either completed above or deliberately skipped.
            & $flutterExe run -d $selectedDevice --no-pub
            $exitCode = $LASTEXITCODE
        } finally { $ErrorActionPreference = $previous; Pop-Location }
    }
    if ($normalStops -notcontains $exitCode) { Write-Host "ERROR: application exited with code $exitCode." -ForegroundColor Red }
} catch {
    $exitCode = 1
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    if ($logDir) {
        Write-Host "Backend logs: $logDir" -ForegroundColor Yellow
        $errorLog = Join-Path $logDir 'backend.stderr.log'
        if (Test-Path -LiteralPath $errorLog) { Get-Content -LiteralPath $errorLog -Tail 25 | ForEach-Object { Write-Host $_ } }
    }
} finally {
    if ($null -ne $server) {
        try {
            $server.Refresh()
            if (-not $server.HasExited) {
                # Stop only the launcher-owned process tree, including the
                # Windows venv redirector's child. Do not stop other servers.
                $taskkill = Join-Path $env:SystemRoot 'System32\taskkill.exe'
                $stopped = Invoke-NativeCapture -FilePath $taskkill -Arguments @('/PID',([string]$server.Id),'/T','/F')
                if (-not $server.WaitForExit(5000)) {
                    Write-Host 'WARNING: backend process did not exit; check the reported PID.' -ForegroundColor Yellow
                } elseif ($stopped.ExitCode -ne 0) {
                    Write-Host 'WARNING: taskkill reported an error; verify that no launcher-owned child remains.' -ForegroundColor Yellow
                }
            }
        } catch { Write-Host "WARNING: backend cleanup failed: $($_.Exception.Message)" -ForegroundColor Yellow }
        finally { $server.Dispose() }
    }
    if ($reverseInstalled -and $adbExe -and $selectedDevice) {
        try {
            $remove = Invoke-NativeCapture -FilePath $adbExe -Arguments @('-s',$selectedDevice,'reverse','--remove',"tcp:$Port")
            if ($remove.ExitCode -ne 0) { Write-Host 'WARNING: adb reverse cleanup failed; device may have disconnected.' -ForegroundColor Yellow }
        } catch { Write-Host 'WARNING: adb reverse cleanup failed.' -ForegroundColor Yellow }
    }
    if ($logDir) { Write-Host "Backend logs retained: $logDir" -ForegroundColor DarkGray }
}
if ($normalStops -contains $exitCode) { exit 0 }
exit $exitCode
