import 'package:flutter/material.dart';

import '../models/kegiatan.dart';
import '../services/kegiatan_service.dart';

class ActivityDetailScreen extends StatefulWidget {
  const ActivityDetailScreen({
    super.key,
    required this.kegiatanId,
    this.initialData,
  });

  final String kegiatanId;
  final Kegiatan? initialData;

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  final _service = KegiatanService();
  late Future<Kegiatan> _futureDetail;
  bool _joined = false;

  @override
  void initState() {
    super.initState();
    _futureDetail = _service.fetchById(widget.kegiatanId);
  }

  void _reload() {
    setState(() {
      _futureDetail = _service.fetchById(widget.kegiatanId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Kegiatan')),
      body: FutureBuilder<Kegiatan>(
        future: _futureDetail,
        initialData: widget.initialData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError && !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Gagal memuat detail: ${snapshot.error}'),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _reload,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final kegiatan = snapshot.data;
          if (kegiatan == null) {
            return const Center(child: Text('Kegiatan tidak ditemukan.'));
          }

          final displayStatus = _joined ? 'Menunggu' : kegiatan.status;
          final isButtonDisabled = kegiatan.isClosed || _joined;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                kegiatan.judul,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              _InfoRow(label: 'Cabang Olahraga', value: kegiatan.kategori),
              _InfoRow(label: 'Lokasi Lapangan', value: kegiatan.lokasi),
              _InfoRow(label: 'Jadwal', value: kegiatan.jadwal),
              _InfoRow(label: 'Status', value: displayStatus),
              _InfoRow(
                label: 'Sisa Slot Kuota',
                value: '${kegiatan.sisaSlot} dari ${kegiatan.kuotaTotal} pemain',
              ),
              _InfoRow(label: 'Syarat Pemain/Tim', value: kegiatan.syarat),
              _InfoRow(label: 'Kontak Pembuat', value: kegiatan.kontakPembuat),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isButtonDisabled
                    ? null
                    : () {
                        setState(() => _joined = true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Permintaan gabung dikirim (status: Menunggu).',
                            ),
                          ),
                        );
                      },
                child: Text(
                  _joined
                      ? 'Menunggu Konfirmasi'
                      : kegiatan.isClosed
                          ? 'Kuota Tidak Tersedia (${kegiatan.status})'
                          : 'Ikut Gabung',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
