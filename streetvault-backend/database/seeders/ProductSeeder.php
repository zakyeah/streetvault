<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Product;
use App\Models\ProductImage;
use App\Models\ProductVariant;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class ProductSeeder extends Seeder
{
    public function run(): void
    {
        $tshirt = Category::where('slug', 't-shirts')->first();
        $hoodie = Category::where('slug', 'hoodies')->first();
        $thrift = Category::where('slug', 'vintage-thrift')->first();

        $products = [
            [
                'category'        => $tshirt,
                'name'            => 'Oversized Graphic Tee — Black',
                'brand'           => 'STREETVAULT',
                'description'     => 'Kaos oversize cotton combed 24s dengan sablon depan. Potongan boxy, cocok untuk layering.',
                'price'           => 159000,
                'condition_type'  => 'NEW',
                'condition_grade' => null,
                'condition_note'  => null,
                'is_featured'     => true,
                'variants'        => [
                    ['size' => 'S',  'color' => 'Black', 'stock' => 12],
                    ['size' => 'M',  'color' => 'Black', 'stock' => 20],
                    ['size' => 'L',  'color' => 'Black', 'stock' => 15],
                    ['size' => 'XL', 'color' => 'Black', 'stock' => 8],
                ],
            ],
            [
                'category'        => $hoodie,
                'name'            => 'Heavyweight Hoodie — Ash Grey',
                'brand'           => 'STREETVAULT',
                'description'     => 'Hoodie fleece 380gsm, kangaroo pocket, drawstring tebal. Nyaman untuk cuaca dingin.',
                'price'           => 289000,
                'condition_type'  => 'NEW',
                'condition_grade' => null,
                'condition_note'  => null,
                'is_featured'     => true,
                'variants'        => [
                    ['size' => 'M',  'color' => 'Ash Grey', 'stock' => 10],
                    ['size' => 'L',  'color' => 'Ash Grey', 'stock' => 7],
                    ['size' => 'XL', 'color' => 'Ash Grey', 'stock' => 4],
                ],
            ],
            [
                'category'        => $thrift,
                'name'            => 'Vintage Denim Jacket 90s',
                'brand'           => 'Unbranded',
                'description'     => 'Denim jacket vintage era 90an, wash medium. Ada sedikit fading di bagian siku.',
                'price'           => 225000,
                'condition_type'  => 'THRIFT',
                'condition_grade' => '8/10',
                'condition_note'  => 'Fading ringan di siku kiri dan kanan, kancing lengkap, tidak ada sobekan.',
                'is_featured'     => true,
                'variants'        => [
                    ['size' => 'L', 'color' => 'Medium Blue', 'stock' => 1],
                ],
            ],
            [
                'category'        => $thrift,
                'name'            => 'Thrift Carhartt Style Work Shirt',
                'brand'           => 'Unknown',
                'description'     => 'Kemeja kerja thrift, bahan tebal, warna navy. Cocok untuk gaya workwear.',
                'price'           => 135000,
                'condition_type'  => 'THRIFT',
                'condition_grade' => '9/10',
                'condition_note'  => 'Kondisi sangat baik, hanya sedikit bekas lipatan.',
                'is_featured'     => false,
                'variants'        => [
                    ['size' => 'M', 'color' => 'Navy', 'stock' => 1],
                ],
            ],
        ];

        foreach ($products as $data) {
            $product = Product::updateOrCreate(
                ['slug' => Str::slug($data['name'])],
                [
                    'category_id'     => $data['category']->id,
                    'name'            => $data['name'],
                    'brand'           => $data['brand'],
                    'description'     => $data['description'],
                    'price'           => $data['price'],
                    'condition_type'  => $data['condition_type'],
                    'condition_grade' => $data['condition_grade'],
                    'condition_note'  => $data['condition_note'],
                    'is_featured'     => $data['is_featured'],
                    'is_active'       => true,
                ]
            );

            ProductImage::updateOrCreate(
                ['product_id' => $product->id, 'sort_order' => 0],
                [
                    'image_path' => 'products/placeholder-' . $product->id . '.jpg',
                    'is_primary' => true,
                ]
            );

            foreach ($data['variants'] as $i => $v) {
                $sku = 'SV-' . strtoupper(Str::random(6)) . '-' . $product->id . '-' . ($i + 1);
                ProductVariant::updateOrCreate(
                    [
                        'product_id' => $product->id,
                        'size'       => $v['size'],
                        'color'      => $v['color'],
                    ],
                    [
                        'sku'   => $sku,
                        'stock' => $v['stock'],
                    ]
                );
            }
        }
    }
}