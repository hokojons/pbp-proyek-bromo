import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../pengaturan.dart';
import '../services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.pengaturan,
    this.authService = const AuthService(),
    this.initialRegister = false,
  });

  final Pengaturan pengaturan;
  final AuthService authService;
  final bool initialRegister;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const int maxNamaLength = 30;
  static const int maxPhoneLength = 20;
  static const int maxEmailLength = 100;
  static const int maxPasswordLength = 20;

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phoneRegex = RegExp(r'^\+?\d{8,20}$');

  var _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late bool _modeDaftar = widget.initialRegister;
  bool _sembunyikanPassword = true;
  bool _sedangProses = false;
  String? _pesanError;

  @override
  void dispose() {
    _namaController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearErrorOnEdit(String _) {
    if (_pesanError != null) {
      setState(() => _pesanError = null);
    }
  }

  void _toggleMode() {
    setState(() {
      _modeDaftar = !_modeDaftar;
      _pesanError = null;
      // New key drops stale field errors without wiping typed email/password.
      _formKey = GlobalKey<FormState>();
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangProses = true;
      _pesanError = null;
    });

    try {
      final result = _modeDaftar
          ? await widget.authService.register(
              nama: _namaController.text,
              nomorHp: _phoneController.text,
              email: _emailController.text,
              password: _passwordController.text,
            )
          : await widget.authService.login(
              email: _emailController.text,
              password: _passwordController.text,
            );
      await widget.pengaturan.simpanSesi(
        token: result.token,
        email: result.email,
        nama: result.nama,
        kontak: result.kontak,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _sedangProses = false);
      }
    }
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      counterText: '',
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labelAksi = _modeDaftar ? 'Daftar' : 'Masuk';

    return Scaffold(
      appBar: AppBar(title: Text(labelAksi)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;
            final formBody = AutofillGroup(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.sports_volleyball_outlined,
                            size: 26,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _modeDaftar
                                    ? 'Buat akun Sparin'
                                    : 'Masuk ke Sparin',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _modeDaftar
                                    ? 'Isi data singkat untuk mulai cari teman sparing'
                                    : 'Lanjutkan ajakan dan jadwal sparing kamu',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (_modeDaftar) ...[
                      TextFormField(
                        controller: _namaController,
                        enabled: !_sedangProses,
                        maxLength: maxNamaLength,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        onChanged: _clearErrorOnEdit,
                        decoration: _fieldDecoration(
                          label: 'Nama Lengkap',
                          icon: Icons.person_outline,
                        ),
                        validator: (v) {
                          if (!_modeDaftar) return null;
                          if (v == null || v.trim().isEmpty) {
                            return 'Nama wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _phoneController,
                        enabled: !_sedangProses,
                        maxLength: maxPhoneLength,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9+\-\s]'),
                          ),
                        ],
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        onChanged: _clearErrorOnEdit,
                        decoration: _fieldDecoration(
                          label: 'Nomor HP',
                          hint: '08xxxxxxxxxx',
                          icon: Icons.phone_outlined,
                        ),
                        validator: (v) {
                          if (!_modeDaftar) return null;
                          final hp = (v ?? '').trim();
                          if (hp.isEmpty) return 'Nomor HP wajib diisi';
                          final normalized = hp.replaceAll(
                            RegExp(r'[\s\-]'),
                            '',
                          );
                          if (!_phoneRegex.hasMatch(normalized)) {
                            return 'Nomor HP harus 8-20 digit angka';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: _emailController,
                      enabled: !_sedangProses,
                      maxLength: maxEmailLength,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      onChanged: _clearErrorOnEdit,
                      decoration: _fieldDecoration(
                        label: 'Email',
                        hint: 'nama@contoh.com',
                        icon: Icons.email_outlined,
                      ),
                      validator: (v) {
                        final email = v?.trim() ?? '';
                        if (email.isEmpty) return 'Email wajib diisi';
                        if (!_emailRegex.hasMatch(email)) {
                          return 'Format email tidak valid';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordController,
                      enabled: !_sedangProses,
                      maxLength: maxPasswordLength,
                      obscureText: _sembunyikanPassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: _modeDaftar
                          ? const [AutofillHints.newPassword]
                          : const [AutofillHints.password],
                      onChanged: _clearErrorOnEdit,
                      onFieldSubmitted: (_) => _sedangProses ? null : _submit(),
                      decoration: _fieldDecoration(
                        label: 'Kata Sandi',
                        icon: Icons.lock_outline,
                        suffixIcon: IconButton(
                          tooltip: _sembunyikanPassword
                              ? 'Tampilkan kata sandi'
                              : 'Sembunyikan kata sandi',
                          onPressed: () => setState(
                            () => _sembunyikanPassword = !_sembunyikanPassword,
                          ),
                          icon: Icon(
                            _sembunyikanPassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Kata sandi wajib diisi';
                        }
                        if (v.length < 6) {
                          return 'Kata sandi minimal 6 karakter';
                        }
                        return null;
                      },
                    ),
                    if (_pesanError != null) ...[
                      const SizedBox(height: 14),
                      Semantics(
                        liveRegion: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: colors.errorContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 20,
                                color: colors.onErrorContainer,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _pesanError!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _sedangProses ? null : _submit,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _sedangProses
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.onPrimary,
                              ),
                            )
                          : Text(labelAksi),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _sedangProses ? null : _toggleMode,
                      style: TextButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                      ),
                      child: Text(
                        _modeDaftar
                            ? 'Sudah punya akun? Masuk'
                            : 'Belum punya akun? Daftar',
                      ),
                    ),
                  ],
                ),
              ),
            );

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 24 : 20,
                  vertical: 20,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: isWide
                      ? Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: colors.outlineVariant),
                          ),
                          child: formBody,
                        )
                      : formBody,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
