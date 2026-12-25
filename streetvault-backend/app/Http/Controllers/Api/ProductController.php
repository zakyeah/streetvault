<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use Illuminate\Http\Request;

class ProductController extends Controller
{
    /**
     * GET /api/v1/products
     * Query: search, category, type, min_price, max_price, size, sort, per_page
     */
    public function index(Request $request)
    {
        $query = Product::with(['category', 'images', 'variants'])
            ->where('is_active', true);

        // Filter pencarian nama/brand
        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                  ->orWhere('brand', 'like', "%{$search}%");
            });
        }

        // Filter kategori (slug)
        if ($request->filled('category')) {
            $query->whereHas('category', function ($q) use ($request) {
                $q->where('slug', $request->category);
            });
        }

        // Filter tipe NEW / THRIFT
        if ($request->filled('type')) {
            $type = strtoupper($request->type);
            if (in_array($type, ['NEW', 'THRIFT'])) {
                $query->where('condition_type', $type);
            }
        }

        // Filter rentang harga
        if ($request->filled('min_price')) {
            $query->where('price', '>=', (float) $request->min_price);
        }
        if ($request->filled('max_price')) {
            $query->where('price', '<=', (float) $request->max_price);
        }

        // Filter ukuran (via varian)
        if ($request->filled('size')) {
            $query->whereHas('variants', function ($q) use ($request) {
                $q->where('size', $request->size);
            });
        }

        // Sorting
        $sort = $request->get('sort', 'latest');
        switch ($sort) {
            case 'price_asc':
                $query->orderBy('price', 'asc');
                break;
            case 'price_desc':
                $query->orderBy('price', 'desc');
                break;
            case 'popular':
                // placeholder: belum ada hitungan penjualan; urutkan featured dulu
                $query->orderBy('is_featured', 'desc')->orderBy('created_at', 'desc');
                break;
            case 'latest':
            default:
                $query->orderBy('created_at', 'desc');
                break;
        }

        $perPage = (int) $request->get('per_page', 12);
        $perPage = max(1, min($perPage, 50)); // batasi 1..50

        $products = $query->paginate($perPage);

        return response()->json([
            'success' => true,
            'message' => 'Products retrieved',
            'data'    => $products,
            'errors'  => null,
        ], 200);
    }

    /**
     * GET /api/v1/products/featured
     */
    public function featured()
    {
        $products = Product::with(['category', 'images', 'variants'])
            ->where('is_active', true)
            ->where('is_featured', true)
            ->orderBy('created_at', 'desc')
            ->limit(8)
            ->get();

        return response()->json([
            'success' => true,
            'message' => 'Featured products retrieved',
            'data'    => $products,
            'errors'  => null,
        ], 200);
    }

    /**
     * GET /api/v1/products/{id}
     * id bisa berupa numeric ID atau slug
     */
    public function show($id)
    {
        $product = Product::with(['category', 'images', 'variants'])
            ->where('is_active', true)
            ->where(function ($q) use ($id) {
                $q->where('id', $id)->orWhere('slug', $id);
            })
            ->first();

        if (!$product) {
            return response()->json([
                'success' => false,
                'message' => 'Product not found',
                'data'    => null,
                'errors'  => null,
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Product retrieved',
            'data'    => $product,
            'errors'  => null,
        ], 200);
    }
}