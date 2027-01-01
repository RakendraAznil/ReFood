class Statistik {
  int stokMakanan;
  int menuAktif;
  int totalPesanan;
  String keberhasilan;
  int menunggu;
  int diproses;
  int selesai;
  int batal;
  int jumlahKantin;

  Statistik({
    required this.stokMakanan,
    required this.menuAktif,
    required this.totalPesanan,
    required this.keberhasilan,
    required this.menunggu,
    required this.diproses,
    required this.selesai,
    required this.batal,
    required this.jumlahKantin,
  });

  factory Statistik.empty() {
    return Statistik(
      stokMakanan: 0,
      menuAktif: 0,
      totalPesanan: 0,
      keberhasilan: '0%',
      menunggu: 0,
      diproses: 0,
      selesai: 0,
      batal: 0,
      jumlahKantin: 0,
    );
  }

  factory Statistik.fromJson(Map<String, dynamic> json) {
    final statusPesanan =
        (json['status_pesanan'] as Map<String, dynamic>?) ??
        <String, dynamic>{};

    return Statistik(
      stokMakanan: (json['stok_makanan'] as num?)?.toInt() ?? 0,
      menuAktif: (json['menu_aktif'] as num?)?.toInt() ?? 0,
      totalPesanan: (json['total_pesanan'] as num?)?.toInt() ?? 0,
      keberhasilan: (json['keberhasilan'] as String?) ?? '0%',
      menunggu: (statusPesanan['menunggu'] as num?)?.toInt() ?? 0,
      diproses: (statusPesanan['diproses'] as num?)?.toInt() ?? 0,
      selesai: (statusPesanan['selesai'] as num?)?.toInt() ?? 0,
      batal: (statusPesanan['dibatalkan'] as num?)?.toInt() ?? 0,
      jumlahKantin: (json['jumlah_kantin'] as num?)?.toInt() ?? 0,
    );
  }
}
