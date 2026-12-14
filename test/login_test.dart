import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pbp_proyek_bromo/main.dart';
import 'package:pbp_proyek_bromo/pages/login_page.dart';
import 'package:pbp_proyek_bromo/pengaturan.dart';
import 'package:pbp_proyek_bromo/services/auth_service.dart';

class _FailingAuthService extends AuthService {
  const _FailingAuthService();

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    throw Exception('Email atau kata sandi salah');
  }
}

Future<void> _bukaProfil(WidgetTester tester) async {
  await tester.pumpWidget(SparinApp(pengaturan: await Pengaturan.muat()));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Profil').last);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('aplikasi langsung bisa dijelajahi tanpa login', (tester) async {
    await tester.pumpWidget(SparinApp(pengaturan: await Pengaturan.muat()));
    await tester.pumpAndSettle();

    expect(find.text('Sparin'), findsOneWidget);
    expect(find.text('Kegiatan'), findsWidgets);

    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
    expect(find.text('Tema Gelap'), findsOneWidget);
    expect(find.text('Simpan profil'), findsNothing);
    expect(find.widgetWithText(TextFormField, 'Nama'), findsNothing);
  });

  testWidgets('limit panjang input pada halaman login dan daftar', (
    tester,
  ) async {
    await _bukaProfil(tester);
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    final namaField = find.widgetWithText(TextFormField, 'Nama Lengkap');
    final hpField = find.widgetWithText(TextFormField, 'Nomor HP');
    final emailField = find.widgetWithText(TextFormField, 'Email');
    final passField = find.widgetWithText(TextFormField, 'Kata Sandi');

    await tester.enterText(namaField, 'a' * 80);
    await tester.enterText(hpField, '0' * 30);
    await tester.enterText(emailField, '${'b' * 95}@x.com');
    await tester.enterText(passField, 'c' * 80);
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(find.descendant(of: namaField, matching: find.byType(TextField))).controller!.text.length, 30);
    expect(tester.widget<TextField>(find.descendant(of: hpField, matching: find.byType(TextField))).controller!.text.length, 20);
    expect(tester.widget<TextField>(find.descendant(of: emailField, matching: find.byType(TextField))).controller!.text.length, 100);
    expect(tester.widget<TextField>(find.descendant(of: passField, matching: find.byType(TextField))).controller!.text.length, 20);
  });

  testWidgets('login dari profil berhasil dan bisa keluar', (tester) async {
    await _bukaProfil(tester);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'budi@sparin.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata Sandi'),
      'rahasia123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('budi@sparin.id'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    final tersimpan = await Pengaturan.muat();
    expect(tersimpan.sudahLogin, isTrue);
    expect(tersimpan.nama, 'budi');

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
  });

  testWidgets('daftar dari profil menyimpan nama, nomor hp, dan sesi', (
    tester,
  ) async {
    await _bukaProfil(tester);
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Lengkap'),
      'Siti Aminah',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor HP'),
      '081234567890',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'siti@sparin.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata Sandi'),
      'rahasia123',
    );
    final tombolDaftar = find.widgetWithText(FilledButton, 'Daftar');
    await tester.ensureVisible(tombolDaftar);
    await tester.tap(tombolDaftar);
    await tester.pumpAndSettle();

    expect(find.text('siti@sparin.id'), findsOneWidget);
    final tersimpan = await Pengaturan.muat();
    expect(tersimpan.sudahLogin, isTrue);
    expect(tersimpan.nama, 'Siti Aminah');
    expect(tersimpan.kontak, '081234567890');
  });

  testWidgets('validasi email, toggle sandi, dan error banner tampil', (
    tester,
  ) async {
    final pengaturan = await Pengaturan.muat();
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          pengaturan: pengaturan,
          authService: const _FailingAuthService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), '@.');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata Sandi'),
      '123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Format email tidak valid'), findsOneWidget);
    expect(find.text('Kata sandi minimal 6 karakter'), findsOneWidget);

    await tester.tap(find.byTooltip('Tampilkan kata sandi'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Sembunyikan kata sandi'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'user@sparin.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata Sandi'),
      'rahasia123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau kata sandi salah'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  testWidgets('validasi nomor hp menolak huruf dan ganti mode hapus error lama', (
    tester,
  ) async {
    final pengaturan = await Pengaturan.muat();
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(pengaturan: pengaturan, initialRegister: true),
      ),
    );
    await tester.pumpAndSettle();

    final hpField = find.widgetWithText(TextFormField, 'Nomor HP');
    await tester.enterText(hpField, 'abc123');
    expect(
      tester
          .widget<TextField>(
            find.descendant(of: hpField, matching: find.byType(TextField)),
          )
          .controller!
          .text,
      '123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'budi@sparin.id',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Nomor HP harus 8-20 digit angka'), findsOneWidget);
    expect(find.text('Nama wajib diisi'), findsOneWidget);

    final tombolGantiMode = find.text('Sudah punya akun? Masuk');
    await tester.ensureVisible(tombolGantiMode);
    await tester.tap(tombolGantiMode);
    await tester.pumpAndSettle();

    expect(find.text('Nama wajib diisi'), findsNothing);
    expect(find.text('Kata sandi wajib diisi'), findsNothing);
    expect(find.text('budi@sparin.id'), findsOneWidget);
  });

  testWidgets('keluar menghapus profil lama agar tidak terbawa ke akun baru', (
    tester,
  ) async {
    await _bukaProfil(tester);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'budi@sparin.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata Sandi'),
      'rahasia123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('budi'), findsWidgets);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Lengkap'),
      'Siti Aminah',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor HP'),
      '081234567890',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'siti@sparin.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata Sandi'),
      'rahasia123',
    );
    final tombolDaftar = find.widgetWithText(FilledButton, 'Daftar');
    await tester.ensureVisible(tombolDaftar);
    await tester.tap(tombolDaftar);
    await tester.pumpAndSettle();

    expect(find.text('Siti Aminah'), findsWidgets);
    expect(find.text('budi'), findsNothing);
  });

  testWidgets(
    'profil memisah kolom Nomor HP (angka saja) dan Instagram serta adaptif desktop/mobile',
    (tester) async {
      SharedPreferences.setMockInitialValues({'auth_token': 'test-token'});

      // Desktop (>= 600): berdampingan (Y sama).
      tester.view.physicalSize = const Size(900, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await _bukaProfil(tester);

      final hpFinder = find.widgetWithText(TextFormField, 'Nomor HP');
      final igFinder = find.widgetWithText(TextFormField, 'Instagram');
      expect(tester.getTopLeft(hpFinder).dy, tester.getTopLeft(igFinder).dy);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama'),
        'Rafael',
      );
      await tester.enterText(hpFinder, 'abc08123456789');
      await tester.enterText(igFinder, '@rafael.sparin');
      await tester.tap(find.text('Simpan profil'));
      await tester.pumpAndSettle();

      final tersimpan = await Pengaturan.muat();
      expect(tersimpan.kontak, '08123456789');
      expect(tersimpan.instagram, '@rafael.sparin');

      // Mobile (< 600): atas-bawah (Nomor HP di atas Instagram).
      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(hpFinder).dy,
        lessThan(tester.getTopLeft(igFinder).dy),
      );
    },
  );
}
