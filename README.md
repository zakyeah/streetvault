# STREETVAULT

> Own Your Style. Find Your Identity.

Aplikasi e-commerce fashion single-vendor (streetwear, distro, vintage, thrift).

## Struktur

| Folder | Teknologi | Peran |
|---|---|---|
| `streetvault-backend/` | Laravel + Sanctum + MySQL | REST API |
| `streetvault-admin/` | React + Vite | Dashboard admin (nanti) |
| `streetvault-mobile/` | Flutter | Aplikasi pelanggan (nanti) |

## Setup Backend

```bash
cd streetvault-backend
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate:fresh --seed
php artisan serve