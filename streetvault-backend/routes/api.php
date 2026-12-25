<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;

Route::prefix('v1')->group(function () {

    // ===== Public =====
    Route::post('/auth/register', [AuthController::class, 'register']);
    Route::post('/auth/login',    [AuthController::class, 'login']);

    // ===== Authenticated (JWT) =====
    Route::middleware('auth:api')->group(function () {
        Route::post('/auth/logout',   [AuthController::class, 'logout']);
        Route::get('/auth/me',        [AuthController::class, 'me']);
        Route::put('/auth/profile',   [AuthController::class, 'updateProfile']);
        Route::post('/auth/refresh',  [AuthController::class, 'refresh']);
    });
});