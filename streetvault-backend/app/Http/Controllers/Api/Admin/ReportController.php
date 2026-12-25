<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\ProductVariant;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ReportController extends Controller
{
    public function index(Request $request)
    {
        $from = $request->get('from');
        $to   = $request->get('to');

        $orderQuery = Order::query();
        if ($from) $orderQuery->whereDate('created_at', '>=', $from);
        if ($to)   $orderQuery->whereDate('created_at', '<=', $to);

        $totalOrders = (clone $orderQuery)->count();
        $totalRevenue = (clone $orderQuery)->where('payment_status', 'paid')->sum('total_amount');

        // Produk terlaris
        $bestSellers = OrderItem::query()
            ->select('product_name', DB::raw('SUM(quantity) as total_qty'), DB::raw('SUM(subtotal) as total_sales'))
            ->whereHas('order', function ($q) use ($from, $to) {
                $q->where('payment_status', 'paid');
                if ($from) $q->whereDate('created_at', '>=', $from);
                if ($to)   $q->whereDate('created_at', '<=', $to);
            })
            ->groupBy('product_name')
            ->orderByDesc('total_qty')
            ->limit(10)
            ->get();

        $lowStock = ProductVariant::with('product')
            ->where('stock', '<=', 5)
            ->orderBy('stock')
            ->limit(20)
            ->get();

        return response()->json([
            'success' => true,
            'message' => 'Report retrieved',
            'data'    => [
                'total_orders'  => $totalOrders,
                'total_revenue' => (float) $totalRevenue,
                'best_sellers'  => $bestSellers,
                'low_stock'     => $lowStock,
            ],
            'errors'  => null,
        ], 200);
    }
}