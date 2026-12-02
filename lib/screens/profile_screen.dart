import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final ValueChanged<bool> onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ListTile(
          leading: CircleAvatar(child: Icon(Icons.person)),
          title: Text('[REAL DATA] Nama Pengguna'),
          subtitle: Text('[REAL DATA] Peran & Kontak'),
        ),
        const Divider(),
        SwitchListTile(
          title: const Text('Tema Gelap'),
          value: isDark,
          onChanged: onToggleTheme,
        ),
      ],
    );
  }
}
