<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Payment;
use Illuminate\Http\Request;

class PaymentController extends Controller
{
    public function index(Request $request)
    {
        $query = Payment::with(['order.user']);

        if ($request->filled('verification_status')) {
            $query->where('verification_status', $request->verification_status);
        }

        $payments = $query->orderByDesc('created_at')->paginate(15);

        return response()->json([
            'success' => true, 'message' => 'Payments retrieved',
            'data' => $payments, 'errors' => null,
        ], 200);
    }

    public function verify(Request $request, $id)
    {
        $payment = Payment::find($id);
        if (!$payment) {
            return response()->json([
                'success' => false, 'message' => 'Payment not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        $payment->update([
            'verification_status' => 'verified',
            'verified_by'         => auth('api')->id(),
            'verified_at'         => now(),
            'admin_note'          => $request->get('admin_note'),
        ]);

        $payment->order->update(['payment_status' => 'paid']);

        return response()->json([
            'success' => true, 'message' => 'Payment verified',
            'data' => $payment->fresh(['order']), 'errors' => null,
        ], 200);
    }

    public function reject(Request $request, $id)
    {
        $request->validate([
            'admin_note' => 'nullable|string',
        ]);

        $payment = Payment::find($id);
        if (!$payment) {
            return response()->json([
                'success' => false, 'message' => 'Payment not found',
                'data' => null, 'errors' => null,
            ], 404);
        }

        $payment->update([
            'verification_status' => 'rejected',
            'verified_by'         => auth('api')->id(),
            'verified_at'         => now(),
            'admin_note'          => $request->admin_note,
        ]);

        $payment->order->update(['payment_status' => 'rejected']);

        return response()->json([
            'success' => true, 'message' => 'Payment rejected',
            'data' => $payment->fresh(['order']), 'errors' => null,
        ], 200);
    }
}