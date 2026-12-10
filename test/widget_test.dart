// Kartu #9 (B-10): profil dan tema tersimpan di perangkat.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pbp_proyek_bromo/main.dart';
import 'package:pbp_proyek_bromo/pengaturan.dart';

// Membuka aplikasi seperti main(): pengaturan dimuat dulu dari perangkat.
Future<Pengaturan> _buka(WidgetTester tester) async {
  final p = await Pengaturan.muat();
  await tester.pumpWidget(SparinApp(pengaturan: p));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Profil').last);
  await tester.pumpAndSettle();
  return p;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('aplikasi terbuka dengan tiga tujuan navigasi', (tester) async {
    await tester.pumpWidget(SparinApp(pengaturan: await Pengaturan.muat()));
    await tester.pumpAndSettle();
    expect(find.text('Sparin'), findsOneWidget);
    expect(find.text('Kegiatan'), findsWidgets);
  });

  testWidgets('tema gelap tetap dipakai saat aplikasi dibuka lagi', (
    tester,
  ) async {
    await _buka(tester);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
    await tester.tap(find.text('Tema Gelap'));
    await tester.pumpAndSettle();

    // "Buka lagi": pengaturan baru dibaca dari penyimpanan yang sama.
    final lagi = await Pengaturan.muat();
    expect(lagi.modeTema, ThemeMode.dark);
  });

  testWidgets('profil tersimpan dan tampil lagi tanpa server', (tester) async {
    await _buka(tester);
    expect(find.text('Lengkapi profil'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama'),
      'Rafael',
    );
    await tester.tap(find.text('Olahraga favorit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Basket').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profil tersimpan'), findsOneWidget);

    final lagi = await Pengaturan.muat();
    expect(lagi.nama, 'Rafael');
    expect(lagi.olahraga, 'Basket');
  });

  testWidgets('nama kosong ditolak', (tester) async {
    await _buka(tester);
    await tester.tap(find.text('Simpan profil'));
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi'), findsOneWidget);
  });
}
