<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Food;
use App\Models\Order;
use App\Models\TenantProfile;
use Illuminate\Http\JsonResponse;

class AdminMonitoringController extends Controller
{
    /**
     * System monitoring overview: stats, real-time order statuses, and per-tenant menu summary (FR-10).
     */
    public function overview(): JsonResponse
    {
        $approvedTenants = TenantProfile::query()
            ->where('approval_status', TenantProfile::STATUS_APPROVED)
            ->with([
                'user',
                'foods' => fn ($query) => $query->orderBy('pickup_deadline'),
            ])
            ->orderBy('nama_gerai')
            ->get();

        $totalStokMakanan = 0;
        $totalMenuAktif = 0;

        $tenantSummaries = $approvedTenants->map(function (TenantProfile $tenant) use (&$totalStokMakanan, &$totalMenuAktif) {
            $activeFoods = $tenant->foods->filter(
                fn (Food $food) => $food->status === Food::STATUS_TERSEDIA && $food->stok > 0
            );

            $menuAktifCount = $activeFoods->count();
            $tenantTotalStok = (int) $activeFoods->sum('stok');
            $maxDiscount = (int) ($activeFoods->max(fn (Food $food) => $food->diskon_persen) ?? 0);
            $nearestDeadline = $activeFoods->sortBy('pickup_deadline')->first()?->pickup_deadline;

            $totalStokMakanan += $tenantTotalStok;
            $totalMenuAktif += $menuAktifCount;

            return [
                'tenant_id' => $tenant->id,
                'nama_gerai' => $tenant->nama_gerai,
                'lokasi_tenant' => $tenant->lokasi_tenant,
                'no_hp' => $tenant->user?->no_hp ?? '-',
                'menu_aktif_count' => $menuAktifCount,
                'total_menu_count' => $tenant->foods->count(),
                'total_stok' => $tenantTotalStok,
                'max_discount_percent' => $maxDiscount,
                'nearest_pickup_deadline' => $nearestDeadline?->toIso8601String(),
            ];
        })->values();

        $orderCounts = Order::query()
            ->selectRaw('status_pesanan, COUNT(*) as total')
            ->groupBy('status_pesanan')
            ->pluck('total', 'status_pesanan');

        $menunggu = (int) ($orderCounts[Order::STATUS_MENUNGGU] ?? 0);
        $diproses = (int) ($orderCounts[Order::STATUS_DIPROSES] ?? 0);
        $selesai = (int) ($orderCounts[Order::STATUS_SELESAI] ?? 0);
        $dibatalkan = (int) ($orderCounts[Order::STATUS_DIBATALKAN] ?? 0);
        $totalPesanan = $menunggu + $diproses + $selesai + $dibatalkan;

        $persentaseKeberhasilan = $totalPesanan > 0
            ? round(($selesai / $totalPesanan) * 100, 1)
            : 0.0;

        return response()->json([
            'message' => 'Data pemantauan sistem berhasil diambil.',
            'data' => [
                'statistik' => [
                    'stok_makanan' => $totalStokMakanan,
                    'menu_aktif' => $totalMenuAktif,
                    'total_pesanan' => $totalPesanan,
                    'persentase_keberhasilan' => $persentaseKeberhasilan,
                    'keberhasilan' => rtrim(rtrim(number_format($persentaseKeberhasilan, 1, '.', ''), '0'), '.').'%',
                    'jumlah_kantin' => $approvedTenants->count(),
                    'status_pesanan' => [
                        'menunggu' => $menunggu,
                        'diproses' => $diproses,
                        'selesai' => $selesai,
                        'dibatalkan' => $dibatalkan,
                    ],
                ],
                'tenants' => $tenantSummaries,
            ],
        ]);
    }

    /**
     * List all food items belonging to a specific tenant for Admin detail monitoring (FR-10).
     */
    public function tenantFoods(int $tenantId): JsonResponse
    {
        $tenant = TenantProfile::query()
            ->with([
                'user',
                'foods' => fn ($query) => $query
                    ->orderByRaw("CASE status WHEN 'tersedia' THEN 0 WHEN 'habis' THEN 1 ELSE 2 END")
                    ->orderBy('pickup_deadline'),
            ])
            ->find($tenantId);

        if (! $tenant) {
            return response()->json([
                'message' => 'Data tenant tidak ditemukan.',
            ], 404);
        }

        $activeFoods = $tenant->foods->filter(
            fn (Food $food) => $food->status === Food::STATUS_TERSEDIA && $food->stok > 0
        );

        $foodsPayload = $tenant->foods->map(function (Food $food) use ($tenant) {
            $imageUrl = $food->image_url;
            if ($imageUrl && ! str_starts_with($imageUrl, 'http://') && ! str_starts_with($imageUrl, 'https://')) {
                $imageUrl = asset('storage/'.ltrim($imageUrl, '/'));
            }

            return [
                'food_id' => $food->id,
                'tenant_id' => $tenant->id,
                'nama_gerai' => $tenant->nama_gerai,
                'nama' => $food->nama,
                'deskripsi' => $food->deskripsi,
                'kategori' => $food->kategori,
                'image_url' => $imageUrl,
                'harga' => $food->harga,
                'harga_diskon' => $food->harga_diskon,
                'diskon_persen' => $food->diskon_persen,
                'stok' => $food->stok,
                'pickup_deadline' => $food->pickup_deadline?->toIso8601String(),
                'status' => $food->status,
            ];
        })->values();

        return response()->json([
            'message' => 'Daftar menu tenant berhasil diambil.',
            'data' => [
                'tenant' => [
                    'tenant_id' => $tenant->id,
                    'nama_gerai' => $tenant->nama_gerai,
                    'lokasi_tenant' => $tenant->lokasi_tenant,
                    'approval_status' => $tenant->approval_status,
                    'no_hp' => $tenant->user?->no_hp ?? '-',
                    'nama_pemilik' => $tenant->user?->nama ?? '-',
                    'menu_aktif_count' => $activeFoods->count(),
                    'total_stok' => (int) $activeFoods->sum('stok'),
                    'max_discount_percent' => (int) ($activeFoods->max(fn (Food $food) => $food->diskon_persen) ?? 0),
                ],
                'foods' => $foodsPayload,
            ],
        ]);
    }
}
