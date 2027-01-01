# ReFood Backend API (Laravel + Sanctum + MySQL 8.0)

Backend REST API untuk modul **Admin Teknis** aplikasi **ReFood** (sesuai `prd_refood.md`).

> **Catatan:** Endpoint autentikasi (`/login`, `/register`, `/logout`) tidak dibuat di modul ini karena dikerjakan oleh anggota tim lain. Pengujian lokal menggunakan Bearer Token Sanctum yang di-generate melalui `php artisan tinker`.

---

## 1. Setup Lokal

### Prasyarat
- PHP >= 8.3
- Composer
- MySQL 8.0+ (mis. melalui Laragon / XAMPP)

### Langkah Instalasi
```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
```

Pastikan konfigurasi MySQL di `backend/.env` sesuai:
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=refood
DB_USERNAME=root
DB_PASSWORD=
```

Buat database `refood` di MySQL, lalu jalankan migration & seeder (atau import `database/refood.sql`):
```bash
php artisan migrate:fresh --seed
php artisan storage:link
```

Jalankan server API lokal:
```bash
php artisan serve --host=0.0.0.0 --port=8000
```

---

## 2. Generate Bearer Token Admin via `php artisan tinker`

Akun default dari `AdminDemoSeeder`:
- **Admin:** `admin@refood.ac.id` / `password123` (role: `admin`)
- **Tenant (Approved):** `kantin.tult@refood.ac.id`, `asramaputra@refood.ac.id`, `kedaikopi@refood.ac.id`, `busri.kantin@refood.ac.id`
- **Tenant (Pending):** `baksomasjaya@refood.ac.id`, `rotibakar@refood.ac.id`
- **Tenant (Rejected):** `cemilankilat@refood.ac.id`
- **Konsumen:** `andi.wijaya@student.ac.id` (dan 3 akun lainnya)

Untuk membuat Bearer Token Admin untuk Postman atau `lib/main_admin_dev.dart`:

```bash
php artisan tinker
```

Lalu jalankan perintah berikut di dalam shell Tinker:
```php
$admin = \App\Models\User::where('email', 'admin@refood.ac.id')->first();
$admin->createToken('admin-postman')->plainTextToken;
```

Salin string token yang muncul (format `1|xxxxxxxxxxxxxxxxxxxx`), lalu gunakan pada header HTTP:
```http
Authorization: Bearer <TOKEN_HASIL_TINKER>
Accept: application/json
```

Untuk menguji penolakan akses (`403 Forbidden`) menggunakan role non-admin, buat token konsumen:
```php
$consumer = \App\Models\User::where('role', 'konsumen')->first();
$consumer->createToken('consumer-test')->plainTextToken;
```

---

## 3. Daftar Endpoint API Admin (`/api/admin/*`)

Seluruh endpoint di bawah ini diproteksi oleh middleware `auth:sanctum` dan `admin` (`EnsureUserIsAdmin`).

| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `GET` | `/api/admin/monitoring/overview` | Statistik ringkasan (`Menu Aktif`, `Stok Makanan`, `Total Pesanan`, `Keberhasilan`, `Jumlah Kantin`), `Status Pesanan Real-time` (`Menunggu`, `Diproses`, `Selesai`, `Dibatalkan`), dan daftar kantin/tenant terhubung dengan ringkasan menu & diskon tertinggi. |
| `GET` | `/api/admin/monitoring/tenants/{tenantId}/foods` | Info detail tenant dan seluruh daftar menu miliknya beserta `harga`, `harga_diskon`, `diskon_persen`, `stok`, `pickup_deadline`, `kategori`, `image_url`, dan `status`. |
| `GET` | `/api/admin/tenants` | Daftar pendaftaran tenant beserta ringkasan jumlah per status. Mendukung query `?status=pending\|approved\|rejected` dan `?search=...`. |
| `GET` | `/api/admin/tenants/{id}` | Detail pendaftaran tenant (`nama_gerai`, `lokasi_tenant`, `no_hp`, nama & email pemilik, `approval_status`). |
| `PATCH` | `/api/admin/tenants/{id}/approve` | Menyetujui pendaftaran tenant (`approval_status = approved`, mengisi `approved_at`). |
| `PATCH` | `/api/admin/tenants/{id}/reject` | Menolak pendaftaran tenant (`approval_status = rejected`). |
| `GET` | `/api/admin/users` | Daftar pengguna (`tenant` & `konsumen`) dengan ringkasan total. Mendukung query `?role=tenant\|konsumen` dan `?search=...`. |

---

## 4. Menjalankan Automated Feature Tests

```bash
php artisan test
```
