<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Order;
use Illuminate\Http\Request;

class OrderController extends Controller
{
    public function index(Request $request)
    {
        $query = Order::with(['user', 'items', 'payments']);

        if ($request->filled('order_status')) {
            $query->where('order_status', $request->order_status);
        }
        if ($request->filled('payment_status')) {
            $query->where('payment_status', $request->payment_status);
        }
        if ($request->filled('from')) {
            $query->whereDate('created_at', '>=', $request->from);
        }
        if ($request->filled('to')) {
            $query->whereDate('created_at', '<=', $request->to);
        }

        $orders = $query->orderByDesc('created_at')->paginate(15);

        return response()->json([
            'success' => true, 'message' => 'Orders retrieved',
            'data' => $orders, 'errors' => null,
        ], 200);
    }

    public function show($id)
    {
        $order = Order::with(['user', 'items', 'payments'])->find($id);
        if (!$order) {
            return response()->json([
                'success' => false, 'message' => 'Order not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        return response()->json([
            'success' => true, 'message' => 'Order retrieved',
            'data' => $order, 'errors' => null,
        ], 200);
    }

    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'order_status' => 'required|in:pending,confirmed,processing,shipped,completed,cancelled',
        ]);

        $order = Order::find($id);
        if (!$order) {
            return response()->json([
                'success' => false, 'message' => 'Order not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        $order->update(['order_status' => $request->order_status]);

        return response()->json([
            'success' => true, 'message' => 'Order status updated',
            'data' => $order->fresh(['user', 'items', 'payments']),
            'errors' => null,
        ], 200);
    }
}