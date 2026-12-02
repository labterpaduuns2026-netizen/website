# Menjalankan server UPT Lab Terpadu (Laravel) untuk akses banyak perangkat.
$ErrorActionPreference = "Stop"

$Php     = "D:\lab-server\php-8.3.37\php.exe"
$Backend = "D:\website\lab-terpadu-main\lab-terpadu-main\backend"
$OutLog  = "D:\lab-server\laravel.out.log"
$ErrLog  = "D:\lab-server\laravel.err.log"
$Port    = 8000

$listener = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
if (-not $listener) {
    New-Item -ItemType Directory -Force "D:\lab-server" | Out-Null
    Start-Process -FilePath $Php `
        -ArgumentList @("artisan", "serve", "--host=0.0.0.0", "--port=$Port") `
        -WorkingDirectory $Backend `
        -RedirectStandardOutput $OutLog `
        -RedirectStandardError $ErrLog `
        -WindowStyle Hidden | Out-Null
    Start-Sleep -Seconds 3
}

$listener = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
if (-not $listener) {
    Write-Host "GAGAL: server tidak berjalan. Cek $ErrLog" -ForegroundColor Red
    exit 1
}

$lanIp = (Get-NetIPConfiguration |
    Where-Object { $_.IPv4DefaultGateway -ne $null -and $_.InterfaceAlias -notlike "Tailscale*" } |
    ForEach-Object { $_.IPv4Address.IPAddress } |
    Select-Object -First 1)

$tsIp = $null
$tsDns = $null
$tsExe = "C:\Program Files\Tailscale\tailscale.exe"
if (Test-Path $tsExe) {
    $tsIp = (& $tsExe ip -4 2>$null | Select-Object -First 1)
    try {
        $tsDns = ((& $tsExe status --json 2>$null | ConvertFrom-Json).Self.DNSName).TrimEnd(".")
    } catch { $tsDns = $null }
}

Write-Host ""
Write-Host "  UPT Lab Terpadu - server aktif" -ForegroundColor Green
Write-Host "  ------------------------------------------------"
if ($tsDns) { Write-Host "  URL UTAMA    : https://$tsDns" -ForegroundColor Cyan }
Write-Host "  Komputer ini : http://localhost:$Port"
if ($lanIp) { Write-Host "  LAN (statis) : http://${lanIp}:$Port" }
if ($tsIp)  { Write-Host "  Tailscale    : http://${tsIp}:$Port" }
if ($tsDns) { Write-Host "  Tailscale DNS: http://${tsDns}:$Port" }
Write-Host "  ------------------------------------------------"
Write-Host "  Login demo   : superadmin@lab.com / password"
Write-Host "  Stop server  : stop-lab-terpadu.bat"
Write-Host ""
