import 'package:flutter/material.dart';

import '../models/kegiatan.dart';
import '../services/kegiatan_service.dart';

class ActivityFormScreen extends StatefulWidget {
  const ActivityFormScreen({super.key});

  @override
  State<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends State<ActivityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = KegiatanService();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _scheduleController = TextEditingController();
  final _quotaController = TextEditingController(text: '10');
  final _requirementsController = TextEditingController();
  final _contactController = TextEditingController();

  String _sport = 'Voli';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _scheduleController.dispose();
    _quotaController.dispose();
    _requirementsController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    try {
      final newItem = Kegiatan(
        id: '',
        judul: _titleController.text.trim(),
        kategori: _sport,
        lokasi: _locationController.text.trim(),
        jadwal: _scheduleController.text.trim(),
        status: 'Mencari',
        syarat: _requirementsController.text.trim().isEmpty
            ? '-'
            : _requirementsController.text.trim(),
        kontakPembuat: _contactController.text.trim().isEmpty
            ? '-'
            : _contactController.text.trim(),
        kuotaTotal: int.parse(_quotaController.text.trim()),
        kuotaTerisi: 1,
      );

      await _service.create(newItem);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajakan sparing berhasil ditambahkan.')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Ajakan Sparing')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Judul Kegiatan'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _sport,
              decoration: const InputDecoration(labelText: 'Cabang Olahraga'),
              items: const [
                DropdownMenuItem(value: 'Voli', child: Text('Voli')),
                DropdownMenuItem(value: 'Basket', child: Text('Basket')),
              ],
              onChanged: (v) => setState(() => _sport = v ?? 'Voli'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Lokasi Lapangan'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Lokasi wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _scheduleController,
              decoration: const InputDecoration(
                labelText: 'Jadwal (contoh: Minggu, 16:00 WIB)',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Jadwal wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _quotaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Kuota Total Pemain'),
              validator: (v) {
                final parsed = int.tryParse((v ?? '').trim());
                if (parsed == null || parsed <= 0) {
                  return 'Masukkan angka kuota lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _requirementsController,
              decoration: const InputDecoration(
                labelText: 'Syarat Pemain/Tim (opsional)',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contactController,
              decoration: const InputDecoration(
                labelText: 'Kontak Pembuat (opsional)',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSubmitting ? null : _submit,
              child: Text(_isSubmitting ? 'Menyimpan...' : 'Simpan Ajakan'),
            ),
          ],
        ),
      ),
    );
  }
}
