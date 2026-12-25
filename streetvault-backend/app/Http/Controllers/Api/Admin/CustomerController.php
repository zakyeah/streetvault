<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;

class CustomerController extends Controller
{
    public function index(Request $request)
    {
        $query = User::where('role', 'customer');

        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                  ->orWhere('email', 'like', "%{$search}%");
            });
        }

        $customers = $query->orderByDesc('created_at')->paginate(15);

        return response()->json([
            'success' => true, 'message' => 'Customers retrieved',
            'data' => $customers, 'errors' => null,
        ], 200);
    }

    public function show($id)
    {
        $customer = User::where('role', 'customer')
            ->with(['addresses', 'orders'])
            ->find($id);

        if (!$customer) {
            return response()->json([
                'success' => false, 'message' => 'Customer not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        return response()->json([
            'success' => true, 'message' => 'Customer retrieved',
            'data' => $customer, 'errors' => null,
        ], 200);
    }
}