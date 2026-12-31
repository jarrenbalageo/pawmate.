<?php

use App\Http\Controllers\Api\AccountController;
use App\Http\Controllers\Api\Admin\AdminController;
use App\Http\Controllers\Api\Admin\ModerationController;
use App\Http\Controllers\Api\Admin\VerificationController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ConsentController;
use App\Http\Controllers\Api\ConversationController;
use App\Http\Controllers\Api\DiscoveryController;
use App\Http\Controllers\Api\HealthRecordController;
use App\Http\Controllers\Api\MatchController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\PetController;
use App\Http\Controllers\Api\PetDetailsController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\SafetyController;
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

    Route::prefix('admin')->group(function () {
        Route::post('login', [AdminController::class, 'login'])->middleware('throttle:auth');

        Route::middleware(['auth:sanctum', 'staff'])->whereUuid(['report', 'account', 'pet', 'photo', 'verification', 'document'])->group(function () {
            Route::controller(AdminController::class)->group(function () {
                Route::post('logout', 'logout');
                Route::get('me', 'me');
                Route::get('overview', 'overview');
                Route::get('audit-logs', 'auditLogs')->middleware('staff:audit');
            });

            Route::middleware('staff:moderate')->controller(ModerationController::class)->group(function () {
                Route::get('reports', 'reports');
                Route::get('reports/{report}', 'showReport');
                Route::patch('reports/{report}', 'updateReport');
                Route::get('accounts', 'accounts');
                Route::get('accounts/{account}', 'showAccount');
                Route::patch('accounts/{account}', 'updateAccount');
                Route::get('pets', 'pets');
                Route::get('pets/{pet}', 'showPet');
                Route::patch('pets/{pet}', 'updatePet');
                Route::get('photos', 'photos');
                Route::patch('photos/{photo}', 'updatePhoto');
                Route::get('photos/{photo}/file', 'photoFile');
            });

            Route::middleware('staff:verify')->controller(VerificationController::class)->group(function () {
                Route::get('verifications', 'index');
                Route::get('verifications/{verification}', 'show');
                Route::patch('verifications/{verification}', 'update');
                Route::get('verifications/{verification}/documents/{document}', 'document');
            });
        });
    });

    Route::middleware(['auth:sanctum', 'account'])->group(function () {
        Route::get('me', [ProfileController::class, 'show']);
        // Available before consent, so declining new policies never traps an account.
        Route::delete('me', [AccountController::class, 'destroy'])->middleware('throttle:auth');
        Route::post('me/export', [AccountController::class, 'export'])->middleware(['account:verified', 'throttle:codes']);

        Route::middleware('account:verified')->controller(ConsentController::class)->group(function () {
            Route::get('consents', 'index');
            Route::post('consents', 'store');
            Route::delete('consents/{type}', 'destroy');
        });

        Route::middleware('account:consented')->group(function () {
            Route::controller(ProfileController::class)->group(function () {
                Route::patch('me', 'update');
                Route::get('me/photo', 'showPhoto');
                Route::post('me/photo', 'storePhoto')->middleware('throttle:uploads');
                Route::delete('me/photo', 'destroyPhoto');
            });

            Route::controller(PetController::class)->group(function () {
                Route::get('pet-options', 'options');
                Route::get('pets', 'index');
                Route::post('pets', 'store');
                Route::get('pets/{pet}', 'show')->whereUuid('pet');
                Route::patch('pets/{pet}', 'update')->whereUuid('pet');
                Route::delete('pets/{pet}', 'destroy')->whereUuid('pet');
            });

            Route::prefix('pets/{pet}')->whereUuid(['pet', 'photo', 'record'])
                ->controller(PetDetailsController::class)->group(function () {
                    Route::post('photos', 'storePhoto')->middleware('throttle:uploads');
                    Route::get('photos/{photo}', 'showPhoto');
                    Route::delete('photos/{photo}', 'destroyPhoto');
                    Route::put('location', 'putLocation')->middleware('throttle:location');
                    Route::put('modes/{mode}', 'putMode');
                    Route::delete('modes/{mode}', 'destroyMode');
                });

            Route::controller(HealthRecordController::class)->whereUuid(['pet', 'record', 'document'])->group(function () {
                Route::post('pets/{pet}/health-records', 'store');
                Route::delete('pets/{pet}/health-records/{record}', 'destroy');
                Route::post('pets/{pet}/verification-requests', 'requestVerification');
                Route::patch('health-records/{record}', 'update');
                Route::post('health-records/{record}/documents', 'storeDocument')->middleware('throttle:uploads');
                Route::get('health-records/{record}/documents/{document}', 'showDocument');
                Route::delete('health-records/{record}/documents/{document}', 'destroyDocument');
            });

            Route::controller(MatchController::class)->whereUuid('match')->group(function () {
                Route::post('swipes', 'swipe');
                Route::get('matches', 'index');
                Route::get('matches/{match}', 'show');
                Route::post('matches/{match}/unmatch', 'unmatch');
            });

            Route::controller(ConversationController::class)->prefix('conversations')->whereUuid('match')->group(function () {
                Route::get('/', 'index');
                Route::get('{match}/messages', 'messages');
                Route::post('{match}/messages', 'send')->middleware('throttle:messages');
                Route::post('{match}/read', 'read');
            });

            Route::controller(NotificationController::class)->group(function () {
                Route::get('notifications', 'index');
                Route::post('notifications/read', 'read');
                Route::post('device-tokens', 'storeDevice');
                Route::delete('device-tokens', 'destroyDevice');
            });

            Route::controller(SafetyController::class)->group(function () {
                Route::post('reports', 'report')->middleware('throttle:reports');
                Route::get('blocks', 'blocks');
                Route::post('blocks', 'block');
                Route::delete('blocks/{block}', 'unblock')->whereUuid('block');
            });

            Route::controller(DiscoveryController::class)->group(function () {
                Route::get('discovery', 'index');
                Route::get('discovery/pets/{pet}/photos/{photo}', 'photo')->whereUuid(['pet', 'photo']);
                Route::put('pets/{pet}/modes/{mode}/preferences', 'putPreferences')->whereUuid('pet');
            });
        });
    });
});
