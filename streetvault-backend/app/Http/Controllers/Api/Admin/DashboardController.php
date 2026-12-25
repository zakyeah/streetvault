<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\Product;
use App\Models\ProductVariant;
use App\Models\User;

class DashboardController extends Controller
{
    public function index()
    {
        $activeProducts = Product::where('is_active', true)->count();

        $lowStock = ProductVariant::where('stock', '>', 0)
            ->where('stock', '<=', 5)
            ->count();

        $newOrders = Order::where('order_status', 'pending')->count();
        $processingOrders = Order::whereIn('order_status', ['confirmed', 'processing'])->count();

        $revenue = Order::where('payment_status', 'paid')
            ->sum('total_amount');

        // Grafik penjualan 7 hari terakhir
        $salesChart = Order::where('payment_status', 'paid')
            ->where('created_at', '>=', now()->subDays(7))
            ->selectRaw('DATE(created_at) as date, SUM(total_amount) as total')
            ->groupBy('date')
            ->orderBy('date')
            ->get();

        return response()->json([
            'success' => true,
            'message' => 'Dashboard data retrieved',
            'data'    => [
                'active_products'   => $activeProducts,
                'low_stock'         => $lowStock,
                'new_orders'        => $newOrders,
                'processing_orders' => $processingOrders,
                'revenue'           => (float) $revenue,
                'sales_chart'       => $salesChart,
            ],
            'errors'  => null,
        ], 200);
    }
}