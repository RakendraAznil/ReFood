<?php

namespace Database\Seeders;

use App\Models\Food;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\TenantProfile;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class AdminDemoSeeder extends Seeder
{
    /**
     * Seed realistic ReFood data for Admin Technical monitoring & verification.
     */
    public function run(): void
    {
        // 1. Admin Teknis
        User::create([
            'nama' => 'Admin Teknis ReFood',
            'email' => 'admin@refood.ac.id',
            'password' => Hash::make('password123'),
            'no_hp' => '081200000001',
            'role' => User::ROLE_ADMIN,
        ]);

        // 2. Konsumen
        $consumers = collect([
            [
                'nama' => 'Andi Wijaya',
                'email' => 'andi.wijaya@student.ac.id',
                'no_hp' => '081311112201',
            ],
            [
                'nama' => 'Siti Rahma',
                'email' => 'siti.rahma@student.ac.id',
                'no_hp' => '081311112202',
            ],
            [
                'nama' => 'Budi Santoso',
                'email' => 'budi.s@student.ac.id',
                'no_hp' => '081311112203',
            ],
            [
                'nama' => 'Nadia Putri',
                'email' => 'nadia.putri@student.ac.id',
                'no_hp' => '081311112204',
            ],
        ])->map(fn (array $data) => User::create([
            'nama' => $data['nama'],
            'email' => $data['email'],
            'password' => Hash::make('password123'),
            'no_hp' => $data['no_hp'],
            'role' => User::ROLE_KONSUMEN,
        ]));

        // 3. Tenants (4 Approved, 2 Pending, 1 Rejected)
        $tenantDefinitions = [
            [
                'nama' => 'Ibu Lestari',
                'email' => 'kantin.tult@refood.ac.id',
                'no_hp' => '081234567801',
                'nama_gerai' => 'Warung Lestari',
                'lokasi_tenant' => 'Kantin TULT Lt. 1',
                'approval_status' => TenantProfile::STATUS_APPROVED,
                'foods' => [
                    [
                        'nama' => 'Risol Mayo Ayam',
                        'deskripsi' => 'Risol isi ayam suwir, telur, dan mayo segar.',
                        'kategori' => 'Roti/Kue',
                        'harga' => 2000,
                        'harga_diskon' => 1000,
                        'stok' => 5,
                        'pickup_hours' => 1,
                        'status' => Food::STATUS_TERSEDIA,
                    ],
                    [
                        'nama' => 'Nasi Goreng Kampung',
                        'deskripsi' => 'Nasi goreng bumbu kampung dengan telur dadar dan kerupuk.',
                        'kategori' => 'Makanan',
                        'harga' => 15000,
                        'harga_diskon' => 9500,
                        'stok' => 8,
                        'pickup_hours' => 2,
                        'status' => Food::STATUS_TERSEDIA,
                    ],
                    [
                        'nama' => 'Es Teh Manis Jumbo',
                        'deskripsi' => 'Teh melati manis segar ukuran jumbo.',
                        'kategori' => 'Minuman',
                        'harga' => 5000,
                        'harga_diskon' => 3500,
                        'stok' => 10,
                        'pickup_hours' => 3,
                        'status' => Food::STATUS_TERSEDIA,
                    ],
                ],
            ],
            [
                'nama' => 'Pak Hendra',
                'email' => 'asramaputra@refood.ac.id',
                'no_hp' => '081234567802',
                'nama_gerai' => 'Kantin Asrama Putra',
                'lokasi_tenant' => 'Gedung Asrama Putra',
                'approval_status' => TenantProfile::STATUS_APPROVED,
                'foods' => [
                    [
                        'nama' => 'Nasi Ayam Serundeng',
                        'deskripsi' => 'Nasi hangat dengan ayam goreng serundeng dan sambal terasi.',
                        'kategori' => 'Makanan',
                        'harga' => 12000,
                        'harga_diskon' => 8000,
                        'stok' => 12,
                        'pickup_hours' => 2,
                        'status' => Food::STATUS_TERSEDIA,
                    ],
                    [
                        'nama' => 'Soto Ayam Lamongan',
                        'deskripsi' => 'Soto ayam kuah kuning lengkap dengan koya dan bihun.',
                        'kategori' => 'Makanan',
                        'harga' => 15000,
                        'harga_diskon' => 9000,
                        'stok' => 6,
                        'pickup_hours' => 1,
                        'status' => Food::STATUS_TERSEDIA,
                    ],
                ],
            ],
            [
                'nama' => 'Raka Pratama',
                'email' => 'kedaikopi@refood.ac.id',
                'no_hp' => '081234567803',
                'nama_gerai' => 'Kedai Kopi Kampus',
                'lokasi_tenant' => 'Selasar Gedung F',
                'approval_status' => TenantProfile::STATUS_APPROVED,
                'foods' => [
                    [
                        'nama' => 'Kopi Susu Gula Aren',
                        'deskripsi' => 'Espresso arabika dengan susu segar dan gula aren organik.',
                        'kategori' => 'Minuman',
                        'harga' => 13000,
                        'harga_diskon' => 10000,
                        'stok' => 8,
                        'pickup_hours' => 3,
                        'status' => Food::STATUS_TERSEDIA,
                    ],
                    [
                        'nama' => 'Croissant Butter',
                        'deskripsi' => 'Croissant renyah panggang pagi ini, masih sangat layak konsumsi.',
                        'kategori' => 'Roti/Kue',
                        'harga' => 16000,
                        'harga_diskon' => 8000,
                        'stok' => 4,
                        'pickup_hours' => 1,
                        'status' => Food::STATUS_TERSEDIA,
                    ],
                    [
                        'nama' => 'Matcha Latte Dingin',
                        'deskripsi' => 'Minuman matcha Jepang dengan susu full cream.',
                        'kategori' => 'Minuman',
                        'harga' => 15000,
                        'harga_diskon' => 10500,
                        'stok' => 7,
                        'pickup_hours' => 2,
                        'status' => Food::STATUS_TERSEDIA,
                    ],
                ],
            ],
            [
                'nama' => 'Ibu Sri Wahyuni',
                'email' => 'busri.kantin@refood.ac.id',
                'no_hp' => '081234567804',
                'nama_gerai' => 'Kantin Bu Sri',
                'lokasi_tenant' => 'Kantin Teknik Lt. 2',
                'approval_status' => TenantProfile::STATUS_APPROVED,
                'foods' => [
                    [
                        'nama' => 'Gado-Gado Spesial',
                        'deskripsi' => 'Sayuran segar dengan lontong, telur rebus, dan saus kacang.',
                        'kategori' => 'Makanan',
                        'harga' => 14000,
                        'harga_diskon' => 8000,
                        'stok' => 9,
                        'pickup_hours' => 2,
                        'status' => Food::STATUS_TERSEDIA,
                    ],
                    [
                        'nama' => 'Donat Kentang Isi 3',
                        'deskripsi' => 'Paket 3 donat kentang empuk topping gula halus dan meses.',
                        'kategori' => 'Roti/Kue',
                        'harga' => 12000,
                        'harga_diskon' => 6000,
                        'stok' => 5,
                        'pickup_hours' => 1,
                        'status' => Food::STATUS_TERSEDIA,
                    ],
                ],
            ],
            // Pending tenants for Admin verification testing
            [
                'nama' => 'Mas Jaya',
                'email' => 'baksomasjaya@refood.ac.id',
                'no_hp' => '081234567805',
                'nama_gerai' => 'Bakso Mas Jaya',
                'lokasi_tenant' => 'Kantin FIT Belakang',
                'approval_status' => TenantProfile::STATUS_PENDING,
                'foods' => [],
            ],
            [
                'nama' => 'Dinda Kartika',
                'email' => 'rotibakar@refood.ac.id',
                'no_hp' => '081234567806',
                'nama_gerai' => 'Roti Bakar Mahasiswa',
                'lokasi_tenant' => 'Area Parkir Gedung G',
                'approval_status' => TenantProfile::STATUS_PENDING,
                'foods' => [],
            ],
            // Rejected tenant
            [
                'nama' => 'Doni Saputra',
                'email' => 'cemilankilat@refood.ac.id',
                'no_hp' => '081234567807',
                'nama_gerai' => 'Stan Cemilan Kilat',
                'lokasi_tenant' => 'Kios Luar Gerbang Selatan',
                'approval_status' => TenantProfile::STATUS_REJECTED,
                'foods' => [],
            ],
        ];

        $approvedTenants = [];

        foreach ($tenantDefinitions as $def) {
            $user = User::create([
                'nama' => $def['nama'],
                'email' => $def['email'],
                'password' => Hash::make('password123'),
                'no_hp' => $def['no_hp'],
                'role' => User::ROLE_TENANT,
            ]);

            $tenant = TenantProfile::create([
                'user_id' => $user->id,
                'nama_gerai' => $def['nama_gerai'],
                'lokasi_tenant' => $def['lokasi_tenant'],
                'approval_status' => $def['approval_status'],
                'approved_at' => $def['approval_status'] === TenantProfile::STATUS_APPROVED
                    ? now()->subDays(rand(1, 10))
                    : null,
            ]);

            $createdFoods = [];
            foreach ($def['foods'] as $foodDef) {
                $createdFoods[] = Food::create([
                    'tenant_id' => $tenant->id,
                    'nama' => $foodDef['nama'],
                    'deskripsi' => $foodDef['deskripsi'],
                    'kategori' => $foodDef['kategori'],
                    'image_url' => null,
                    'harga' => $foodDef['harga'],
                    'harga_diskon' => $foodDef['harga_diskon'],
                    'stok' => $foodDef['stok'],
                    'pickup_deadline' => now()->addHours($foodDef['pickup_hours'])->setMinute(0)->setSecond(0),
                    'status' => $foodDef['status'],
                ]);
            }

            if ($def['approval_status'] === TenantProfile::STATUS_APPROVED) {
                $approvedTenants[] = ['tenant' => $tenant, 'foods' => $createdFoods];
            }
        }

        // 4. Multi-item sample orders across all statuses
        $orderPlans = [
            ['status' => Order::STATUS_MENUNGGU, 'tenantIdx' => 0, 'consumerIdx' => 0, 'code' => 'RF-1001'],
            ['status' => Order::STATUS_MENUNGGU, 'tenantIdx' => 1, 'consumerIdx' => 1, 'code' => 'RF-1002'],
            ['status' => Order::STATUS_DIPROSES, 'tenantIdx' => 2, 'consumerIdx' => 2, 'code' => 'RF-1003'],
            ['status' => Order::STATUS_DIPROSES, 'tenantIdx' => 0, 'consumerIdx' => 3, 'code' => 'RF-1004'],
            ['status' => Order::STATUS_DIPROSES, 'tenantIdx' => 3, 'consumerIdx' => 0, 'code' => 'RF-1005'],
            ['status' => Order::STATUS_SELESAI, 'tenantIdx' => 0, 'consumerIdx' => 1, 'code' => 'RF-1006'],
            ['status' => Order::STATUS_SELESAI, 'tenantIdx' => 1, 'consumerIdx' => 2, 'code' => 'RF-1007'],
            ['status' => Order::STATUS_SELESAI, 'tenantIdx' => 2, 'consumerIdx' => 3, 'code' => 'RF-1008'],
            ['status' => Order::STATUS_SELESAI, 'tenantIdx' => 3, 'consumerIdx' => 0, 'code' => 'RF-1009'],
            ['status' => Order::STATUS_SELESAI, 'tenantIdx' => 0, 'consumerIdx' => 2, 'code' => 'RF-1010'],
            ['status' => Order::STATUS_SELESAI, 'tenantIdx' => 1, 'consumerIdx' => 3, 'code' => 'RF-1011'],
            ['status' => Order::STATUS_SELESAI, 'tenantIdx' => 2, 'consumerIdx' => 0, 'code' => 'RF-1012'],
            ['status' => Order::STATUS_DIBATALKAN, 'tenantIdx' => 3, 'consumerIdx' => 1, 'code' => 'RF-1013'],
        ];

        foreach ($orderPlans as $plan) {
            $bundle = $approvedTenants[$plan['tenantIdx']];
            /** @var TenantProfile $tenant */
            $tenant = $bundle['tenant'];
            /** @var Food[] $foods */
            $foods = $bundle['foods'];
            $consumer = $consumers[$plan['consumerIdx']];

            $selectedFoods = array_slice($foods, 0, min(2, count($foods)));
            $totalHarga = 0;

            $order = Order::create([
                'consumer_id' => $consumer->id,
                'tenant_id' => $tenant->id,
                'ticket_code' => $plan['code'],
                'total_harga' => 0,
                'payment_status' => $plan['status'] === Order::STATUS_DIBATALKAN
                    ? Order::PAYMENT_BELUM_BAYAR
                    : Order::PAYMENT_LUNAS,
                'status_pesanan' => $plan['status'],
            ]);

            foreach ($selectedFoods as $idx => $food) {
                $qty = $idx === 0 ? 2 : 1;
                $subtotal = $food->harga_diskon * $qty;
                $totalHarga += $subtotal;

                OrderItem::create([
                    'order_id' => $order->id,
                    'food_id' => $food->id,
                    'jumlah' => $qty,
                    'harga_satuan' => $food->harga_diskon,
                    'subtotal' => $subtotal,
                ]);
            }

            $order->update(['total_harga' => $totalHarga]);
        }
    }
}
