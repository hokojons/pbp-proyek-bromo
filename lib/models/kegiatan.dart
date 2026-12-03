class Kegiatan {
  const Kegiatan({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.lokasi,
    required this.jadwal,
    required this.status,
    required this.syarat,
    required this.kontakPembuat,
    required this.kuotaTotal,
    required this.kuotaTerisi,
  });

  final String id;
  final String judul;
  final String kategori;
  final String lokasi;
  final String jadwal;
  final String status;
  final String syarat;
  final String kontakPembuat;
  final int kuotaTotal;
  final int kuotaTerisi;

  int get sisaSlot => (kuotaTotal - kuotaTerisi).clamp(0, kuotaTotal);

  bool get isClosed =>
      status == 'Penuh' || status == 'Selesai' || sisaSlot == 0;

  factory Kegiatan.fromJson(Map<String, dynamic> json) {
    return Kegiatan(
      id: (json['id'] ?? '').toString(),
      judul: (json['judul'] ?? '').toString(),
      kategori: (json['kategori'] ?? 'Voli').toString(),
      lokasi: (json['lokasi'] ?? '').toString(),
      jadwal: (json['jadwal'] ?? '').toString(),
      status: (json['status'] ?? 'Mencari').toString(),
      syarat: (json['syarat'] ?? '-').toString(),
      kontakPembuat: (json['kontak_pembuat'] ?? json['kontakPembuat'] ?? '-')
          .toString(),
      kuotaTotal: (json['kuota_total'] ?? json['kuotaTotal'] ?? 0) as int,
      kuotaTerisi: (json['kuota_terisi'] ?? json['kuotaTerisi'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'kategori': kategori,
      'lokasi': lokasi,
      'jadwal': jadwal,
      'status': status,
      'syarat': syarat,
      'kontak_pembuat': kontakPembuat,
      'kuota_total': kuotaTotal,
      'kuota_terisi': kuotaTerisi,
    };
  }
}
