import 'statistik_model.dart';

class TenantMonitoringSummary {
  const TenantMonitoringSummary({
    required this.tenantId,
    required this.namaGerai,
    required this.lokasiTenant,
    required this.noHp,
    required this.menuAktifCount,
    required this.totalMenuCount,
    required this.totalStok,
    required this.maxDiscountPercent,
    this.nearestPickupDeadline,
  });

  final int tenantId;
  final String namaGerai;
  final String lokasiTenant;
  final String noHp;
  final int menuAktifCount;
  final int totalMenuCount;
  final int totalStok;
  final int maxDiscountPercent;
  final DateTime? nearestPickupDeadline;

  factory TenantMonitoringSummary.fromJson(Map<String, dynamic> json) {
    return TenantMonitoringSummary(
      tenantId: (json['tenant_id'] as num?)?.toInt() ?? 0,
      namaGerai: (json['nama_gerai'] as String?) ?? '-',
      lokasiTenant: (json['lokasi_tenant'] as String?) ?? '-',
      noHp: (json['no_hp'] as String?) ?? '-',
      menuAktifCount: (json['menu_aktif_count'] as num?)?.toInt() ?? 0,
      totalMenuCount: (json['total_menu_count'] as num?)?.toInt() ?? 0,
      totalStok: (json['total_stok'] as num?)?.toInt() ?? 0,
      maxDiscountPercent: (json['max_discount_percent'] as num?)?.toInt() ?? 0,
      nearestPickupDeadline: json['nearest_pickup_deadline'] != null
          ? DateTime.tryParse(json['nearest_pickup_deadline'] as String)
          : null,
    );
  }
}

class AdminMonitoringOverview {
  const AdminMonitoringOverview({
    required this.statistik,
    required this.tenants,
  });

  final Statistik statistik;
  final List<TenantMonitoringSummary> tenants;

  factory AdminMonitoringOverview.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    final statistikJson =
        (data['statistik'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final tenantsJson = (data['tenants'] as List<dynamic>?) ?? <dynamic>[];

    return AdminMonitoringOverview(
      statistik: Statistik.fromJson(statistikJson),
      tenants: tenantsJson
          .whereType<Map<String, dynamic>>()
          .map(TenantMonitoringSummary.fromJson)
          .toList(),
    );
  }
}

class AdminFoodItem {
  const AdminFoodItem({
    required this.foodId,
    required this.tenantId,
    required this.namaGerai,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.hargaDiskon,
    required this.diskonPersen,
    required this.stok,
    required this.status,
    this.deskripsi,
    this.imageUrl,
    this.pickupDeadline,
  });

  final int foodId;
  final int tenantId;
  final String namaGerai;
  final String nama;
  final String? deskripsi;
  final String kategori;
  final String? imageUrl;
  final int harga;
  final int hargaDiskon;
  final int diskonPersen;
  final int stok;
  final DateTime? pickupDeadline;
  final String status;

  factory AdminFoodItem.fromJson(Map<String, dynamic> json) {
    return AdminFoodItem(
      foodId: (json['food_id'] as num?)?.toInt() ?? 0,
      tenantId: (json['tenant_id'] as num?)?.toInt() ?? 0,
      namaGerai: (json['nama_gerai'] as String?) ?? '-',
      nama: (json['nama'] as String?) ?? '-',
      deskripsi: json['deskripsi'] as String?,
      kategori: (json['kategori'] as String?) ?? 'Makanan',
      imageUrl: json['image_url'] as String?,
      harga: (json['harga'] as num?)?.toInt() ?? 0,
      hargaDiskon: (json['harga_diskon'] as num?)?.toInt() ?? 0,
      diskonPersen: (json['diskon_persen'] as num?)?.toInt() ?? 0,
      stok: (json['stok'] as num?)?.toInt() ?? 0,
      pickupDeadline: json['pickup_deadline'] != null
          ? DateTime.tryParse(json['pickup_deadline'] as String)
          : null,
      status: (json['status'] as String?) ?? 'tersedia',
    );
  }
}

class AdminTenantFoodsResult {
  const AdminTenantFoodsResult({
    required this.tenant,
    required this.foods,
  });

  final TenantMonitoringSummary tenant;
  final List<AdminFoodItem> foods;

  factory AdminTenantFoodsResult.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    final tenantJson =
        (data['tenant'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final foodsJson = (data['foods'] as List<dynamic>?) ?? <dynamic>[];

    return AdminTenantFoodsResult(
      tenant: TenantMonitoringSummary.fromJson(tenantJson),
      foods: foodsJson
          .whereType<Map<String, dynamic>>()
          .map(AdminFoodItem.fromJson)
          .toList(),
    );
  }
}
