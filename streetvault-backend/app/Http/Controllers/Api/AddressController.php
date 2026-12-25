<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Address;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class AddressController extends Controller
{
    public function index()
    {
        $addresses = Address::where('user_id', auth('api')->id())
            ->orderByDesc('is_default')
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'success' => true,
            'message' => 'Addresses retrieved',
            'data'    => $addresses,
            'errors'  => null,
        ], 200);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'recipient_name' => 'required|string|max:100',
            'phone'          => 'required|string|max:20',
            'full_address'   => 'required|string',
            'city'           => 'required|string|max:80',
            'province'       => 'required|string|max:80',
            'postal_code'    => 'required|string|max:10',
            'is_default'     => 'sometimes|boolean',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'data'    => null,
                'errors'  => $validator->errors(),
            ], 422);
        }

        $userId = auth('api')->id();

        // Jika is_default = true, unset default lain
        if ($request->boolean('is_default')) {
            Address::where('user_id', $userId)->update(['is_default' => false]);
        }

        $address = Address::create([
            'user_id'        => $userId,
            'recipient_name' => $request->recipient_name,
            'phone'          => $request->phone,
            'full_address'   => $request->full_address,
            'city'           => $request->city,
            'province'       => $request->province,
            'postal_code'    => $request->postal_code,
            'is_default'     => $request->boolean('is_default', false),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Address created',
            'data'    => $address,
            'errors'  => null,
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $address = Address::where('user_id', auth('api')->id())->find($id);

        if (!$address) {
            return response()->json([
                'success' => false,
                'message' => 'Address not found',
                'data'    => null,
                'errors'  => null,
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'recipient_name' => 'sometimes|required|string|max:100',
            'phone'          => 'sometimes|required|string|max:20',
            'full_address'   => 'sometimes|required|string',
            'city'           => 'sometimes|required|string|max:80',
            'province'       => 'sometimes|required|string|max:80',
            'postal_code'    => 'sometimes|required|string|max:10',
            'is_default'     => 'sometimes|boolean',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'data'    => null,
                'errors'  => $validator->errors(),
            ], 422);
        }

        if ($request->boolean('is_default')) {
            Address::where('user_id', auth('api')->id())->update(['is_default' => false]);
        }

        $address->update($request->only([
            'recipient_name', 'phone', 'full_address',
            'city', 'province', 'postal_code', 'is_default',
        ]));

        return response()->json([
            'success' => true,
            'message' => 'Address updated',
            'data'    => $address->fresh(),
            'errors'  => null,
        ], 200);
    }

    public function destroy($id)
    {
        $address = Address::where('user_id', auth('api')->id())->find($id);

        if (!$address) {
            return response()->json([
                'success' => false,
                'message' => 'Address not found',
                'data'    => null,
                'errors'  => null,
            ], 404);
        }

        $address->delete();

        return response()->json([
            'success' => true,
            'message' => 'Address deleted',
            'data'    => null,
            'errors'  => null,
        ], 200);
    }
}