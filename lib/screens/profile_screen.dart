import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../pages/login_page.dart';
import '../pengaturan.dart';

// Kartu #9 (B-10): profil dan tema dari perangkat; tetap tampil walau offline.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.pengaturan});

  final Pengaturan pengaturan;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static final _phoneRegex = RegExp(r'^\+?\d{8,20}$');

  final _formKey = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.pengaturan.nama);
  late final _kontak = TextEditingController(text: widget.pengaturan.kontak);
  late final _instagram = TextEditingController(
    text: widget.pengaturan.instagram,
  );

  @override
  void dispose() {
    _nama.dispose();
    _kontak.dispose();
    _instagram.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    await widget.pengaturan.simpanProfil(
      nama: _nama.text,
      kontak: _kontak.text,
      instagram: _instagram.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Profil tersimpan')));
  }

  Future<void> _keluar() async {
    await widget.pengaturan.keluar();
    _nama.clear();
    _kontak.clear();
    _instagram.clear();
  }

  Future<void> _bukaAuth(BuildContext context, {required bool register}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LoginPage(
          pengaturan: widget.pengaturan,
          initialRegister: register,
        ),
      ),
    );
    if (!mounted) return;
    _nama.text = widget.pengaturan.nama;
    _kontak.text = widget.pengaturan.kontak;
    _instagram.text = widget.pengaturan.instagram;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pengaturan;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(12));

    final isWide = MediaQuery.sizeOf(context).width >= 600;
    final kontakSummary = [
      p.kontak,
      p.instagram,
    ].where((s) => s.isNotEmpty).join(' · ');
    final subtitleProfil = p.profilTerisi
        ? (kontakSummary.isNotEmpty ? kontakSummary : 'Kontak belum diisi')
        : 'Nama dan kontak tersimpan di perangkat ini';

    final phoneField = TextFormField(
      controller: _kontak,
      maxLength: 20,
      keyboardType: TextInputType.phone,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
      ],
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: 'Nomor HP',
        hintText: '08xxxxxxxxxx',
        counterText: '',
        prefixIcon: const Icon(Icons.phone_outlined),
        border: border,
      ),
      validator: (v) {
        final hp = (v ?? '').trim();
        if (hp.isEmpty) return null;
        final normalized = hp.replaceAll(RegExp(r'[\s\-]'), '');
        if (!_phoneRegex.hasMatch(normalized)) {
          return 'Nomor HP harus 8-20 digit angka';
        }
        return null;
      },
    );

    final instagramField = TextFormField(
      controller: _instagram,
      maxLength: 30,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _simpan(),
      decoration: InputDecoration(
        labelText: 'Instagram',
        hintText: '@username',
        counterText: '',
        prefixIcon: const Icon(Icons.alternate_email),
        border: border,
      ),
    );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!p.sudahLogin) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.onPrimaryContainer,
                          child: const Icon(Icons.person_outline),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Belum masuk akun',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Masuk atau daftar untuk menyimpan profil dan kontak sparing kamu.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () =>
                                _bukaAuth(context, register: false),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Masuk'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _bukaAuth(context, register: true),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Daftar'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        child: p.profilTerisi
                            ? Text(p.nama.characters.first.toUpperCase())
                            : const Icon(Icons.person_outline),
                      ),
                      title: Text(p.profilTerisi ? p.nama : 'Lengkapi profil'),
                      subtitle: Text(subtitleProfil),
                      trailing: TextButton.icon(
                        onPressed: _keluar,
                        icon: const Icon(Icons.logout, size: 18),
                        label: const Text('Keluar'),
                      ),
                    ),
                    if (p.email.isNotEmpty) ...[
                      const Divider(height: 16),
                      Row(
                        children: [
                          Icon(
                            Icons.email_outlined,
                            size: 18,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              p.email,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nama,
                      maxLength: 30,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Nama',
                        counterText: '',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: border,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: phoneField),
                          const SizedBox(width: 12),
                          Expanded(child: instagramField),
                        ],
                      )
                    else ...[
                      phoneField,
                      const SizedBox(height: 12),
                      instagramField,
                    ],
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: _simpan,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Simpan profil'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 32),
            ],
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: const Text('Tema Gelap'),
              subtitle: const Text('Tetap dipakai saat aplikasi dibuka lagi'),
              value: p.gelap,
              onChanged: p.ubahTema,
            ),
          ],
        ),
      ),
    );
  }
}
