import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../services/activity_service.dart';

class ActivityDetailScreen extends StatefulWidget {
  const ActivityDetailScreen({
    super.key,
    this.activityId,
    this.initialData,
  });

  final int? activityId;
  final Activity? initialData;

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  final _service = ActivityService();
  Future<Activity>? _futureDetail;
  bool _joined = false;

  @override
  void initState() {
    super.initState();
    if (widget.activityId != null) {
      _futureDetail = _service.fetchActivityById(widget.activityId!);
    }
  }

  void _reload() {
    if (widget.activityId == null) return;
    setState(() {
      _futureDetail = _service.fetchActivityById(widget.activityId!);
    });
  }

  String _formatSchedule(DateTime dt) {
    final d =
        '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    final t =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '$d | $t';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Kegiatan')),
      body: FutureBuilder<Activity>(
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

          final activity = snapshot.data;
          if (activity == null) {
            return const Center(child: Text('Kegiatan tidak ditemukan.'));
          }

          final isClosed =
              activity.status == 'Full' || activity.status == 'Completed';
          final displayStatus = _joined ? 'Menunggu' : activity.status;
          final isButtonDisabled = isClosed || _joined;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                activity.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              _InfoRow(label: 'Cabang Olahraga', value: activity.sportCategory),
              _InfoRow(label: 'Lokasi Lapangan', value: activity.venueLocation),
              _InfoRow(
                label: 'Jadwal',
                value: _formatSchedule(activity.schedule),
              ),
              _InfoRow(label: 'Status', value: displayStatus),
              _InfoRow(
                label: 'Kuota Slot',
                value: '${activity.slotQuota} pemain',
              ),
              _InfoRow(
                label: 'Syarat Pemain/Tim',
                value: activity.requirements.isEmpty
                    ? '-'
                    : activity.requirements,
              ),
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
                      : isClosed
                          ? 'Kuota Tidak Tersedia (${activity.status})'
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
