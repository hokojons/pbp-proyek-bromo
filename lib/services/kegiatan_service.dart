import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/kegiatan.dart';

class KegiatanService {
  // Isi lewat --dart-define=API_BASE_URL=http://localhost:8080 saat backend aktif.
  static const String _baseUrl = String.fromEnvironment('API_BASE_URL');

  static final ValueNotifier<int> refreshNotifier = ValueNotifier<int>(0);

  // shortcut: data lokal sementara saat API_BASE_URL kosong, hapus saat backend siap.
  static final List<Kegiatan> _mockData = [
    const Kegiatan(
      id: '1',
      judul: 'Sparing Voli Akhir Pekan',
      kategori: 'Voli',
      lokasi: 'GOR Bromo',
      jadwal: 'Sabtu, 16:00 WIB',
      status: 'Mencari',
      syarat: 'Minimal 6 pemain, level menengah',
      kontakPembuat: '0812-3456-7890 (Rafael)',
      kuotaTotal: 12,
      kuotaTerisi: 8,
    ),
    const Kegiatan(
      id: '2',
      judul: 'Basket 5v5 Malam',
      kategori: 'Basket',
      lokasi: 'Lapangan Kampus',
      jadwal: 'Minggu, 19:30 WIB',
      status: 'Mencari',
      syarat: 'Bawa jersey terang & gelap',
      kontakPembuat: '0813-9876-5432 (Jeremy)',
      kuotaTotal: 10,
      kuotaTerisi: 7,
    ),
    const Kegiatan(
      id: '3',
      judul: 'Voli Santai Jumat Sore',
      kategori: 'Voli',
      lokasi: 'Lapangan Cempaka',
      jadwal: 'Jumat, 17:00 WIB',
      status: 'Penuh',
      syarat: 'Terbuka untuk pemula',
      kontakPembuat: '0856-1122-3344 (Komunitas Bromo)',
      kuotaTotal: 12,
      kuotaTerisi: 12,
    ),
  ];

  Future<List<Kegiatan>> fetchAll() async {
    if (_baseUrl.isEmpty) return List<Kegiatan>.unmodifiable(_mockData);

    final response = await http
        .get(Uri.parse('$_baseUrl/kegiatan'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    final List<dynamic> list =
        decoded is List ? decoded : (decoded['data'] as List<dynamic>? ?? []);
    return list
        .map((item) => Kegiatan.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Kegiatan> fetchById(String id) async {
    if (_baseUrl.isEmpty) {
      return _mockData.firstWhere(
        (item) => item.id == id,
        orElse: () => throw Exception('Kegiatan tidak ditemukan'),
      );
    }

    final response = await http
        .get(Uri.parse('$_baseUrl/kegiatan/$id'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat detail (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final data = (decoded['data'] is Map<String, dynamic>)
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    return Kegiatan.fromJson(data);
  }

  Future<Kegiatan> create(Kegiatan kegiatan) async {
    if (_baseUrl.isEmpty) {
      final created = Kegiatan(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        judul: kegiatan.judul,
        kategori: kegiatan.kategori,
        lokasi: kegiatan.lokasi,
        jadwal: kegiatan.jadwal,
        status: kegiatan.status,
        syarat: kegiatan.syarat,
        kontakPembuat: kegiatan.kontakPembuat,
        kuotaTotal: kegiatan.kuotaTotal,
        kuotaTerisi: kegiatan.kuotaTerisi,
      );
      _mockData.insert(0, created);
      refreshNotifier.value++;
      return created;
    }

    final response = await http
        .post(
          Uri.parse('$_baseUrl/kegiatan'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(kegiatan.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Gagal menyimpan ajakan (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final data = (decoded['data'] is Map<String, dynamic>)
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    final created = Kegiatan.fromJson(data);
    refreshNotifier.value++;
    return created;
  }
}
