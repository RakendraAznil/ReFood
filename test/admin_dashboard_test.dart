import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refood/controllers/dashboard_controller_admin.dart';
import 'package:refood/controllers/pengguna_controller_admin.dart';
import 'package:refood/services/admin_api_service.dart';
import 'package:refood/views/admin/tenant_menu_detail_page.dart';
import 'package:refood/views/dashboard_page_admin.dart';
import 'package:refood/views/pengguna_page_admin.dart';

class _FakeAdminApiService extends AdminApiService {
  _FakeAdminApiService() : super(baseUrl: 'http://fake.local/api');

  bool approvedCalled = false;
  String tenantStatus = 'pending';

  @override
  Future<Map<String, dynamic>> fetchMonitoringOverview() async {
    return {
      'message': 'OK',
      'data': {
        'statistik': {
          'stok_makanan': 23,
          'menu_aktif': 3,
          'total_pesanan': 10,
          'persentase_keberhasilan': 80.0,
          'keberhasilan': '80%',
          'jumlah_kantin': 1,
          'status_pesanan': {
            'menunggu': 1,
            'diproses': 1,
            'selesai': 8,
            'dibatalkan': 0,
          },
        },
        'tenants': [
          {
            'tenant_id': 1,
            'nama_gerai': 'Warung Lestari',
            'lokasi_tenant': 'Kantin TULT Lt. 1',
            'no_hp': '081234567801',
            'menu_aktif_count': 3,
            'total_menu_count': 3,
            'total_stok': 23,
            'max_discount_percent': 50,
            'nearest_pickup_deadline': DateTime.now()
                .add(const Duration(hours: 1))
                .toIso8601String(),
          },
        ],
      },
    };
  }

  @override
  Future<Map<String, dynamic>> fetchTenantFoods(int tenantId) async {
    return {
      'message': 'OK',
      'data': {
        'tenant': {
          'tenant_id': tenantId,
          'nama_gerai': 'Warung Lestari',
          'lokasi_tenant': 'Kantin TULT Lt. 1',
          'no_hp': '081234567801',
          'menu_aktif_count': 1,
          'total_menu_count': 1,
          'total_stok': 5,
          'max_discount_percent': 50,
        },
        'foods': [
          {
            'food_id': 10,
            'tenant_id': tenantId,
            'nama_gerai': 'Warung Lestari',
            'nama': 'Risol Mayo Ayam',
            'deskripsi': 'Risol isi ayam suwir.',
            'kategori': 'Roti/Kue',
            'image_url': null,
            'harga': 2000,
            'harga_diskon': 1000,
            'diskon_persen': 50,
            'stok': 5,
            'pickup_deadline': DateTime.now()
                .add(const Duration(hours: 1))
                .toIso8601String(),
            'status': 'tersedia',
          },
        ],
      },
    };
  }

  @override
  Future<Map<String, dynamic>> fetchTenants({
    String? status,
    String? search,
  }) async {
    final bool matches = status == null || status == tenantStatus;
    return {
      'message': 'OK',
      'summary': {
        'total': 1,
        'pending': tenantStatus == 'pending' ? 1 : 0,
        'approved': tenantStatus == 'approved' ? 1 : 0,
        'rejected': tenantStatus == 'rejected' ? 1 : 0,
      },
      'data': matches
          ? [
              {
                'tenant_id': 5,
                'user_id': 10,
                'nama_gerai': 'Bakso Mas Jaya',
                'lokasi_tenant': 'Kantin FIT Belakang',
                'approval_status': tenantStatus,
                'approved_at': tenantStatus == 'approved'
                    ? DateTime.now().toIso8601String()
                    : null,
                'created_at': DateTime.now().toIso8601String(),
                'jumlah_menu': 0,
                'pemilik': {
                  'nama': 'Mas Jaya',
                  'email': 'baksomasjaya@refood.ac.id',
                  'no_hp': '081234567805',
                },
              },
            ]
          : <Map<String, dynamic>>[],
    };
  }

  @override
  Future<Map<String, dynamic>> approveTenant(int tenantId) async {
    approvedCalled = true;
    tenantStatus = 'approved';
    return {'message': 'Tenant Bakso Mas Jaya berhasil disetujui.'};
  }

  @override
  Future<Map<String, dynamic>> fetchUsers({
    String? role,
    String? search,
  }) async {
    return {
      'message': 'OK',
      'summary': {'total_semua': 1, 'total_tenant': 1, 'total_konsumen': 0},
      'data': [
        {
          'user_id': 10,
          'nama': 'Bakso Mas Jaya',
          'email': 'baksomasjaya@refood.ac.id',
          'no_hp': '081234567805',
          'role': 'Tenant',
          'aktif': tenantStatus == 'approved',
          'approval_status': tenantStatus,
          'lokasi_tenant': 'Kantin FIT Belakang',
        },
      ],
    };
  }
}

void main() {
  testWidgets(
    'DashboardPage groups monitoring by tenant and opens tenant food detail page',
    (WidgetTester tester) async {
      final api = _FakeAdminApiService();
      final controller = DashboardController(apiService: api);

      await tester.pumpWidget(
        MaterialApp(home: DashboardPage(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pemantauan Sistem'), findsOneWidget);
      expect(find.text('Admin Live'), findsOneWidget);
      expect(find.text('3 Menu Aktif'), findsAtLeastNWidgets(1));
      expect(find.text('80% Keberhasilan'), findsOneWidget);
      expect(find.text('Warung Lestari'), findsOneWidget);
      expect(find.text('Diskon s.d. 50%'), findsOneWidget);

      await tester.tap(find.text('Warung Lestari'));
      await tester.pumpAndSettle();

      expect(find.byType(TenantMenuDetailPage), findsOneWidget);
      expect(find.text('Risol Mayo Ayam'), findsOneWidget);
      expect(find.text('Diskon 50%'), findsOneWidget);
      expect(find.textContaining('Ambil s.d.'), findsOneWidget);
    },
  );

  testWidgets('PenggunaPage allows admin to approve pending tenant', (
    WidgetTester tester,
  ) async {
    final api = _FakeAdminApiService();
    final controller = PenggunaController(apiService: api);

    await tester.pumpWidget(
      MaterialApp(home: PenggunaPage(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Verifikasi Tenant'), findsOneWidget);
    expect(find.text('Bakso Mas Jaya'), findsOneWidget);
    expect(find.text('081234567805'), findsOneWidget);

    await tester.tap(find.text('Setujui'));
    await tester.pumpAndSettle();

    // Konfirmasi pada AlertDialog
    expect(find.text('Setujui Tenant?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Setujui').last);
    await tester.pumpAndSettle();

    expect(api.approvedCalled, isTrue);
    expect(find.text('Tidak ada data tenant pada status ini.'), findsOneWidget);
  });
}
