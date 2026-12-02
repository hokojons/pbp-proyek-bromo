import 'package:flutter/material.dart';

class ActivityDetailScreen extends StatefulWidget {
  const ActivityDetailScreen({
    super.key,
    required this.title,
    required this.sport,
    required this.location,
    required this.status,
  });

  final String title;
  final String sport;
  final String location;
  final String status;

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  bool _joined = false;

  @override
  Widget build(BuildContext context) {
    final isClosed = widget.status == 'Penuh' || widget.status == 'Selesai';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Kegiatan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Cabang: ${widget.sport}'),
            Text('Lokasi: ${widget.location}'),
            Text('Status: ${_joined ? 'Menunggu' : widget.status}'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: (isClosed || _joined)
                  ? null
                  : () {
                      setState(() => _joined = true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Permintaan gabung dikirim (status: Menunggu).'),
                        ),
                      );
                    },
              child: Text(_joined ? 'Menunggu Konfirmasi' : 'Ikut Gabung'),
            ),
          ],
        ),
      ),
    );
  }
}
