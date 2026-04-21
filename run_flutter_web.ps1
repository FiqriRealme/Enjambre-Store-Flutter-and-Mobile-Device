$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendPath = Join-Path $projectRoot 'backend'
$hostName = 'localhost'
$webPort = 5500

function Stop-PortListener {
  param([int]$Port)

  $listeners = Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue
  foreach ($listener in $listeners) {
    try {
      Stop-Process -Id $listener.OwningProcess -Force -ErrorAction Stop
      Write-Host "Menutup proses PID $($listener.OwningProcess) di port $Port." -ForegroundColor DarkYellow
    } catch {
      Write-Host "Tidak bisa menutup PID $($listener.OwningProcess) di port $Port." -ForegroundColor Yellow
    }
  }
}

Write-Host '[1/3] Menjalankan backend (Node.js)...' -ForegroundColor Cyan

$backendCmd = @"
cd '$backendPath'
if (!(Test-Path 'node_modules')) {
  npm install
}
node server.js
"@

Stop-PortListener -Port 5000
Start-Process powershell -ArgumentList '-NoExit', '-Command', $backendCmd | Out-Null
Start-Sleep -Seconds 2

Stop-PortListener -Port $webPort
$url = "http://$hostName`:$webPort"

Write-Host "[2/3] Menjalankan Flutter di Chrome pada $url ..." -ForegroundColor Cyan
Write-Host '[3/3] Tekan r untuk hot reload, q untuk quit.' -ForegroundColor DarkCyan

Set-Location $projectRoot
flutter run -d chrome --web-hostname $hostName --web-port $webPort
