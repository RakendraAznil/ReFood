<?php

namespace Tests\Feature;

use App\Models\TenantProfile;
use App\Models\User;
use Database\Seeders\AdminDemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AdminApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(AdminDemoSeeder::class);
    }

    public function test_unauthenticated_request_returns_401(): void
    {
        $this->getJson('/api/admin/monitoring/overview')
            ->assertStatus(401);

        $this->getJson('/api/admin/tenants')
            ->assertStatus(401);
    }

    public function test_non_admin_user_receives_403_forbidden(): void
    {
        $consumer = User::where('role', User::ROLE_KONSUMEN)->firstOrFail();
        Sanctum::actingAs($consumer);

        $this->getJson('/api/admin/monitoring/overview')
            ->assertStatus(403);

        $tenantUser = User::where('role', User::ROLE_TENANT)->firstOrFail();
        Sanctum::actingAs($tenantUser);

        $this->getJson('/api/admin/tenants')
            ->assertStatus(403);
    }

    public function test_admin_can_fetch_monitoring_overview_grouped_by_tenant(): void
    {
        $admin = User::where('role', User::ROLE_ADMIN)->firstOrFail();
        Sanctum::actingAs($admin);

        $response = $this->getJson('/api/admin/monitoring/overview');

        $response->assertOk()
            ->assertJsonStructure([
                'message',
                'data' => [
                    'statistik' => [
                        'stok_makanan',
                        'menu_aktif',
                        'total_pesanan',
                        'persentase_keberhasilan',
                        'keberhasilan',
                        'jumlah_kantin',
                        'status_pesanan' => [
                            'menunggu',
                            'diproses',
                            'selesai',
                            'dibatalkan',
                        ],
                    ],
                    'tenants' => [
                        '*' => [
                            'tenant_id',
                            'nama_gerai',
                            'lokasi_tenant',
                            'menu_aktif_count',
                            'total_stok',
                            'max_discount_percent',
                        ],
                    ],
                ],
            ]);

        $this->assertSame(4, $response->json('data.statistik.jumlah_kantin'));
        $this->assertCount(4, $response->json('data.tenants'));
        $this->assertSame(13, $response->json('data.statistik.total_pesanan'));
        $this->assertSame(2, $response->json('data.statistik.status_pesanan.menunggu'));
        $this->assertSame(3, $response->json('data.statistik.status_pesanan.diproses'));
        $this->assertSame(7, $response->json('data.statistik.status_pesanan.selesai'));
        $this->assertSame(1, $response->json('data.statistik.status_pesanan.dibatalkan'));
    }

    public function test_admin_can_fetch_tenant_food_details(): void
    {
        $admin = User::where('role', User::ROLE_ADMIN)->firstOrFail();
        $tenant = TenantProfile::where('nama_gerai', 'Warung Lestari')->firstOrFail();

        Sanctum::actingAs($admin);

        $response = $this->getJson("/api/admin/monitoring/tenants/{$tenant->id}/foods");

        $response->assertOk()
            ->assertJsonPath('data.tenant.nama_gerai', 'Warung Lestari')
            ->assertJsonCount(3, 'data.foods')
            ->assertJsonStructure([
                'data' => [
                    'tenant' => ['tenant_id', 'nama_gerai', 'lokasi_tenant', 'menu_aktif_count', 'total_stok'],
                    'foods' => [
                        '*' => [
                            'food_id',
                            'nama',
                            'kategori',
                            'harga',
                            'harga_diskon',
                            'diskon_persen',
                            'stok',
                            'pickup_deadline',
                            'status',
                        ],
                    ],
                ],
            ]);

        $this->getJson('/api/admin/monitoring/tenants/999999/foods')
            ->assertStatus(404);
    }

    public function test_admin_can_list_filter_and_view_tenant_registrations(): void
    {
        $admin = User::where('role', User::ROLE_ADMIN)->firstOrFail();
        Sanctum::actingAs($admin);

        $pendingResponse = $this->getJson('/api/admin/tenants?status=pending');
        $pendingResponse->assertOk()
            ->assertJsonPath('summary.pending', 2)
            ->assertJsonPath('summary.approved', 4)
            ->assertJsonPath('summary.rejected', 1)
            ->assertJsonCount(2, 'data');

        $pendingTenantId = $pendingResponse->json('data.0.tenant_id');

        $this->getJson("/api/admin/tenants/{$pendingTenantId}")
            ->assertOk()
            ->assertJsonStructure([
                'data' => [
                    'tenant_id',
                    'nama_gerai',
                    'lokasi_tenant',
                    'approval_status',
                    'pemilik' => ['nama', 'email', 'no_hp'],
                ],
            ]);
    }

    public function test_admin_can_approve_and_reject_tenant_registrations(): void
    {
        $admin = User::where('role', User::ROLE_ADMIN)->firstOrFail();
        $pendingTenants = TenantProfile::where('approval_status', TenantProfile::STATUS_PENDING)->get();
        $tenantToApprove = $pendingTenants[0];
        $tenantToReject = $pendingTenants[1];

        Sanctum::actingAs($admin);

        // Approve first pending tenant
        $this->patchJson("/api/admin/tenants/{$tenantToApprove->id}/approve")
            ->assertOk()
            ->assertJsonPath('data.approval_status', TenantProfile::STATUS_APPROVED);

        $this->assertDatabaseHas('tenant_profiles', [
            'id' => $tenantToApprove->id,
            'approval_status' => TenantProfile::STATUS_APPROVED,
        ]);

        // Re-approving an already approved tenant returns 422
        $this->patchJson("/api/admin/tenants/{$tenantToApprove->id}/approve")
            ->assertStatus(422);

        // Reject second pending tenant
        $this->patchJson("/api/admin/tenants/{$tenantToReject->id}/reject")
            ->assertOk()
            ->assertJsonPath('data.approval_status', TenantProfile::STATUS_REJECTED);

        $this->assertDatabaseHas('tenant_profiles', [
            'id' => $tenantToReject->id,
            'approval_status' => TenantProfile::STATUS_REJECTED,
        ]);

        // Overview connected canteens count increased from 4 to 5
        $this->getJson('/api/admin/monitoring/overview')
            ->assertOk()
            ->assertJsonPath('data.statistik.jumlah_kantin', 5);
    }

    public function test_admin_can_list_and_filter_users(): void
    {
        $admin = User::where('role', User::ROLE_ADMIN)->firstOrFail();
        Sanctum::actingAs($admin);

        $this->getJson('/api/admin/users')
            ->assertOk()
            ->assertJsonPath('summary.total_tenant', 7)
            ->assertJsonPath('summary.total_konsumen', 4)
            ->assertJsonPath('summary.total_semua', 11);

        $this->getJson('/api/admin/users?role=konsumen&search=Andi')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.nama', 'Andi Wijaya');
    }
}
