import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Kartu #9 (B-10): profil dan tema disimpan di perangkat, jadi tetap ada saat aplikasi
// ditutup dan tampil walau perangkat offline.
const pilihanOlahraga = ['Voli', 'Basket']; // B-11: hanya Voli dan Basket

class Pengaturan extends ChangeNotifier {
  Pengaturan(this._prefs);

  final SharedPreferences _prefs;

  static const _kunciTema = 'tema_gelap';
  static const _kunciNama = 'profil_nama';
  static const _kunciKontak = 'profil_kontak';
  static const _kunciOlahraga = 'profil_olahraga';

  // Dipanggil sebelum runApp, supaya tema yang tersimpan sudah dipakai di layar pertama.
  static Future<Pengaturan> muat() async =>
      Pengaturan(await SharedPreferences.getInstance());

  // null berarti belum pernah dipilih: ikuti tema sistem.
  bool? get _gelap => _prefs.getBool(_kunciTema);
  bool get gelap => _gelap ?? false;
  ThemeMode get modeTema => switch (_gelap) {
    null => ThemeMode.system,
    true => ThemeMode.dark,
    false => ThemeMode.light,
  };

  Future<void> ubahTema(bool gelap) async {
    await _prefs.setBool(_kunciTema, gelap);
    notifyListeners();
  }

  String get nama => _prefs.getString(_kunciNama) ?? '';
  String get kontak => _prefs.getString(_kunciKontak) ?? '';
  String? get olahraga => _prefs.getString(_kunciOlahraga);
  bool get profilTerisi => nama.isNotEmpty;

  Future<void> simpanProfil({
    required String nama,
    required String kontak,
    required String? olahraga,
  }) async {
    await _prefs.setString(_kunciNama, nama.trim());
    await _prefs.setString(_kunciKontak, kontak.trim());
    if (olahraga == null) {
      await _prefs.remove(_kunciOlahraga);
    } else {
      await _prefs.setString(_kunciOlahraga, olahraga);
    }
    notifyListeners();
  }
}
