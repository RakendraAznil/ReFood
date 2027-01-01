<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\TenantProfile;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class AdminTenantController extends Controller
{
    /**
     * List tenant registrations with optional approval_status filter and search.
     */
    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'status' => ['nullable', 'string', Rule::in([
                TenantProfile::STATUS_PENDING,
                TenantProfile::STATUS_APPROVED,
                TenantProfile::STATUS_REJECTED,
            ])],
            'search' => ['nullable', 'string', 'max:100'],
        ]);

        $query = TenantProfile::query()
            ->with('user')
            ->withCount('foods')
            ->orderByRaw("CASE approval_status WHEN 'pending' THEN 0 WHEN 'approved' THEN 1 ELSE 2 END")
            ->latest('id');

        if (! empty($validated['status'])) {
            $query->where('approval_status', $validated['status']);
        }

        if (! empty($validated['search'])) {
            $keyword = trim($validated['search']);
            $query->where(function ($sub) use ($keyword) {
                $sub->where('nama_gerai', 'like', "%{$keyword}%")
                    ->orWhere('lokasi_tenant', 'like', "%{$keyword}%")
                    ->orWhereHas('user', function ($userQuery) use ($keyword) {
                        $userQuery->where('nama', 'like', "%{$keyword}%")
                            ->orWhere('email', 'like', "%{$keyword}%")
                            ->orWhere('no_hp', 'like', "%{$keyword}%");
                    });
            });
        }

        $tenants = $query->get();

        $summaryCounts = TenantProfile::query()
            ->selectRaw('approval_status, COUNT(*) as total')
            ->groupBy('approval_status')
            ->pluck('total', 'approval_status');

        $pending = (int) ($summaryCounts[TenantProfile::STATUS_PENDING] ?? 0);
        $approved = (int) ($summaryCounts[TenantProfile::STATUS_APPROVED] ?? 0);
        $rejected = (int) ($summaryCounts[TenantProfile::STATUS_REJECTED] ?? 0);

        return response()->json([
            'message' => 'Daftar pendaftaran tenant berhasil diambil.',
            'summary' => [
                'total' => $pending + $approved + $rejected,
                'pending' => $pending,
                'approved' => $approved,
                'rejected' => $rejected,
            ],
            'data' => $tenants->map(fn (TenantProfile $tenant) => $this->formatTenant($tenant))->values(),
        ]);
    }

    /**
     * Show detailed tenant registration info.
     */
    public function show(int $id): JsonResponse
    {
        $tenant = TenantProfile::query()
            ->with('user')
            ->withCount('foods')
            ->find($id);

        if (! $tenant) {
            return response()->json([
                'message' => 'Data tenant tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'message' => 'Detail tenant berhasil diambil.',
            'data' => $this->formatTenant($tenant),
        ]);
    }

    /**
     * Approve a tenant registration (FR-03, BR-02).
     */
    public function approve(int $id): JsonResponse
    {
        $tenant = TenantProfile::query()
            ->with('user')
            ->withCount('foods')
            ->find($id);

        if (! $tenant) {
            return response()->json([
                'message' => 'Data tenant tidak ditemukan.',
            ], 404);
        }

        if ($tenant->approval_status === TenantProfile::STATUS_APPROVED) {
            return response()->json([
                'message' => 'Tenant sudah berstatus disetujui.',
                'data' => $this->formatTenant($tenant),
            ], 422);
        }

        $tenant->update([
            'approval_status' => TenantProfile::STATUS_APPROVED,
            'approved_at' => now(),
        ]);

        $tenant->refresh()->load('user')->loadCount('foods');

        return response()->json([
            'message' => "Tenant {$tenant->nama_gerai} berhasil disetujui.",
            'data' => $this->formatTenant($tenant),
        ]);
    }

    /**
     * Reject a tenant registration (FR-03, BR-02).
     */
    public function reject(int $id): JsonResponse
    {
        $tenant = TenantProfile::query()
            ->with('user')
            ->withCount('foods')
            ->find($id);

        if (! $tenant) {
            return response()->json([
                'message' => 'Data tenant tidak ditemukan.',
            ], 404);
        }

        if ($tenant->approval_status === TenantProfile::STATUS_REJECTED) {
            return response()->json([
                'message' => 'Tenant sudah berstatus ditolak.',
                'data' => $this->formatTenant($tenant),
            ], 422);
        }

        $tenant->update([
            'approval_status' => TenantProfile::STATUS_REJECTED,
            'approved_at' => null,
        ]);

        $tenant->refresh()->load('user')->loadCount('foods');

        return response()->json([
            'message' => "Pendaftaran tenant {$tenant->nama_gerai} telah ditolak.",
            'data' => $this->formatTenant($tenant),
        ]);
    }

    /**
     * Format tenant profile payload consistently.
     *
     * @return array<string, mixed>
     */
    private function formatTenant(TenantProfile $tenant): array
    {
        return [
            'tenant_id' => $tenant->id,
            'user_id' => $tenant->user_id,
            'nama_gerai' => $tenant->nama_gerai,
            'lokasi_tenant' => $tenant->lokasi_tenant,
            'approval_status' => $tenant->approval_status,
            'approved_at' => $tenant->approved_at?->toIso8601String(),
            'created_at' => $tenant->created_at?->toIso8601String(),
            'jumlah_menu' => (int) ($tenant->foods_count ?? 0),
            'pemilik' => [
                'nama' => $tenant->user?->nama ?? '-',
                'email' => $tenant->user?->email ?? '-',
                'no_hp' => $tenant->user?->no_hp ?? '-',
            ],
        ];
    }
}
