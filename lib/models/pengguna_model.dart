class Pengguna {
  String nama;
  String email;
  String role;
  bool aktif;
  String? noHp;
  String? approvalStatus;
  String? lokasiTenant;

  Pengguna({
    required this.nama,
    required this.email,
    required this.role,
    required this.aktif,
    this.noHp,
    this.approvalStatus,
    this.lokasiTenant,
  });

  factory Pengguna.fromJson(Map<String, dynamic> json) {
    return Pengguna(
      nama: (json['nama'] as String?) ?? '-',
      email: (json['email'] as String?) ?? '-',
      role: (json['role'] as String?) ?? 'Konsumen',
      aktif: (json['aktif'] as bool?) ?? true,
      noHp: json['no_hp'] as String?,
      approvalStatus: json['approval_status'] as String?,
      lokasiTenant: json['lokasi_tenant'] as String?,
    );
  }
}
