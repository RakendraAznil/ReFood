<?php

use App\Http\Controllers\Api\Admin\AdminMonitoringController;
use App\Http\Controllers\Api\Admin\AdminTenantController;
use App\Http\Controllers\Api\Admin\AdminUserController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| ReFood API Routes — Admin Teknis Module
|--------------------------------------------------------------------------
| Endpoint autentikasi (/login, /register, /logout) dikerjakan terpisah.
| Seluruh endpoint Admin diproteksi oleh Laravel Sanctum + middleware 'admin'.
*/

Route::prefix('admin')
    ->middleware(['auth:sanctum', 'admin'])
    ->group(function () {
        // FR-10: Pemantauan Sistem & Detail Menu Per Tenant
        Route::get('/monitoring/overview', [AdminMonitoringController::class, 'overview']);
        Route::get('/monitoring/tenants/{tenantId}/foods', [AdminMonitoringController::class, 'tenantFoods'])
            ->whereNumber('tenantId');

        // FR-03 & BR-02: Verifikasi Pendaftaran Tenant
        Route::get('/tenants', [AdminTenantController::class, 'index']);
        Route::get('/tenants/{id}', [AdminTenantController::class, 'show'])
            ->whereNumber('id');
        Route::patch('/tenants/{id}/approve', [AdminTenantController::class, 'approve'])
            ->whereNumber('id');
        Route::patch('/tenants/{id}/reject', [AdminTenantController::class, 'reject'])
            ->whereNumber('id');

        // Data Pengguna & Tenant Terdaftar
        Route::get('/users', [AdminUserController::class, 'index']);
    });
