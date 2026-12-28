# STREETVAULT — API Documentation

Base URL: `http://localhost:8000/api/v1`
Auth: JWT Bearer Token (`Authorization: Bearer <token>`)
Format respons: `{ "success": bool, "message": string, "data": mixed, "errors": mixed }`

## Autentikasi

| Method | Endpoint | Auth | Body |
|---|---|---|---|
| POST | `/auth/register` | Public | `name, email, phone?, password, password_confirmation` |
| POST | `/auth/login` | Public | `email, password` |
| POST | `/auth/logout` | JWT | — |
| GET | `/auth/me` | JWT | — |
| PUT | `/auth/profile` | JWT | `name?, email?, phone?` |
| POST | `/auth/refresh` | JWT | — |

## Katalog Publik

| Method | Endpoint | Query |
|---|---|---|
| GET | `/categories` | — |
| GET | `/products` | `search, category, type, min_price, max_price, size, sort, page, per_page` |
| GET | `/products/featured` | — |
| GET | `/products/{id}` | id atau slug |

`sort`: `latest` (default), `price_asc`, `price_desc`, `popular`.

## Pelanggan (JWT)

| Method | Endpoint | Body |
|---|---|---|
| GET | `/addresses` | — |
| POST | `/addresses` | `recipient_name, phone, full_address, city, province, postal_code, is_default?` |
| PUT | `/addresses/{id}` | sama (partial) |
| DELETE | `/addresses/{id}` | — |
| GET | `/wishlist` | — |
| POST | `/wishlist/items` | `product_id` |
| DELETE | `/wishlist/items/{productId}` | — |
| GET | `/cart` | — |
| POST | `/cart/items` | `variant_id, quantity?` |
| PUT | `/cart/items/{id}` | `quantity` |
| DELETE | `/cart/items/{id}` | — |
| POST | `/orders/checkout` | `address_id, notes?` |
| GET | `/orders` | — |
| GET | `/orders/{id}` | — |
| POST | `/orders/{id}/payment` | multipart: `payment_method, payment_amount, payment_proof` |

## Admin (JWT + role admin)

| Method | Endpoint | Keterangan |
|---|---|---|
| GET | `/admin/dashboard` | Statistik |
| GET/POST/PUT/DELETE | `/admin/categories` | CRUD kategori |
| GET/POST/PUT/DELETE | `/admin/products` | CRUD produk |
| POST/PUT/DELETE | `/admin/products/{id}/variants` | CRUD varian |
| POST/DELETE | `/admin/products/{id}/images` | Upload/hapus gambar |
| GET | `/admin/inventory` | Daftar stok |
| PATCH | `/admin/inventory/{id}/stock` | Update stok |
| GET | `/admin/orders` | Daftar order |
| GET | `/admin/orders/{id}` | Detail order |
| PATCH | `/admin/orders/{id}/status` | Ubah status |
| GET | `/admin/payments` | Daftar pembayaran |
| PATCH | `/admin/payments/{id}/verify` | Verifikasi |
| PATCH | `/admin/payments/{id}/reject` | Tolak |
| GET | `/admin/customers` | Daftar pelanggan |
| GET | `/admin/customers/{id}` | Detail pelanggan |
| GET | `/admin/reports` | Laporan (`from, to`) |

## Contoh Respons

```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "user": { "id": 2, "name": "Demo Customer", "email": "customer@streetvault.test", "role": "customer" },
    "token": "eyJ0eXAiOiJKV1Qi..."
  },
  "errors": null
}