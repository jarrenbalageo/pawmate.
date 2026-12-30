<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ConsentController;
use App\Http\Resources\MeResource;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->middleware('throttle:api')->group(function () {
    Route::prefix('auth')->controller(AuthController::class)->group(function () {
        Route::middleware('throttle:auth')->group(function () {
            Route::post('register', 'register')->name('auth.register');
            Route::post('login', 'login')->name('auth.login');
            Route::post('forgot-password', 'forgotPassword')->middleware('throttle:codes')->name('auth.forgot');
            Route::post('reset-password', 'resetPassword')->name('auth.reset');
        });

        Route::middleware('auth:sanctum')->group(function () {
            Route::post('logout', 'logout');

            Route::middleware(['account', 'throttle:auth'])->group(function () {
                Route::post('verify-email', 'verifyEmail')->name('auth.verify');
                Route::post('resend-verification', 'resendVerification')->middleware('throttle:codes');
            });
        });
    });

    Route::middleware(['auth:sanctum', 'account'])->group(function () {
        Route::get('me', fn (Request $request) => new MeResource($request->user()));

        Route::middleware('account:verified')->controller(ConsentController::class)->group(function () {
            Route::get('consents', 'index');
            Route::post('consents', 'store');
            Route::delete('consents/{type}', 'destroy');
        });
    });
});
