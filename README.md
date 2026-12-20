# TCPhone — Toko Ponsel Online (Full-Stack E-Commerce)

**TCPhone Official Store** adalah aplikasi web toko ponsel berbahasa Indonesia dengan arsitektur *full-stack* (React + Vite di frontend serta PHP + MySQL REST API di backend). Aplikasi ini mendukung penelusuran katalog, filter produk, keranjang belanja, *checkout* langsung maupun via keranjang, simulasi pembayaran, riwayat pesanan, serta panel admin untuk mengelola produk, kategori, dan status pesanan.

🔗 **URL Produksi:** https://fptcphone.vercel.app/

---

## Daftar Isi

- [Deskripsi Proyek](#deskripsi-proyek)
- [Fitur Utama](#fitur-utama)
- [Teknologi yang Digunakan](#teknologi-yang-digunakan)
- [Struktur Proyek](#struktur-proyek)
- [Halaman Frontend](#halaman-frontend)
- [Dokumentasi REST API](#dokumentasi-rest-api)
- [Skema Database & ERD](#skema-database--erd)
- [Variabel Lingkungan](#variabel-lingkungan)
- [Menjalankan Secara Lokal](#menjalankan-secara-lokal)
- [Deployment](#deployment)
- [Tim & Repositori](#tim--repositori)

---

## Deskripsi Proyek

**TCPhone** adalah aplikasi web *e-commerce* toko ponsel berbahasa Indonesia yang dibangun sebagai tugas akhir mata kuliah Pemrograman Web. Aplikasi ini dirancang dengan arsitektur *full-stack* terpisah antara **Frontend SPA** (React + Vite + React Router) dan **Backend REST API** (PHP 8.4 + MySQL melalui PDO).

### Tujuan & Alur Utama
- **Bagi Pelanggan:** Memudahkan pencarian dan pemfilteran ponsel berdasarkan merk, warna, kategori, dan rentang harga; melihat spesifikasi teknis serta memilih varian penyimpanan dan warna; mengelola keranjang belanja; melakukan pembelian melalui *checkout* keranjang maupun *beli sekarang*; serta memantau riwayat pesanan.
- **Bagi Admin:** Menyediakan panel terpusat untuk memantau statistik toko, mengelola data produk beserta varian dan spesifikasi JSON, mengelola kategori ponsel, serta memperbarui status pesanan dengan sinkronisasi stok otomatis secara transaksional (`FOR UPDATE`).

### Arsitektur Singkat
- **Frontend (`TCPhone-frontend/`):** Single Page Application berbasis React 19, Vite 8, dan React Router 7 yang berkomunikasi dengan API melalui klien HTTP terpusat (`src/services/api.js`) dan di-deploy ke **Vercel**.
- **Backend (`TCPhone-backend/`):** REST API PHP 8.4 dengan autentikasi JWT (`HS256`, masa berlaku 7 hari) dan *password hashing* `bcrypt`, dibungkus Docker dan di-deploy bersama database **MySQL** di **Railway**.
- **Ketersediaan Katalog:** Frontend memiliki data *fallback* lokal apabila server backend sedang tidak dapat dijangkau.

---

## Fitur Utama

### Pelanggan & Publik
- **Katalog & Pencarian:** Menampilkan daftar ponsel lengkap dengan foto produk (otomatis beralih ke ikon smartphone bila gambar gagal dimuat), pencarian *real-time* dari navbar (merk, tipe, warna, dan kategori di sisi API), serta data *fallback* lokal bila server backend tidak dapat dijangkau.
- **Filter Produk:** Filter berdasarkan **Merk** (`Samsung`, `Apple`, `Xiaomi`, `Oppo`, `Vivo`, `Infinix`), **Warna** (`Biru`, `Hitam`, `Abu-abu`, `Silver`, `Ungu`, `Hijau`), serta **Rentang Harga** minimum dan maksimum.
- **Detail Produk:** Menampilkan deskripsi, kategori, status stok, dan spesifikasi utama (`layar`, `chipset`, `kamera`, `baterai`). Mendukung pemilihan varian **kapasitas penyimpanan** dan **warna** dengan penyesuaian harga otomatis **+Rp 1.500.000** per tingkat kapasitas di atas varian dasar.
- **Keranjang Belanja:** Menyimpan item pilihan di `localStorage` (`tcphone_cart`), menggabungkan varian produk yang sama, serta membatasi jumlah sesuai stok tersedia.
- **Checkout & Beli Sekarang:** Mendukung *checkout* multi-item terpilih dari keranjang (`/checkout`) maupun pembelian langsung satu produk (`/beli-sekarang`). Tersedia pilihan kurir (`JNE Regular (Gratis)`, `J&T Express — Rp 20.000`, `SiCepat BEST — Rp 25.000`) dan metode pembayaran (`Transfer Bank (Virtual Account)`, `QRIS`, `Kartu Kredit / Debit`). Setiap pesanan menghasilkan kode invoice unik dengan format `INV-YYYYMMDD-XXXXXX`.
- **Autentikasi & Riwayat Pesanan:** Registrasi (role otomatis `pembeli`), login berbasis JWT (`Bearer` token), halaman profil, dan riwayat pesanan (`Diproses`, `Dikirim`, `Selesai`, `Dibatalkan`).

### Panel Admin (`/admin`)
- **Ringkasan Statistik:** Total produk HP, total kategori, jumlah produk stok menipis (`<= 5`), total pesanan masuk, dan total pendapatan (mengecualikan pesanan `Dibatalkan`).
- **Kelola Produk & Stok:** Pencarian, tambah, ubah, dan hapus produk beserta kategori, varian `storage`/`colors` (dipisah koma), spesifikasi teknis, harga dasar, stok, dan URL/path gambar dengan pratinjau langsung.
- **Kelola Kategori:** Pencarian, tambah, ubah, dan hapus kategori dengan pembuatan *slug* otomatis bila dikosongkan. Menghapus kategori tidak menghapus produk terkait (`category_id` menjadi `NULL` / Tanpa Kategori).
- **Kelola Pesanan & Sinkronisasi Stok Otomatis:** Memperbarui status pesanan (`Diproses`, `Dikirim`, `Selesai`, `Dibatalkan`). Pengurangan dan pengembalian stok dijalankan secara atomik dalam transaksi database menggunakan penguncian baris (`FOR UPDATE`):
  - Stok divalidasi dan langsung dikurangi saat pesanan dibuat dengan status awal `Diproses`.
  - Stok otomatis dikembalikan jika status diubah ke `Dibatalkan`, dan dikurangi kembali jika diaktifkan lagi dari `Dibatalkan`.

---

## Teknologi yang Digunakan

| Lapisan | Teknologi |
| :--- | :--- |
| **Frontend** | React, Vite, React Router, Tailwind CSS (utility classes), Google Fonts (`Plus Jakarta Sans`, `Spline Sans Mono`), Material Symbols Outlined, Oxlint |
| **Backend** | PHP 8.4 (CLI server via Docker `php:8.4-cli` & `php.ini-production`), MySQL melalui PDO (`pdo_mysql`, `utf8mb4`) |
| **Autentikasi & Keamanan** | JWT `HS256` (masa berlaku bawaan 7 hari), `password_hash` / `password_verify` bcrypt dengan *auto-rehash*, validasi *input* & *prepared statements* PDO, konfigurasi CORS berbasis `ALLOWED_ORIGINS` |
| **Deployment** | Vercel (Frontend SPA) & Railway (Backend Docker + MySQL) |

---

## Struktur Proyek

```text
FP_5025251133_5025251185_TCPhone/
├── TCPhone-backend/
│   ├── config/
│   │   ├── config.php              # Pembacaan env DB, JWT_SECRET, dan CORS
│   │   └── database.php            # Koneksi singleton PDO MySQL
│   ├── controllers/
│   │   ├── AuthController.php      # Register, login, profil (/users/me)
│   │   ├── CategoryController.php  # CRUD kategori & total produk per kategori
│   │   ├── ProductController.php   # CRUD produk, filter & spesifikasi JSON
│   │   └── TransactionController.php # Checkout, bayar, riwayat & stok otomatis
│   ├── database/
│   │   ├── schema.sql              # Skema utama 5 tabel
│   │   ├── seed.sql                # Data contoh awal (akun, kategori, produk, transaksi)
│   │   ├── migration_categories.sql # Migrasi penambahan kategori untuk DB lama
│   │   └── migration_remove_pending_paid.sql # Migrasi hapus status pending/paid untuk DB lama
│   ├── helpers/
│   │   ├── auth.php                # Helper JWT, Bearer token, requireAuth & requireAdmin
│   │   └── response.php            # Format JSON respons sukses/error & parser input
│   ├── public/
│   │   └── index.php               # Entry point, CORS, dan routing REST API
│   ├── router.php                  # Router server built-in PHP
│   ├── Dockerfile                  # Build image PHP 8.4 + pdo_mysql
│   └── .dockerignore
├── TCPhone-frontend/
│   ├── public/
│   │   ├── images/                 # Aset gambar produk katalog awal
│   │   ├── favicon.svg
│   │   └── icons.svg
│   ├── src/
│   │   ├── components/
│   │   │   ├── Navbar.jsx          # Brand, kolom cari, tombol auth & navigasi pil
│   │   │   └── Footer.jsx
│   │   ├── pages/
│   │   │   ├── Home.jsx
│   │   │   ├── DetailProduk.jsx
│   │   │   ├── Keranjang.jsx
│   │   │   ├── Checkout.jsx
│   │   │   ├── BeliSekarang.jsx
│   │   │   ├── Profil.jsx
│   │   │   ├── Riwayat.jsx
│   │   │   └── Admin.jsx
│   │   ├── services/
│   │   │   └── api.js              # Klien HTTP API berbasis VITE_API_URL
│   │   ├── App.jsx                 # Definisi React Router
│   │   ├── index.css
│   │   └── main.jsx
│   ├── vercel.json                 # Konfigurasi routing SPA di Vercel
│   └── .oxlintrc.json
├── docs/                           # Dokumentasi & aset pendukung
├── PROJECT_CONTEXT.md              # Ringkasan konteks teknis proyek
├── endpoint_api.md                 # Catatan awal daftar endpoint
└── list_tabel.md                   # Catatan awal daftar tabel
```

---

## Halaman Frontend

Routing dikelola menggunakan React Router di `TCPhone-frontend/src/App.jsx`:

| Route | Komponen | Deskripsi |
| :--- | :--- | :--- |
| `/` | `Home.jsx` | Katalog produk, banner, pencarian *real-time*, dan filter merk/warna/harga |
| `/produk/:id` | `DetailProduk.jsx` | Detail produk, spesifikasi teknis, pemilihan varian warna & penyimpanan |
| `/keranjang` | `Keranjang.jsx` | Daftar item di keranjang (`localStorage`: `tcphone_cart`) & pilihan item untuk *checkout* |
| `/checkout` | `Checkout.jsx` | Proses *checkout* multi-item dari keranjang, pilih kurir & metode pembayaran |
| `/beli-sekarang` | `BeliSekarang.jsx` | Pembelian langsung satu produk tanpa melalui keranjang |
| `/profil` | `Profil.jsx` | Login, registrasi, informasi akun, dan navigasi ke riwayat/admin |
| `/riwayat` | `Riwayat.jsx` | Daftar riwayat pesanan pengguna berdasarkan status |
| `/admin` | `Admin.jsx` | Panel admin untuk statistik, CRUD produk & kategori, serta manajemen pesanan |

---

## Dokumentasi REST API

Base URL lokal bawaan: `http://localhost:8000` (konfigurasi di frontend melalui `VITE_API_URL`).  
Routing utama berada di `TCPhone-backend/public/index.php`.

### Format Respons & Autentikasi
- **Respons Sukses:**
  ```json
  {
    "status": "success",
    "message": "Pesan deskriptif",
    "data": {}
  }
  ```
  *(Khusus `POST /users/login`, respons mengembalikan `token` dan `user` pada level root tanpa properti `data`.)*
- **Respons Error:**
  ```json
  {
    "status": "error",
    "message": "Pesan error",
    "errors": {}
  }
  ```
  *(Properti `errors` hanya disertakan bila terdapat detail validasi.)*
- **Header Autentikasi:** Untuk endpoint bertanda **Auth** atau **Admin**, sertakan header:
  ```http
  Authorization: Bearer <JWT_TOKEN>
  ```
  Token ditandatangani dengan `HS256` dan berlaku selama 7 hari (`604800` detik).

### Info & Health Check

| Method | Endpoint | Akses | Deskripsi |
| :--- | :--- | :--- | :--- |
| `GET` | `/` | Publik | Informasi layanan API (`service: "TCPhone API"`, `version: "1.1"`) |
| `GET` | `/health` | Publik | Cek kesehatan server dan koneksi MySQL (`SELECT 1`) |

### Autentikasi & Pengguna

| Method | Endpoint | Akses | Deskripsi |
| :--- | :--- | :--- | :--- |
| `POST` | `/users/register` | Publik | Mendaftarkan akun baru (`role` otomatis `pembeli`). Body: `nama`, `username`, `password` (6–72 byte), `alamat` |
| `POST` | `/users/login` | Publik | Autentikasi pengguna dan mengembalikan JWT `token` beserta objek `user`. Body: `username`, `password` |
| `GET` | `/users/me` | Auth | Mengambil profil pengguna yang sedang login berdasarkan JWT |

### Kategori

| Method | Endpoint | Akses | Deskripsi |
| :--- | :--- | :--- | :--- |
| `GET` | `/categories` | Publik | Menampilkan seluruh kategori beserta `total_produk` (alias: `GET /admin/categories`) |
| `GET` | `/categories/{id}` | Publik | Menampilkan detail satu kategori berdasarkan ID |
| `POST` | `/admin/category` | Admin | Menambahkan kategori baru. Body: `nama`, `slug` *(opsional, otomatis dari `nama`)*, `deskripsi` *(opsional)* |
| `PUT` / `PATCH` | `/admin/category/{id}` | Admin | Memperbarui data kategori berdasarkan ID |
| `DELETE` | `/admin/category/{id}` | Admin | Menghapus kategori (`category_id` pada produk terkait diset menjadi `NULL`) |

### Produk

| Method | Endpoint | Akses | Deskripsi |
| :--- | :--- | :--- | :--- |
| `GET` | `/admin/products` | Publik | Menampilkan daftar produk. Mendukung query filter opsional: `category_id` (angka atau `none`), `category` (slug), `merk`, `warna`, `min_harga`, `max_harga`, `search` |
| `GET` | `/admin/products/{id}` | Publik | Menampilkan detail satu produk berdasarkan ID |
| `POST` | `/admin/product` | Admin | Menambahkan produk baru. Body: `merk`, `tipe`, `warna`, `harga`, `stok`, `category_id` *(opsional)*, `gambar` *(opsional, path `/images/...` atau URL `http(s)`)*, dan `spesifikasi` (objek JSON atau field `desc`, `layar`, `chipset`, `kamera`, `baterai`, `storage[]`, `colors[]`) |
| `PUT` / `PATCH` | `/admin/product/{id}` | Admin | Memperbarui data dan spesifikasi produk berdasarkan ID |
| `DELETE` | `/admin/product/{id}` | Admin | Menghapus produk berdasarkan ID |

### Transaksi

| Method | Endpoint | Akses | Deskripsi |
| :--- | :--- | :--- | :--- |
| `GET` | `/transactions` | Auth | Menampilkan riwayat transaksi milik pengguna yang sedang login. Query opsional: `status` |
| `POST` | `/transactions` | Auth | Membuat pesanan baru (status awal `Diproses`, validasi & pengurangan stok atomik `FOR UPDATE`, hitung surcharge storage `+Rp 1.500.000`/tingkat & ongkir). Body: `items` (`[{ product_id, qty, warna?, storage? }]`), `nama_penerima` *(opsional)*, `alamat_pengiriman` *(opsional)*, `kurir` *(opsional)*, `metode_pembayaran` *(opsional)* |
| `GET` | `/transactions/{id}` | Auth (Pemilik / Admin) | Menampilkan detail satu transaksi beserta daftar `items` |
| `GET` | `/admin/transactions` | Admin | Menampilkan seluruh transaksi dari semua pengguna. Query opsional: `status` |
| `PUT` / `PATCH` | `/admin/transactions/{id}/status` | Admin | Memperbarui status pesanan (`Diproses`, `Dikirim`, `Selesai`, `Dibatalkan`) beserta pengurangan/pengembalian stok otomatis |

> **Catatan Ongkir (`TransactionController::resolveShippingCost`):** `JNE Regular (Gratis)` = Rp 0, kurir mengandung `J&T` = Rp 20.000, kurir mengandung `SiCepat` = Rp 25.000.

> **Contoh Payload `POST /transactions`:**
> ```json
> {
>   "nama_penerima": "Budi Santoso",
>   "alamat_pengiriman": "Jl. Contoh No. 12, Surabaya",
>   "kurir": "J&T Express — Rp 20.000",
>   "metode_pembayaran": "QRIS",
>   "items": [
>     {
>       "product_id": 1,
>       "qty": 1,
>       "warna": "Hitam",
>       "storage": "256GB"
>     }
>   ]
> }
> ```

---

## Skema Database & ERD

Skema utama didefinisikan di `TCPhone-backend/database/schema.sql` (MySQL InnoDB, `utf8mb4_unicode_ci`). Untuk database lama, jalankan `TCPhone-backend/database/migration_categories.sql` (bila belum ada tabel kategori) dan/atau `TCPhone-backend/database/migration_remove_pending_paid.sql` (bila masih menggunakan status `pending`/`paid`).

### Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    users {
        int id PK "AUTO_INCREMENT"
        varchar nama "NOT NULL (100)"
        varchar username UK "NOT NULL (50)"
        varchar password "NOT NULL (255, bcrypt)"
        varchar alamat "NOT NULL (255)"
        enum role "admin | pembeli"
        timestamp created_at "DEFAULT CURRENT_TIMESTAMP"
        timestamp updated_at "ON UPDATE CURRENT_TIMESTAMP"
    }

    categories {
        int id PK "AUTO_INCREMENT"
        varchar nama UK "NOT NULL (60)"
        varchar slug UK "NOT NULL (80)"
        varchar deskripsi "NULL (255)"
        timestamp created_at "DEFAULT CURRENT_TIMESTAMP"
        timestamp updated_at "ON UPDATE CURRENT_TIMESTAMP"
    }

    products {
        int id PK "AUTO_INCREMENT"
        int category_id FK "NULL -> categories.id"
        varchar merk "NOT NULL (60)"
        varchar warna "NOT NULL (50)"
        varchar tipe "NOT NULL (120)"
        bigint harga "NOT NULL DEFAULT 0"
        json spesifikasi "NULL (desc, layar, chipset, kamera, baterai, storage, colors)"
        int stok "NOT NULL DEFAULT 0"
        varchar gambar "NULL (255)"
        timestamp created_at "DEFAULT CURRENT_TIMESTAMP"
        timestamp updated_at "ON UPDATE CURRENT_TIMESTAMP"
    }

    transactions {
        int id PK "AUTO_INCREMENT"
        varchar invoice_code UK "NOT NULL (40)"
        int user_id FK "NOT NULL -> users.id"
        varchar nama_penerima "NOT NULL (100)"
        varchar alamat_pengiriman "NOT NULL (255)"
        varchar kurir "NOT NULL (80)"
        varchar metode_pembayaran "NOT NULL (80)"
        bigint ongkir "NOT NULL DEFAULT 0"
        bigint total_harga "NOT NULL DEFAULT 0"
        enum status "Diproses | Dikirim | Selesai | Dibatalkan"
        timestamp created_at "DEFAULT CURRENT_TIMESTAMP"
        timestamp updated_at "ON UPDATE CURRENT_TIMESTAMP"
    }

    transaction_items {
        int id PK "AUTO_INCREMENT"
        int transaction_id FK "NOT NULL -> transactions.id"
        int product_id FK "NULL -> products.id"
        varchar product_name "NOT NULL (180)"
        varchar warna "NULL (50)"
        varchar storage "NULL (30)"
        bigint harga_satuan "NOT NULL"
        int qty "NOT NULL"
        bigint subtotal "NOT NULL"
    }

    categories ||--o{ products : "memiliki"
    users ||--o{ transactions : "melakukan"
    transactions ||--|{ transaction_items : "berisi"
    products |o--o{ transaction_items : "direferensikan"
```

### Ringkasan Relasi & Constraint

| Tabel | Foreign Key | Referensi | Aturan Integritas | Index Tambahan |
| :--- | :--- | :--- | :--- | :--- |
| `products` | `category_id` | `categories(id)` | `ON DELETE SET NULL`, `ON UPDATE CASCADE` | `category_id`, `merk`, `warna`, `harga` |
| `transactions` | `user_id` | `users(id)` | `ON DELETE RESTRICT`, `ON UPDATE CASCADE` | `user_id`, `status` |
| `transaction_items` | `transaction_id` | `transactions(id)` | `ON DELETE CASCADE`, `ON UPDATE CASCADE` | — |
| `transaction_items` | `product_id` | `products(id)` | `ON DELETE SET NULL`, `ON UPDATE CASCADE` | — |

---

## Variabel Lingkungan

### Backend (`TCPhone-backend/`)

| Variabel | Wajib | Default | Keterangan |
| :--- | :--- | :--- | :--- |
| `JWT_SECRET` | Ya | — | Kunci rahasia untuk menandatangani dan memverifikasi JWT (`HS256`) |
| `MYSQL_URL` | Tidak | — | URL koneksi MySQL lengkap (alternatif dari variabel `MYSQL*` terpisah) |
| `MYSQLHOST` | Tidak | `127.0.0.1` | Host server MySQL |
| `MYSQLPORT` | Tidak | `3306` | Port server MySQL |
| `MYSQLDATABASE` | Tidak | `tcphone` | Nama database target |
| `MYSQLUSER` | Tidak | `root` | Username MySQL |
| `MYSQLPASSWORD` | Tidak | *(kosong)* | Password MySQL |
| `ALLOWED_ORIGINS` | Tidak | `http://localhost:5173` | Daftar origin CORS yang diizinkan (dipisah koma) |
| `PORT` | Tidak | `8000` | Port server HTTP PHP di container Docker |

### Frontend (`TCPhone-frontend/`)

| Variabel | Wajib | Default | Keterangan |
| :--- | :--- | :--- | :--- |
| `VITE_API_URL` | Tidak | `http://localhost:8000` | Base URL backend REST API (tanpa garis miring di akhir) |

---

## Menjalankan Secara Lokal

### Prasyarat
- **PHP 8.4** (atau kompatibel PHP 8.x) dengan ekstensi `pdo_mysql`
- **MySQL**
- **Node.js** & **npm**

### 1. Siapkan Database
Buat database `tcphone`, lalu jalankan skema utama:
```sql
CREATE DATABASE tcphone CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE tcphone;
SOURCE TCPhone-backend/database/schema.sql;
```
*(Opsional: tambahkan data awal sesuai kebutuhan dengan data fiktif, atau tinjau `seed.sql` / `migration_categories.sql` terlebih dahulu.)*

### 2. Jalankan Backend
```powershell
cd TCPhone-backend
$env:JWT_SECRET = "ganti-dengan-secret-lokal-anda"
php -S localhost:8000 -t public router.php
```
Atur juga `MYSQLHOST`, `MYSQLPORT`, `MYSQLDATABASE`, `MYSQLUSER`, `MYSQLPASSWORD`, dan `ALLOWED_ORIGINS` jika berbeda dari nilai default.

### 3. Jalankan Frontend
```powershell
cd TCPhone-frontend
npm install
npm run dev
```
Perintah frontend lainnya: `npm run build`, `npm run lint`, dan `npm run preview`.

---

## Deployment

- **Frontend (Vercel):** Menggunakan `TCPhone-frontend/vercel.json` dengan *rewrite* `/(.*) → /index.html` untuk mendukung routing SPA React Router. Atur environment variable `VITE_API_URL` mengarah ke URL backend Railway.
- **Backend (Railway):** Dibangun menggunakan `TCPhone-backend/Dockerfile` berbasis `php:8.4-cli` dengan ekstensi `pdo_mysql` dan `php.ini-production`. Server otomatis *bind* ke `0.0.0.0:${PORT:-8000}`. Atur `JWT_SECRET`, `ALLOWED_ORIGINS`, dan kredensial MySQL Railway pada environment service.

---

## Tim & Repositori

- **NRP Anggota:** `5025251133` & `5025251185`
- **Repositori Utama:** https://github.com/IF-Pemrograman-Web-A/FP_5025251133_5025251185_TCPhone
- **URL Aplikasi:** https://fptcphone.vercel.app/
- **Referensi:** [History Chat AI](https://share.gemini.google/bclRytZBGmFl)


