# STREETVAULT — Setup Guide

## Prasyarat

- PHP 8.1+ (8.3 direkomendasikan), Composer
- MySQL / MariaDB (XAMPP/Laragon)
- Node.js 18+, npm
- Flutter SDK 3.13+
- Git

## 1. Backend (Laravel)

```bash
cd streetvault-backend
composer install
cp .env.example .env
# Edit .env: DB_DATABASE=streetvault_db, DB_USERNAME=root, DB_PASSWORD=
php artisan key:generate
php artisan jwt:secret
php artisan migrate:fresh --seed
php artisan storage:link
php artisan serve