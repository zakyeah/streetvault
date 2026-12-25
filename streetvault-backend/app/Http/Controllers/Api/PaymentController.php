<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\Payment;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;

class PaymentController extends Controller
{
    /**
     * POST /api/v1/orders/{id}/payment
     * multipart/form-data: payment_method, payment_amount, payment_proof (file)
     */
    public function store(Request $request, $orderId)
    {
        $order = Order::where('user_id', auth('api')->id())->find($orderId);

        if (!$order) {
            return response()->json([
                'success' => false,
                'message' => 'Order not found',
                'data'    => null,
                'errors'  => null,
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'payment_method' => 'required|string|max:50',
            'payment_amount' => 'required|numeric|min:0',
            'payment_proof'  => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:2048',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'data'    => null,
                'errors'  => $validator->errors(),
            ], 422);
        }

        $proofPath = null;
        if ($request->hasFile('payment_proof')) {
            $proofPath = $request->file('payment_proof')->store('payments', 'public');
        }

        $payment = Payment::create([
            'order_id'            => $order->id,
            'payment_method'      => $request->payment_method,
            'payment_amount'      => $request->payment_amount,
            'payment_proof'       => $proofPath,
            'payment_reference'   => $request->payment_reference,
            'verification_status' => 'pending',
        ]);

        $order->update(['payment_status' => 'pending_verification']);

        return response()->json([
            'success' => true,
            'message' => 'Payment submitted, waiting for verification',
            'data'    => $payment,
            'errors'  => null,
        ], 201);
    }
}