# Menghentikan server UPT Lab Terpadu (hanya proses artisan serve milik aplikasi ini).
$procs = Get-CimInstance Win32_Process -Filter "Name = 'php.exe'" -ErrorAction SilentlyContinue |
    Where-Object {
        ($_.CommandLine -match 'artisan\s+serve') -or
        (($_.CommandLine -match '[-]S\s+0\.0\.0\.0:8000') -and ($_.CommandLine -match 'lab-terpadu-main'))
    }

if (-not $procs) {
    Write-Host "Server Lab Terpadu tidak sedang berjalan." -ForegroundColor Yellow
    exit 0
}

foreach ($p in $procs) {
    try {
        Stop-Process -Id $p.ProcessId -Force -ErrorAction Stop
        Write-Host "Dihentikan: PID $($p.ProcessId)" -ForegroundColor Green
    } catch {
        Write-Host "Gagal menghentikan PID $($p.ProcessId): $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "Server Lab Terpadu sudah dihentikan." -ForegroundColor Green
