import 'package:flutter/material.dart';

import '../pengaturan.dart';

// Kartu #9 (B-10): profil dan tema dari perangkat; tetap tampil walau offline.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.pengaturan});

  final Pengaturan pengaturan;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.pengaturan.nama);
  late final _kontak = TextEditingController(text: widget.pengaturan.kontak);
  late String? _olahraga = widget.pengaturan.olahraga;

  @override
  void dispose() {
    _nama.dispose();
    _kontak.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.pengaturan.simpanProfil(
      nama: _nama.text,
      kontak: _kontak.text,
      olahraga: _olahraga,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profil tersimpan')));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pengaturan;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(p.profilTerisi ? p.nama : 'Lengkapi profil'),
          subtitle: Text(
            p.profilTerisi
                ? [
                    p.olahraga,
                    p.kontak,
                  ].where((s) => s != null && s.isNotEmpty).join(', ')
                : 'Nama, kontak, dan olahraga favorit tersimpan di perangkat ini',
          ),
        ),
        const Divider(),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              TextFormField(
                controller: _kontak,
                decoration: const InputDecoration(
                  labelText: 'Kontak (nomor WhatsApp atau Instagram)',
                ),
              ),
              DropdownButtonFormField<String>(
                initialValue: _olahraga,
                decoration: const InputDecoration(
                  labelText: 'Olahraga favorit',
                ),
                items: [
                  for (final o in pilihanOlahraga)
                    DropdownMenuItem(value: o, child: Text(o)),
                ],
                onChanged: (o) => setState(() => _olahraga = o),
              ),
              FilledButton(
                onPressed: _simpan,
                child: const Text('Simpan profil'),
              ),
            ],
          ),
        ),
        const Divider(height: 32),
        SwitchListTile(
          title: const Text('Tema Gelap'),
          subtitle: const Text('Tetap dipakai saat aplikasi dibuka lagi'),
          value: p.gelap,
          onChanged: p.ubahTema,
        ),
      ],
    );
  }
}
