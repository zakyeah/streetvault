<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Cart;
use App\Models\CartItem;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\ProductVariant;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class OrderController extends Controller
{
    /**
     * POST /api/v1/orders/checkout
     * Body: address_id (required), notes (optional)
     */
    public function checkout(Request $request)
    {
        $request->validate([
            'address_id' => 'required|integer|exists:addresses,id',
            'notes'      => 'nullable|string',
        ]);

        $userId = auth('api')->id();

        // Pastikan alamat milik user
        $address = \App\Models\Address::where('user_id', $userId)->find($request->address_id);
        if (!$address) {
            return response()->json([
                'success' => false,
                'message' => 'Address not found',
                'data'    => null,
                'errors'  => null,
            ], 404);
        }

        $cart = Cart::where('user_id', $userId)->first();
        if (!$cart) {
            return response()->json([
                'success' => false,
                'message' => 'Cart is empty',
                'data'    => null,
                'errors'  => null,
            ], 422);
        }

        $items = CartItem::with('variant.product')
            ->where('cart_id', $cart->id)
            ->get();

        if ($items->isEmpty()) {
            return response()->json([
                'success' => false,
                'message' => 'Cart is empty',
                'data'    => null,
                'errors'  => null,
            ], 422);
        }

        try {
            // PENTING: $cart harus masuk ke use(...) karena dipakai di dalam closure
            $order = DB::transaction(function () use ($userId, $address, $items, $request, $cart) {
                $subtotal = 0;
                $orderItemsData = [];

                // Lock varian untuk mencegah race condition
                $variantIds = $items->pluck('variant_id')->unique()->values();
                $variants = ProductVariant::whereIn('id', $variantIds)
                    ->lockForUpdate()
                    ->get()
                    ->keyBy('id');

                foreach ($items as $item) {
                    $variant = $variants->get($item->variant_id);
                    if (!$variant) {
                        throw new \Exception('Variant not found');
                    }
                    if ($variant->stock < $item->quantity) {
                        throw new \Exception('Insufficient stock for ' . $variant->product->name);
                    }

                    $product = $variant->product;
                    $unitPrice = (float) $product->price;
                    $lineSubtotal = $unitPrice * $item->quantity;
                    $subtotal += $lineSubtotal;

                    $orderItemsData[] = [
                        'variant_id'        => $variant->id,
                        'product_name'      => $product->name,
                        'product_size'      => $variant->size,
                        'product_color'     => $variant->color,
                        'product_condition' => $product->condition_type,
                        'condition_grade'   => $product->condition_grade,
                        'unit_price'        => $unitPrice,
                        'quantity'          => $item->quantity,
                        'subtotal'          => $lineSubtotal,
                    ];

                    // Kurangi stok
                    $variant->decrement('stock', $item->quantity);
                }

                $shippingCost = 0; // tahap awal: flat 0, bisa diubah via settings
                $total = $subtotal + $shippingCost;

                $order = Order::create([
                    'order_code'           => 'SV-' . date('Ymd') . '-' . strtoupper(Str::random(4)),
                    'user_id'              => $userId,
                    'address_id'           => $address->id,
                    'recipient_name'       => $address->recipient_name,
                    'recipient_phone'      => $address->phone,
                    'shipping_address'     => $address->full_address,
                    'shipping_city'        => $address->city,
                    'shipping_province'    => $address->province,
                    'shipping_postal_code' => $address->postal_code,
                    'subtotal'             => $subtotal,
                    'shipping_cost'        => $shippingCost,
                    'total_amount'         => $total,
                    'order_status'         => 'pending',
                    'payment_status'       => 'unpaid',
                    'notes'                => $request->notes,
                ]);

                foreach ($orderItemsData as $data) {
                    $data['order_id'] = $order->id;
                    OrderItem::create($data);
                }

                // Kosongkan cart
                CartItem::where('cart_id', $cart->id)->delete();

                return $order;
            });

            return response()->json([
                'success' => true,
                'message' => 'Order created',
                'data'    => $order->load('items'),
                'errors'  => null,
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
                'data'    => null,
                'errors'  => null,
            ], 422);
        }
    }

    public function index()
    {
        $orders = Order::with('items')
            ->where('user_id', auth('api')->id())
            ->orderByDesc('created_at')
            ->paginate(10);

        return response()->json([
            'success' => true,
            'message' => 'Orders retrieved',
            'data'    => $orders,
            'errors'  => null,
        ], 200);
    }

    public function show($id)
    {
        $order = Order::with(['items', 'payments'])
            ->where('user_id', auth('api')->id())
            ->find($id);

        if (!$order) {
            return response()->json([
                'success' => false,
                'message' => 'Order not found',
                'data'    => null,
                'errors'  => null,
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Order retrieved',
            'data'    => $order,
            'errors'  => null,
        ], 200);
    }
}