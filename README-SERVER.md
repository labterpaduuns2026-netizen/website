# Menjalankan UPT Lab Terpadu sebagai Server Lokal

Dokumen ini menjelaskan cara komputer ini menjalankan aplikasi **UPT Lab Terpadu**
dan cara perangkat lain (HP, laptop, PC) mengaksesnya.

## Alamat Akses

| Perangkat | URL |
|---|---|
| **URL utama (HTTPS, tanpa port, statis)** | **https://desktop-thpqaj7.taila8dac2.ts.net/** |
| Komputer server ini | http://localhost:8000 |
| Cadangan di Wi-Fi kantor (IP statis) | http://10.30.0.207:8000 |
| Cadangan IP Tailscale | http://100.74.40.103:8000 |

> **URL utama tidak punya komponen dinamis:** domainnya tetap
> `desktop-thpqaj7.taila8dac2.ts.net`, memakai HTTPS port 443 (tanpa `:8000`),
> dan disediakan gratis oleh Tailscale Serve.
>
> Syarat: perangkat yang membuka URL utama harus sudah install **Tailscale**
> dan login dengan akun tailnet yang sama (`labterpadu.uns2026@`). Aplikasi
> Tailscale gratis untuk Windows, Android, iOS, macOS, dan Linux.
>
> IP LAN `10.30.0.207` juga sudah statis (Manual), jadi bisa dipakai sebagai
> cadangan tanpa Tailscale selama perangkat berada di Wi-Fi yang sama.
>
> Jika komputer dipindah ke jaringan/Wi-Fi lain, jalankan
> `D:\lab-server\set-dhcp-ip.ps1` sebagai Administrator untuk kembali ke DHCP,
> lalu `set-static-ip.ps1` (sesuaikan IP/gateway-nya) untuk jaringan baru.

## URL HTTPS Statis (Tailscale Serve)

URL utama disediakan oleh Tailscale Serve, bukan IP/port dinamis:

- Domain tetap: `desktop-thpqaj7.taila8dac2.ts.net`
- HTTPS port 443 implisit (tanpa `:8000`)
- Gratis, sertifikat otomatis diperbarui
- Hanya bisa dibuka perangkat yang login ke tailnet yang sama

Perintah pengelolaan (jalankan di PowerShell):

```powershell
# Lihat status
& "C:\Program Files\Tailscale\tailscale.exe" serve status

# Aktifkan kembali jika pernah dimatikan
& "C:\Program Files\Tailscale\tailscale.exe" serve --bg 8000

# Matikan URL HTTPS
& "C:\Program Files\Tailscale\tailscale.exe" serve --https=443 off
```

Jika ingin bisa dibuka **tanpa install Tailscale** (publik di internet),
fitur yang dipakai adalah **Tailscale Funnel**. Itu belum diaktifkan karena
aplikasi akan terbuka untuk umum; ganti dulu semua password akun demo.

## Akun Demo

| Role | Email | Password |
|---|---|---|
| Superadmin | superadmin@lab.com | password |
| Admin | admin@lab.com | password |
| Analis | analyst@lab.com | password |
| User | user@lab.com | password |
| Penyelia | penyelia@lab.com | password |
| Manager Teknis | manager@lab.com | password |

**Penting:** ganti password akun demo (terutama superadmin) sebelum dipakai
sungguhan. Akun ini bisa diakses siapa pun yang terjangkau jaringan/Tailscale.

## Cara Menjalankan & Menghentikan

- **Mulai:** klik dua kali `start-lab-terpadu.bat`
  (atau shortcut **Lab Terpadu Server** di Desktop)
- **Stop:** klik dua kali `stop-lab-terpadu.bat`
- Server juga otomatis berjalan saat user Windows login, melalui file
  `Lab Terpadu Server.vbs` di folder Startup.
  Hapus file tersebut jika tidak ingin auto-start.

## Yang Sudah Disiapkan

| Komponen | Lokasi |
|---|---|
| PHP 8.3 portable | `D:\lab-server\php-8.3.37` |
| Composer | `D:\lab-server\composer.phar` |
| Database | `backend\database\database.sqlite` (SQLite, mode WAL) |
| File upload / sertifikat | `backend\storage\app\public` |
| Log server | `D:\lab-server\laravel.out.log` dan `laravel.err.log` |
| Log aplikasi | `backend\storage\logs\laravel.log` |

Frontend sudah di-build ke `backend\public`, jadi aplikasi dan API berjalan
di satu port (8000) tanpa perlu Node.js.

Firewall Windows sudah dibuka untuk TCP port 8000 (rule: **Lab Terpadu 8000**).

## Setelah Mengubah Kode atau `.env`

Konfigurasi Laravel sudah di-cache agar lebih cepat. Jika `.env` diubah,
jalankan dari folder `backend`:

```bat
"D:\lab-server\php-8.3.37\php.exe" artisan config:clear
"D:\lab-server\php-8.3.37\php.exe" artisan config:cache
```

Lalu stop dan start ulang server. Jika hanya mengubah file frontend, build
ulang frontend ke `backend\public` (butuh Node.js) atau minta bantuan.

## Backup

Database dan file upload ada di dua lokasi berikut. Salin keduanya secara
berkala (misalnya harian) ke drive lain:

- `backend\database\database.sqlite`
- `backend\storage\app\public`

Saat menyalin database, sebaiknya server dihentikan dulu agar file konsisten:

```bat
stop-lab-terpadu.bat
copy "backend\database\database.sqlite" "D:\backup\database-2026-12-02.sqlite"
start-lab-terpadu.bat
```

## Catatan Performa

Server memakai `php artisan serve` (PHP built-in server). Ini cukup untuk
pemakaian internal dengan beberapa perangkat, tetapi request diproses
bergantian (satu per satu). Jika nanti dipakai banyak pengguna sekaligus,
opsi peningkatan:

1. Jalankan lewat Docker (`docker compose up -d --build`, sudah tersedia di
   repo) — butuh Docker Desktop/WSL2 dan hak admin.
2. Gunakan XAMPP/Apache atau FrankenPHP sebagai pengganti `artisan serve`.

## Jika Ada Masalah

| Gejala | Solusi |
|---|---|
| Perangkat lain tidak bisa membuka | Pastikan satu jaringan, buka `http://10.30.0.207:8000`, dan cek firewall port 8000 |
| IP berubah sendiri | Pastikan masih `Manual` (statis). Cek dengan `Get-NetIPAddress -InterfaceAlias "Wi-Fi"`; jika perlu jalankan ulang `D:\lab-server\set-static-ip.ps1` sebagai Administrator |
| Halaman error 500 | Cek `backend\storage\logs\laravel.log` |
| Server tidak mau start | Jalankan `stop-lab-terpadu.bat` lalu start lagi; cek port 8000 tidak dipakai aplikasi lain |
| URL HTTPS muncul 502 | Server Laravel sedang mati; jalankan `start-lab-terpadu.bat` |
| URL HTTPS tidak resolve di HP | Pastikan Tailscale di HP aktif dan MagicDNS menyala; atau pakai IP Tailscale `http://100.74.40.103:8000` |
| IP berubah | Lihat lagi output `start-lab-terpadu.bat` atau jalankan `ipconfig` |
| Ingin reset data | Hapus `backend\database\database.sqlite`, lalu jalankan migrasi+seed (data lama hilang) |

Perintah reset data (dari folder `backend`):

```bat
"D:\lab-server\php-8.3.37\php.exe" artisan migrate:fresh --seed --force
```
