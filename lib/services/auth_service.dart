import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthResult {
  const AuthResult({
    required this.token,
    required this.email,
    this.nama,
    this.kontak,
  });

  final String token;
  final String email;
  final String? nama;
  final String? kontak;
}

class AuthService {
  const AuthService({
    this.baseUrl = const String.fromEnvironment('API_BASE_URL'),
  });

  final String baseUrl;

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();

    if (baseUrl.isEmpty) {
      // shortcut: login lokal sementara saat API_BASE_URL kosong, hapus saat backend siap.
      return AuthResult(
        token: 'local-token-${DateTime.now().millisecondsSinceEpoch}',
        email: trimmedEmail,
        nama: trimmedEmail.split('@').first,
      );
    }

    return _postAuth(
      '/login',
      {'email': trimmedEmail, 'password': password},
      fallbackEmail: trimmedEmail,
      defaultError: 'Login gagal',
    );
  }

  Future<AuthResult> register({
    required String nama,
    required String nomorHp,
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedNama = nama.trim();
    final trimmedHp = nomorHp.trim();

    if (baseUrl.isEmpty) {
      // shortcut: registrasi lokal sementara saat API_BASE_URL kosong, hapus saat backend siap.
      return AuthResult(
        token: 'local-token-${DateTime.now().millisecondsSinceEpoch}',
        email: trimmedEmail,
        nama: trimmedNama,
        kontak: trimmedHp,
      );
    }

    return _postAuth(
      '/register',
      {
        'name': trimmedNama,
        'phone': trimmedHp,
        'email': trimmedEmail,
        'password': password,
      },
      fallbackEmail: trimmedEmail,
      fallbackNama: trimmedNama,
      fallbackKontak: trimmedHp,
      defaultError: 'Registrasi gagal',
    );
  }

  Future<AuthResult> _postAuth(
    String path,
    Map<String, dynamic> body, {
    required String fallbackEmail,
    String? fallbackNama,
    String? fallbackKontak,
    required String defaultError,
  }) async {
    final http.Response response;
    try {
      response = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw Exception('Koneksi ke server habis waktu. Coba lagi.');
    }

    Map<String, dynamic> map = const {};
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) map = decoded;
      } catch (_) {
        // Non-JSON error body (e.g. HTML 502) falls back to status-code message below.
      }
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      final message = map['message'] ?? map['error'] ?? defaultError;
      throw Exception('$message (${response.statusCode})');
    }

    final data = map['data'] is Map<String, dynamic>
        ? map['data'] as Map<String, dynamic>
        : map;
    final token = (data['token'] ?? data['access_token'] ?? '').toString();
    if (token.isEmpty) {
      throw Exception('Token tidak ditemukan pada respons server');
    }

    final user = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : data;

    return AuthResult(
      token: token,
      email: (user['email'] ?? fallbackEmail).toString(),
      nama: (user['name'] ?? user['nama'] ?? fallbackNama)?.toString(),
      kontak: (user['phone'] ?? user['nomor_hp'] ?? fallbackKontak)?.toString(),
    );
  }
}
