<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\ProductVariant;
use Illuminate\Http\Request;

class InventoryController extends Controller
{
    public function index(Request $request)
    {
        $query = ProductVariant::with('product');

        if ($request->filled('low_stock')) {
            $query->where('stock', '<=', (int) $request->low_stock);
        }

        $variants = $query->orderBy('stock')->paginate(20);

        return response()->json([
            'success' => true, 'message' => 'Inventory retrieved',
            'data' => $variants, 'errors' => null,
        ], 200);
    }

    public function updateStock(Request $request, $id)
    {
        $request->validate([
            'stock' => 'required|integer|min:0',
        ]);

        $variant = ProductVariant::find($id);
        if (!$variant) {
            return response()->json([
                'success' => false, 'message' => 'Variant not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        $variant->update(['stock' => $request->stock]);

        return response()->json([
            'success' => true, 'message' => 'Stock updated',
            'data' => $variant->fresh(['product']), 'errors' => null,
        ], 200);
    }
}