<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Models\ProductImage;
use App\Models\ProductVariant;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class ProductController extends Controller
{
    public function index(Request $request)
    {
        $query = Product::with(['category', 'images', 'variants']);

        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                  ->orWhere('brand', 'like', "%{$search}%");
            });
        }

        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        if ($request->filled('condition_type')) {
            $query->where('condition_type', strtoupper($request->condition_type));
        }

        if ($request->filled('is_active')) {
            $query->where('is_active', $request->boolean('is_active'));
        }

        $products = $query->orderByDesc('created_at')->paginate(15);

        return response()->json([
            'success' => true, 'message' => 'Products retrieved',
            'data' => $products, 'errors' => null,
        ], 200);
    }

    public function store(Request $request)
    {
        $request->validate([
            'category_id'     => 'required|integer|exists:categories,id',
            'name'            => 'required|string|max:150',
            'slug'            => 'nullable|string|max:180|unique:products,slug',
            'brand'           => 'nullable|string|max:100',
            'description'     => 'nullable|string',
            'price'           => 'required|numeric|min:0',
            'condition_type'  => 'required|in:NEW,THRIFT',
            'condition_grade' => 'nullable|string|max:10',
            'condition_note'  => 'nullable|string',
            'is_featured'     => 'sometimes|boolean',
            'is_active'       => 'sometimes|boolean',
        ]);

        $product = Product::create([
            'category_id'     => $request->category_id,
            'name'            => $request->name,
            'slug'            => $request->slug ?: Str::slug($request->name),
            'brand'           => $request->brand,
            'description'     => $request->description,
            'price'           => $request->price,
            'condition_type'  => $request->condition_type,
            'condition_grade' => $request->condition_grade,
            'condition_note'  => $request->condition_note,
            'is_featured'     => $request->boolean('is_featured', false),
            'is_active'       => $request->boolean('is_active', true),
        ]);

        return response()->json([
            'success' => true, 'message' => 'Product created',
            'data' => $product, 'errors' => null,
        ], 201);
    }

    public function show($id)
    {
        $product = Product::with(['category', 'images', 'variants'])->find($id);
        if (!$product) {
            return response()->json([
                'success' => false, 'message' => 'Product not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        return response()->json([
            'success' => true, 'message' => 'Product retrieved',
            'data' => $product, 'errors' => null,
        ], 200);
    }

    public function update(Request $request, $id)
    {
        $product = Product::find($id);
        if (!$product) {
            return response()->json([
                'success' => false, 'message' => 'Product not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        $request->validate([
            'category_id'     => 'sometimes|required|integer|exists:categories,id',
            'name'            => 'sometimes|required|string|max:150',
            'slug'            => 'nullable|string|max:180|unique:products,slug,' . $id,
            'brand'           => 'nullable|string|max:100',
            'description'     => 'nullable|string',
            'price'           => 'sometimes|required|numeric|min:0',
            'condition_type'  => 'sometimes|required|in:NEW,THRIFT',
            'condition_grade' => 'nullable|string|max:10',
            'condition_note'  => 'nullable|string',
            'is_featured'     => 'sometimes|boolean',
            'is_active'       => 'sometimes|boolean',
        ]);

        $product->update($request->only([
            'category_id', 'name', 'slug', 'brand', 'description', 'price',
            'condition_type', 'condition_grade', 'condition_note',
            'is_featured', 'is_active',
        ]));

        return response()->json([
            'success' => true, 'message' => 'Product updated',
            'data' => $product->fresh(['category', 'images', 'variants']),
            'errors' => null,
        ], 200);
    }

    public function destroy($id)
    {
        $product = Product::find($id);
        if (!$product) {
            return response()->json([
                'success' => false, 'message' => 'Product not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        $product->delete(); // soft delete

        return response()->json([
            'success' => true, 'message' => 'Product deleted',
            'data' => null, 'errors' => null,
        ], 200);
    }

    // ===== VARIANTS =====

    public function storeVariant(Request $request, $productId)
    {
        $product = Product::find($productId);
        if (!$product) {
            return response()->json([
                'success' => false, 'message' => 'Product not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        $request->validate([
            'sku'   => 'required|string|max:80|unique:product_variants,sku',
            'size'  => 'nullable|string|max:20',
            'color' => 'nullable|string|max:40',
            'stock' => 'required|integer|min:0',
        ]);

        $variant = ProductVariant::create([
            'product_id' => $product->id,
            'sku'        => $request->sku,
            'size'       => $request->size,
            'color'      => $request->color,
            'stock'      => $request->stock,
        ]);

        return response()->json([
            'success' => true, 'message' => 'Variant created',
            'data' => $variant, 'errors' => null,
        ], 201);
    }

    public function updateVariant(Request $request, $productId, $variantId)
    {
        $variant = ProductVariant::where('product_id', $productId)->find($variantId);
        if (!$variant) {
            return response()->json([
                'success' => false, 'message' => 'Variant not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        $request->validate([
            'sku'   => 'sometimes|required|string|max:80|unique:product_variants,sku,' . $variantId,
            'size'  => 'nullable|string|max:20',
            'color' => 'nullable|string|max:40',
            'stock' => 'sometimes|required|integer|min:0',
        ]);

        $variant->update($request->only('sku', 'size', 'color', 'stock'));

        return response()->json([
            'success' => true, 'message' => 'Variant updated',
            'data' => $variant->fresh(), 'errors' => null,
        ], 200);
    }

    public function destroyVariant($productId, $variantId)
    {
        $variant = ProductVariant::where('product_id', $productId)->find($variantId);
        if (!$variant) {
            return response()->json([
                'success' => false, 'message' => 'Variant not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        $variant->delete();

        return response()->json([
            'success' => true, 'message' => 'Variant deleted',
            'data' => null, 'errors' => null,
        ], 200);
    }

    // ===== IMAGES =====

    public function storeImage(Request $request, $productId)
    {
        $product = Product::find($productId);
        if (!$product) {
            return response()->json([
                'success' => false, 'message' => 'Product not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        $request->validate([
            'image'      => 'required|file|mimes:jpg,jpeg,png,webp|max:4096',
            'is_primary' => 'sometimes|boolean',
            'sort_order' => 'sometimes|integer|min:0',
        ]);

        $path = $request->file('image')->store('products', 'public');

        if ($request->boolean('is_primary')) {
            ProductImage::where('product_id', $product->id)->update(['is_primary' => false]);
        }

        $image = ProductImage::create([
            'product_id' => $product->id,
            'image_path' => $path,
            'is_primary' => $request->boolean('is_primary', false),
            'sort_order' => $request->get('sort_order', 0),
        ]);

        return response()->json([
            'success' => true, 'message' => 'Image uploaded',
            'data' => $image, 'errors' => null,
        ], 201);
    }

    public function destroyImage($productId, $imageId)
    {
        $image = ProductImage::where('product_id', $productId)->find($imageId);
        if (!$image) {
            return response()->json([
                'success' => false, 'message' => 'Image not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        \Illuminate\Support\Facades\Storage::disk('public')->delete($image->image_path);
        $image->delete();

        return response()->json([
            'success' => true, 'message' => 'Image deleted',
            'data' => null, 'errors' => null,
        ], 200);
    }
}