<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\TenantProfile;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class AdminUserController extends Controller
{
    /**
     * List registered tenants and consumers with search and role filter.
     */
    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'role' => ['nullable', 'string', Rule::in([
                User::ROLE_TENANT,
                User::ROLE_KONSUMEN,
            ])],
            'search' => ['nullable', 'string', 'max:100'],
        ]);

        $baseQuery = User::query()
            ->whereIn('role', [User::ROLE_TENANT, User::ROLE_KONSUMEN]);

        $totalTenant = (clone $baseQuery)->where('role', User::ROLE_TENANT)->count();
        $totalKonsumen = (clone $baseQuery)->where('role', User::ROLE_KONSUMEN)->count();

        $query = (clone $baseQuery)
            ->with('tenantProfile')
            ->latest('id');

        if (! empty($validated['role'])) {
            $query->where('role', $validated['role']);
        }

        if (! empty($validated['search'])) {
            $keyword = trim($validated['search']);
            $query->where(function ($sub) use ($keyword) {
                $sub->where('nama', 'like', "%{$keyword}%")
                    ->orWhere('email', 'like', "%{$keyword}%")
                    ->orWhere('no_hp', 'like', "%{$keyword}%")
                    ->orWhereHas('tenantProfile', function ($tp) use ($keyword) {
                        $tp->where('nama_gerai', 'like', "%{$keyword}%")
                            ->orWhere('lokasi_tenant', 'like', "%{$keyword}%");
                    });
            });
        }

        $users = $query->get();

        return response()->json([
            'message' => 'Daftar pengguna berhasil diambil.',
            'summary' => [
                'total_semua' => $totalTenant + $totalKonsumen,
                'total_tenant' => $totalTenant,
                'total_konsumen' => $totalKonsumen,
            ],
            'data' => $users->map(function (User $user) {
                $profile = $user->tenantProfile;
                $isTenant = $user->isTenant();
                $isActive = $isTenant
                    ? ($profile?->approval_status === TenantProfile::STATUS_APPROVED)
                    : true;

                return [
                    'user_id' => $user->id,
                    'nama' => $isTenant && $profile ? $profile->nama_gerai : $user->nama,
                    'nama_pemilik' => $user->nama,
                    'email' => $user->email,
                    'no_hp' => $user->no_hp ?? '-',
                    'role' => $isTenant ? 'Tenant' : 'Konsumen',
                    'aktif' => $isActive,
                    'approval_status' => $profile?->approval_status,
                    'lokasi_tenant' => $profile?->lokasi_tenant,
                ];
            })->values(),
        ]);
    }
}
