<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\ProductController;
use App\Http\Controllers\Api\AddressController;
use App\Http\Controllers\Api\WishlistController;
use App\Http\Controllers\Api\CartController;
use App\Http\Controllers\Api\OrderController;
use App\Http\Controllers\Api\PaymentController;

use App\Http\Controllers\Api\Admin\DashboardController as AdminDashboardController;
use App\Http\Controllers\Api\Admin\CategoryController as AdminCategoryController;
use App\Http\Controllers\Api\Admin\ProductController as AdminProductController;
use App\Http\Controllers\Api\Admin\InventoryController as AdminInventoryController;
use App\Http\Controllers\Api\Admin\OrderController as AdminOrderController;
use App\Http\Controllers\Api\Admin\PaymentController as AdminPaymentController;
use App\Http\Controllers\Api\Admin\CustomerController as AdminCustomerController;
use App\Http\Controllers\Api\Admin\ReportController as AdminReportController;

Route::prefix('v1')->group(function () {

    // ===== Public: Auth =====
    Route::post('/auth/register', [AuthController::class, 'register']);
    Route::post('/auth/login',    [AuthController::class, 'login']);

    // ===== Public: Katalog =====
    Route::get('/categories',          [CategoryController::class, 'index']);
    Route::get('/products',            [ProductController::class, 'index']);
    Route::get('/products/featured',   [ProductController::class, 'featured']);
    Route::get('/products/{id}',       [ProductController::class, 'show']);

    // ===== Authenticated (JWT) =====
    Route::middleware('auth:api')->group(function () {
        // Auth
        Route::post('/auth/logout',   [AuthController::class, 'logout']);
        Route::get('/auth/me',        [AuthController::class, 'me']);
        Route::put('/auth/profile',   [AuthController::class, 'updateProfile']);
        Route::post('/auth/refresh',  [AuthController::class, 'refresh']);

        // Addresses
        Route::get('/addresses',         [AddressController::class, 'index']);
        Route::post('/addresses',        [AddressController::class, 'store']);
        Route::put('/addresses/{id}',    [AddressController::class, 'update']);
        Route::delete('/addresses/{id}', [AddressController::class, 'destroy']);

        // Wishlist
        Route::get('/wishlist',                      [WishlistController::class, 'index']);
        Route::post('/wishlist/items',               [WishlistController::class, 'store']);
        Route::delete('/wishlist/items/{productId}', [WishlistController::class, 'destroy']);

        // Cart
        Route::get('/cart',               [CartController::class, 'index']);
        Route::post('/cart/items',        [CartController::class, 'addItem']);
        Route::put('/cart/items/{id}',    [CartController::class, 'updateItem']);
        Route::delete('/cart/items/{id}', [CartController::class, 'removeItem']);

        // Orders
        Route::post('/orders/checkout',  [OrderController::class, 'checkout']);
        Route::get('/orders',            [OrderController::class, 'index']);
        Route::get('/orders/{id}',       [OrderController::class, 'show']);

        // Payments
        Route::post('/orders/{id}/payment', [PaymentController::class, 'store']);

        // ===== Admin (auth + admin role) =====
        Route::middleware('admin')->prefix('admin')->group(function () {
            Route::get('/dashboard', [AdminDashboardController::class, 'index']);

            // Categories
            Route::get('/categories',         [AdminCategoryController::class, 'index']);
            Route::post('/categories',        [AdminCategoryController::class, 'store']);
            Route::get('/categories/{id}',    [AdminCategoryController::class, 'show']);
            Route::put('/categories/{id}',    [AdminCategoryController::class, 'update']);
            Route::delete('/categories/{id}', [AdminCategoryController::class, 'destroy']);

            // Products
            Route::get('/products',         [AdminProductController::class, 'index']);
            Route::post('/products',        [AdminProductController::class, 'store']);
            Route::get('/products/{id}',    [AdminProductController::class, 'show']);
            Route::put('/products/{id}',    [AdminProductController::class, 'update']);
            Route::delete('/products/{id}', [AdminProductController::class, 'destroy']);

            // Variants
            Route::post('/products/{productId}/variants',              [AdminProductController::class, 'storeVariant']);
            Route::put('/products/{productId}/variants/{variantId}',   [AdminProductController::class, 'updateVariant']);
            Route::delete('/products/{productId}/variants/{variantId}',[AdminProductController::class, 'destroyVariant']);

            // Images
            Route::post('/products/{productId}/images',                [AdminProductController::class, 'storeImage']);
            Route::delete('/products/{productId}/images/{imageId}',    [AdminProductController::class, 'destroyImage']);

            // Inventory
            Route::get('/inventory',              [AdminInventoryController::class, 'index']);
            Route::patch('/inventory/{id}/stock', [AdminInventoryController::class, 'updateStock']);

            // Orders
            Route::get('/orders',               [AdminOrderController::class, 'index']);
            Route::get('/orders/{id}',          [AdminOrderController::class, 'show']);
            Route::patch('/orders/{id}/status', [AdminOrderController::class, 'updateStatus']);

            // Payments
            Route::get('/payments',               [AdminPaymentController::class, 'index']);
            Route::patch('/payments/{id}/verify', [AdminPaymentController::class, 'verify']);
            Route::patch('/payments/{id}/reject', [AdminPaymentController::class, 'reject']);

            // Customers
            Route::get('/customers',      [AdminCustomerController::class, 'index']);
            Route::get('/customers/{id}', [AdminCustomerController::class, 'show']);

            // Reports
            Route::get('/reports', [AdminReportController::class, 'index']);
        });
    });
});