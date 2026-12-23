class AdminTenantRegistration {
  const AdminTenantRegistration({
    required this.tenantId,
    required this.userId,
    required this.namaGerai,
    required this.lokasiTenant,
    required this.approvalStatus,
    required this.namaPemilik,
    required this.email,
    required this.noHp,
    required this.jumlahMenu,
    this.approvedAt,
    this.createdAt,
  });

  final int tenantId;
  final int userId;
  final String namaGerai;
  final String lokasiTenant;
  final String approvalStatus;
  final String namaPemilik;
  final String email;
  final String noHp;
  final int jumlahMenu;
  final DateTime? approvedAt;
  final DateTime? createdAt;

  bool get isPending => approvalStatus == 'pending';
  bool get isApproved => approvalStatus == 'approved';
  bool get isRejected => approvalStatus == 'rejected';

  factory AdminTenantRegistration.fromJson(Map<String, dynamic> json) {
    final pemilik =
        (json['pemilik'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    return AdminTenantRegistration(
      tenantId: (json['tenant_id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      namaGerai: (json['nama_gerai'] as String?) ?? '-',
      lokasiTenant: (json['lokasi_tenant'] as String?) ?? '-',
      approvalStatus: (json['approval_status'] as String?) ?? 'pending',
      namaPemilik: (pemilik['nama'] as String?) ?? '-',
      email: (pemilik['email'] as String?) ?? '-',
      noHp: (pemilik['no_hp'] as String?) ?? '-',
      jumlahMenu: (json['jumlah_menu'] as num?)?.toInt() ?? 0,
      approvedAt: json['approved_at'] != null
          ? DateTime.tryParse(json['approved_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}

class AdminTenantSummary {
  const AdminTenantSummary({
    required this.total,
    required this.pending,
    required this.approved,
    required this.rejected,
  });

  final int total;
  final int pending;
  final int approved;
  final int rejected;

  factory AdminTenantSummary.empty() =>
      const AdminTenantSummary(total: 0, pending: 0, approved: 0, rejected: 0);

  factory AdminTenantSummary.fromJson(Map<String, dynamic> json) {
    return AdminTenantSummary(
      total: (json['total'] as num?)?.toInt() ?? 0,
      pending: (json['pending'] as num?)?.toInt() ?? 0,
      approved: (json['approved'] as num?)?.toInt() ?? 0,
      rejected: (json['rejected'] as num?)?.toInt() ?? 0,
    );
  }
}

class AdminTenantListResult {
  const AdminTenantListResult({required this.summary, required this.tenants});

  final AdminTenantSummary summary;
  final List<AdminTenantRegistration> tenants;

  factory AdminTenantListResult.fromJson(Map<String, dynamic> json) {
    final summaryJson =
        (json['summary'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final dataJson = (json['data'] as List<dynamic>?) ?? <dynamic>[];

    return AdminTenantListResult(
      summary: AdminTenantSummary.fromJson(summaryJson),
      tenants: dataJson
          .whereType<Map<String, dynamic>>()
          .map(AdminTenantRegistration.fromJson)
          .toList(),
    );
  }
}
