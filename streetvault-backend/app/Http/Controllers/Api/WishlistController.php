<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Models\Wishlist;
use App\Models\WishlistItem;
use Illuminate\Http\Request;

class WishlistController extends Controller
{
    private function getWishlist()
    {
        return Wishlist::firstOrCreate(['user_id' => auth('api')->id()]);
    }

    public function index()
    {
        $wishlist = $this->getWishlist();

        $items = WishlistItem::with(['product.images', 'product.category'])
            ->where('wishlist_id', $wishlist->id)
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'success' => true,
            'message' => 'Wishlist retrieved',
            'data'    => $items,
            'errors'  => null,
        ], 200);
    }

    public function store(Request $request)
    {
        $request->validate([
            'product_id' => 'required|integer|exists:products,id',
        ]);

        $wishlist = $this->getWishlist();

        $item = WishlistItem::firstOrCreate([
            'wishlist_id' => $wishlist->id,
            'product_id'  => $request->product_id,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Product added to wishlist',
            'data'    => $item,
            'errors'  => null,
        ], 201);
    }

    public function destroy($productId)
    {
        $wishlist = $this->getWishlist();

        $item = WishlistItem::where('wishlist_id', $wishlist->id)
            ->where('product_id', $productId)
            ->first();

        if (!$item) {
            return response()->json([
                'success' => false,
                'message' => 'Wishlist item not found',
                'data'    => null,
                'errors'  => null,
            ], 404);
        }

        $item->delete();

        return response()->json([
            'success' => true,
            'message' => 'Product removed from wishlist',
            'data'    => null,
            'errors'  => null,
        ], 200);
    }
}