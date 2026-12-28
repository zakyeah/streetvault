# STREETVAULT

> Own Your Style. Find Your Identity.

Aplikasi e-commerce fashion single-vendor (streetwear, distro, vintage, thrift).
Pelanggan hanya bisa melihat & membeli; semua produk, stok, dan pesanan dikelola admin.

## Struktur Monorepo

| Folder | Teknologi | Peran |
|---|---|---|
| `streetvault-backend/` | Laravel 13 + JWT + MySQL | REST API, business logic |
| `streetvault-admin/` | React + Vite | Dashboard admin |
| `streetvault_mobile/` | Flutter | Aplikasi pelanggan |
| `docs/` | Markdown | Dokumentasi |

## Fitur

- Katalog produk NEW & THRIFT dengan filter (kategori, tipe, harga, ukuran, sort)
- Detail produk: galeri, varian (size/color), grade & catatan kondisi thrift
- Wishlist, keranjang, checkout, pembayaran transfer manual + upload bukti
- Pelacakan status pesanan (pending → confirmed → processing → shipped → completed/cancelled)
- Admin: dashboard, CRUD produk/kategori/varian/gambar, inventory, orders, payments, customers, reports
- Autentikasi JWT (role customer/admin)

## Prasyarat

PHP 8.1+, Composer, MySQL/MariaDB, Node.js 18+, Flutter 3.13+, Git

## Setup Cepat

```bash
# Backend
cd streetvault-backend
composer install
cp .env.example .env
php artisan key:generate
php artisan jwt:secret
php artisan migrate:fresh --seed
php artisan storage:link
php artisan serve

# Admin
cd ../streetvault-admin
npm install
npm run dev

# Mobile
cd ../streetvault_mobile
flutter pub get
flutter run -d chrome
```

## Akun Demo

| Role | Email | Password |
|---|---|---|
| Admin | admin@streetvault.test | Admin123! |
| Customer | customer@streetvault.test | Customer123! |

> Kredensial ini hanya untuk development. Ganti sebelum produksi.

## Dokumentasi

- [API Documentation](docs/api-documentation.md)
- [Database ERD](docs/database-erd.md)
- [Setup Guide](docs/setup-guide.md)