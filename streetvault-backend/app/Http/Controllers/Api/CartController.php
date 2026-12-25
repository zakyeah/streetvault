<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Cart;
use App\Models\CartItem;
use App\Models\ProductVariant;
use Illuminate\Http\Request;

class CartController extends Controller
{
    private function getCart()
    {
        return Cart::firstOrCreate(['user_id' => auth('api')->id()]);
    }

    public function index()
    {
        $cart = $this->getCart();

        $items = CartItem::with(['variant.product.images', 'variant.product.category'])
            ->where('cart_id', $cart->id)
            ->orderByDesc('created_at')
            ->get();

        $subtotal = 0;
        foreach ($items as $item) {
            if ($item->variant && $item->variant->product) {
                $subtotal += (float) $item->variant->product->price * $item->quantity;
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Cart retrieved',
            'data'    => [
                'cart_id'  => $cart->id,
                'items'    => $items,
                'subtotal' => $subtotal,
            ],
            'errors'  => null,
        ], 200);
    }

    public function addItem(Request $request)
    {
        $request->validate([
            'variant_id' => 'required|integer|exists:product_variants,id',
            'quantity'   => 'sometimes|integer|min:1',
        ]);

        $quantity = (int) $request->get('quantity', 1);
        $variant  = ProductVariant::findOrFail($request->variant_id);

        if ($variant->stock < $quantity) {
            return response()->json([
                'success' => false,
                'message' => 'Insufficient stock',
                'data'    => null,
                'errors'  => ['quantity' => ['Stock available: ' . $variant->stock]],
            ], 422);
        }

        $cart = $this->getCart();

        $item = CartItem::where('cart_id', $cart->id)
            ->where('variant_id', $variant->id)
            ->first();

        if ($item) {
            $newQty = $item->quantity + $quantity;
            if ($newQty > $variant->stock) {
                return response()->json([
                    'success' => false,
                    'message' => 'Insufficient stock',
                    'data'    => null,
                    'errors'  => ['quantity' => ['Stock available: ' . $variant->stock]],
                ], 422);
            }
            $item->update(['quantity' => $newQty]);
        } else {
            $item = CartItem::create([
                'cart_id'    => $cart->id,
                'variant_id' => $variant->id,
                'quantity'   => $quantity,
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Item added to cart',
            'data'    => $item->fresh(['variant.product']),
            'errors'  => null,
        ], 201);
    }

    public function updateItem(Request $request, $id)
    {
        $request->validate([
            'quantity' => 'required|integer|min:1',
        ]);

        $cart = $this->getCart();
        $item = CartItem::where('cart_id', $cart->id)->find($id);

        if (!$item) {
            return response()->json([
                'success' => false,
                'message' => 'Cart item not found',
                'data'    => null,
                'errors'  => null,
            ], 404);
        }

        $variant = $item->variant;
        if (!$variant || $variant->stock < $request->quantity) {
            return response()->json([
                'success' => false,
                'message' => 'Insufficient stock',
                'data'    => null,
                'errors'  => ['quantity' => ['Stock available: ' . ($variant->stock ?? 0)]],
            ], 422);
        }

        $item->update(['quantity' => $request->quantity]);

        return response()->json([
            'success' => true,
            'message' => 'Cart item updated',
            'data'    => $item->fresh(['variant.product']),
            'errors'  => null,
        ], 200);
    }

    public function removeItem($id)
    {
        $cart = $this->getCart();
        $item = CartItem::where('cart_id', $cart->id)->find($id);

        if (!$item) {
            return response()->json([
                'success' => false,
                'message' => 'Cart item not found',
                'data'    => null,
                'errors'  => null,
            ], 404);
        }

        $item->delete();

        return response()->json([
            'success' => true,
            'message' => 'Cart item removed',
            'data'    => null,
            'errors'  => null,
        ], 200);
    }
}