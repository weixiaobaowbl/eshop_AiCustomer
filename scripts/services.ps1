# EShop service manager: starts services as hidden background processes that
# survive closing the console window. Usage: services.ps1 start|stop
param([ValidateSet('start', 'stop')][string]$Action = 'start')

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$LogDir = Join-Path $Root 'logs'
$PidDir = Join-Path $Root '.pids'
New-Item -ItemType Directory -Force -Path $LogDir, $PidDir | Out-Null

# Probe + Marker identify OUR service, so a foreign process on the same port
# (e.g. another project on 8000) is never mistaken for it or killed.
$Services = @(
    @{ Name = 'backend';  Port = 8000; Dir = 'backend';       Exe = 'python'; Timeout = 30
       Args = '-m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000'
       Probes = @('http://127.0.0.1:8000/openapi.json'); Marker = '/api/auth/login' }
    @{ Name = 'agent';    Port = 8001; Dir = 'backend-agent'; Exe = 'python'; Timeout = 90
       Args = '-m uvicorn app.main:app --reload --host 0.0.0.0 --port 8001'
       Probes = @('http://127.0.0.1:8001/openapi.json'); Marker = '/api/agents/chat' }
    @{ Name = 'frontend'; Port = 5173; Dir = 'frontend';      Exe = 'node';   Timeout = 30
       Args = 'node_modules/vite/bin/vite.js --port 5173 --strictPort'
       Probes = @('http://127.0.0.1:5173/', 'http://[::1]:5173/'); Marker = '@vite/client' }
)

function Get-UrlContent([string]$Url) {
    $client = New-Object System.Net.WebClient
    $client.Proxy = $null
    $client.Encoding = [System.Text.Encoding]::UTF8
    try { return $client.DownloadString($Url) } catch { return $null } finally { $client.Dispose() }
}

function Test-Service($svc) {
    foreach ($url in $svc.Probes) {
        $content = Get-UrlContent $url
        if ($content -and $content.Contains($svc.Marker)) { return $true }
    }
    return $false
}

function Get-PortOwners([int]$Port) {
    Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty OwningProcess -Unique | Where-Object { $_ -ne 0 }
}

function Show-LogTail($svc) {
    foreach ($suffix in @('.err.log', '.log')) {
        $file = Join-Path $LogDir ($svc.Name + $suffix)
        if (Test-Path $file) {
            Write-Host "  ---- $file (last 25 lines) ----" -ForegroundColor DarkGray
            Get-Content $file -Tail 25 | ForEach-Object { Write-Host "  $_" }
        }
    }
}

function Start-EShopService($svc) {
    Write-Host "[$($svc.Name)] port $($svc.Port)"
    if (Test-Service $svc) {
        Write-Host '  [OK] already running' -ForegroundColor Green
        return
    }

    $owners = Get-PortOwners $svc.Port
    if ($owners) {
        Write-Host "  [ERROR] port $($svc.Port) is occupied by another process:" -ForegroundColor Red
        foreach ($ownerPid in $owners) {
            $cmd = (Get-CimInstance Win32_Process -Filter "ProcessId=$ownerPid").CommandLine
            Write-Host "          PID=$ownerPid $cmd"
        }
        Write-Host '          Run stop.bat if it is a stale EShop process, otherwise stop that program.'
        exit 1
    }

    $workDir = Join-Path $Root $svc.Dir
    if ($svc.Name -eq 'frontend' -and -not (Test-Path (Join-Path $workDir 'node_modules'))) {
        Write-Host '  Installing frontend dependencies...'
        Push-Location $workDir
        & npm install
        Pop-Location
    }

    $exePath = (Get-Command $svc.Exe).Source
    $proc = Start-Process -FilePath $exePath -ArgumentList $svc.Args -WorkingDirectory $workDir `
        -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput (Join-Path $LogDir "$($svc.Name).log") `
        -RedirectStandardError (Join-Path $LogDir "$($svc.Name).err.log")
    Set-Content -Path (Join-Path $PidDir "$($svc.Name).pid") -Value $proc.Id

    for ($i = 0; $i -lt $svc.Timeout; $i++) {
        Start-Sleep -Seconds 1
        if ($proc.HasExited) { break }
        if (Test-Service $svc) {
            Write-Host "  [OK] started in background (PID $($proc.Id))" -ForegroundColor Green
            return
        }
    }

    Write-Host '  [ERROR] failed to start' -ForegroundColor Red
    Show-LogTail $svc
    exit 1
}

function Stop-EShopService($svc) {
    Write-Host "[$($svc.Name)] port $($svc.Port)"
    $targets = @()

    $pidFile = Join-Path $PidDir "$($svc.Name).pid"
    if (Test-Path $pidFile) {
        $savedPid = [int](Get-Content $pidFile)
        # Guard against PID reuse after reboot: only accept the expected executable.
        $saved = Get-Process -Id $savedPid -ErrorAction SilentlyContinue
        if ($saved -and $saved.ProcessName -eq $svc.Exe) { $targets += $savedPid }
        Remove-Item $pidFile -Force
    }
    if (Test-Service $svc) { $targets += Get-PortOwners $svc.Port }

    $targets = $targets | Select-Object -Unique
    if (-not $targets) {
        Write-Host '  [INFO] not running' -ForegroundColor DarkGray
        return
    }
    foreach ($targetPid in $targets) {
        # Redirect inside cmd: in PowerShell 5.1, native stderr + 'Stop' preference would throw.
        & cmd /c "taskkill /PID $targetPid /T /F >nul 2>&1"
    }
    Write-Host "  [OK] stopped (PID $($targets -join ', '))" -ForegroundColor Green
}

# Child processes inherit these: unbuffered UTF-8 output makes logs readable in real time.
$env:PYTHONUNBUFFERED = '1'
$env:PYTHONIOENCODING = 'utf-8'

if ($Action -eq 'start') {
    if (-not (Test-Path (Join-Path $Root 'backend\.env'))) {
        Write-Host '[ERROR] backend\.env not found. Run: copy backend\.env.example backend\.env' -ForegroundColor Red
        exit 1
    }
    foreach ($svc in $Services) { Start-EShopService $svc }
    Write-Host ''
    Write-Host 'All services are running in background. You can close this window safely.' -ForegroundColor Cyan
    Write-Host '  Frontend : http://localhost:5173'
    Write-Host '  Backend  : http://localhost:8000/docs'
    Write-Host '  Agent    : http://localhost:8001/docs'
    Write-Host "  Logs     : $LogDir"
    Write-Host '  Stop     : stop.bat'
} else {
    foreach ($svc in $Services) { Stop-EShopService $svc }
}
