<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->string('order_code', 30)->unique();
            $table->foreignId('user_id')
                  ->constrained('users')
                  ->restrictOnDelete();
            $table->foreignId('address_id')
                  ->nullable()
                  ->constrained('addresses')
                  ->nullOnDelete();

            // Snapshot alamat
            $table->string('recipient_name', 100);
            $table->string('recipient_phone', 20);
            $table->text('shipping_address');
            $table->string('shipping_city', 80);
            $table->string('shipping_province', 80);
            $table->string('shipping_postal_code', 10);

            $table->decimal('subtotal', 12, 2);
            $table->decimal('shipping_cost', 12, 2)->default(0);
            $table->decimal('total_amount', 12, 2);

            $table->enum('order_status', [
                'pending', 'confirmed', 'processing', 'shipped', 'completed', 'cancelled'
            ])->default('pending');

            $table->enum('payment_status', [
                'unpaid', 'pending_verification', 'paid', 'rejected', 'refunded'
            ])->default('unpaid');

            $table->text('notes')->nullable();
            $table->timestamps();

            $table->index('user_id');
            $table->index('order_status');
            $table->index('payment_status');
            $table->index('created_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('orders');
    }
};