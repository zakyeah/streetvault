# STREETVAULT — Database ERD

Database: `streetvault_db` (MySQL/MariaDB)
Engine: InnoDB, charset `utf8mb4`, collation `utf8mb4_unicode_ci`

## Daftar Tabel

| Tabel | Fungsi |
|---|---|
| `users` | Akun customer & admin (`role`: customer/admin) |
| `categories` | Kategori produk |
| `products` | Produk (NEW/THRIFT, harga, grade kondisi) |
| `product_images` | Galeri gambar produk |
| `product_variants` | Varian (SKU, size, color, stock) |
| `addresses` | Alamat pelanggan |
| `carts` | Keranjang (1 per user) |
| `cart_items` | Item keranjang (referensi varian) |
| `wishlists` | Wishlist (1 per user) |
| `wishlist_items` | Item wishlist (referensi produk) |
| `orders` | Pesanan (snapshot alamat) |
| `order_items` | Item pesanan (snapshot produk) |
| `payments` | Pembayaran (bukti, verifikasi) |
| `migrations` | Riwayat migrasi Laravel |
| `personal_access_tokens` | Token Sanctum (tidak dipakai, JWT) |
| `cache`, `cache_locks` | Cache database |
| `sessions` | Session (jika driver database) |
| `jobs`, `job_batches`, `failed_jobs` | Queue |

## Relasi Utama
