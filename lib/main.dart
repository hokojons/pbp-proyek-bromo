import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'pengaturan.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(SparinApp(pengaturan: await Pengaturan.muat()));
}

class SparinApp extends StatelessWidget {
  const SparinApp({super.key, required this.pengaturan});

  final Pengaturan pengaturan;

  @override
  Widget build(BuildContext context) {
    // Digambar ulang setiap kali tema atau profil berubah.
    return ListenableBuilder(
      listenable: pengaturan,
      builder: (context, _) => MaterialApp(
        title: 'Sparin',
        debugShowCheckedModeBanner: false,
        themeMode: pengaturan.modeTema,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: AppShell(pengaturan: pengaturan),
      ),
    );
  }
}
