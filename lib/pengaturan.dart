import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Kartu #9 (B-10): profil dan tema disimpan di perangkat, jadi tetap ada saat aplikasi
// ditutup dan tampil walau perangkat offline.
class Pengaturan extends ChangeNotifier {
  Pengaturan(this._prefs);

  final SharedPreferences _prefs;

  static const _kunciTema = 'tema_gelap';
  static const _kunciNama = 'profil_nama';
  static const _kunciKontak = 'profil_kontak';
  static const _kunciInstagram = 'profil_instagram';
  static const _kunciToken = 'auth_token';
  static const _kunciEmail = 'auth_email';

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
  String get instagram => _prefs.getString(_kunciInstagram) ?? '';
  bool get profilTerisi => nama.isNotEmpty;

  String get token => _prefs.getString(_kunciToken) ?? '';
  String get email => _prefs.getString(_kunciEmail) ?? '';
  bool get sudahLogin => token.isNotEmpty;

  Future<void> simpanProfil({
    required String nama,
    required String kontak,
    String instagram = '',
  }) async {
    await _prefs.setString(_kunciNama, nama.trim());
    await _prefs.setString(_kunciKontak, kontak.trim());
    await _prefs.setString(_kunciInstagram, instagram.trim());
    notifyListeners();
  }

  Future<void> simpanSesi({
    required String token,
    required String email,
    String? nama,
    String? kontak,
  }) async {
    await _prefs.setString(_kunciToken, token);
    await _prefs.setString(_kunciEmail, email.trim());
    if (nama != null && nama.trim().isNotEmpty) {
      await _prefs.setString(_kunciNama, nama.trim());
    }
    if (kontak != null && kontak.trim().isNotEmpty) {
      await _prefs.setString(_kunciKontak, kontak.trim());
    }
    notifyListeners();
  }

  Future<void> keluar() async {
    await _prefs.remove(_kunciToken);
    await _prefs.remove(_kunciEmail);
    await _prefs.remove(_kunciNama);
    await _prefs.remove(_kunciKontak);
    await _prefs.remove(_kunciInstagram);
    notifyListeners();
  }
}
