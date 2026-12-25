<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Payment extends Model
{
    use HasFactory;

    protected $fillable = [
        'order_id', 'payment_method', 'payment_amount', 'payment_proof',
        'payment_reference', 'verification_status', 'verified_by',
        'verified_at', 'admin_note',
    ];

    protected $casts = [
        'payment_amount' => 'decimal:2',
        'verified_at'    => 'datetime',
    ];

    public function order()
    {
        return $this->belongsTo(Order::class);
    }

    public function verifier()
    {
        return $this->belongsTo(User::class, 'verified_by');
    }
}