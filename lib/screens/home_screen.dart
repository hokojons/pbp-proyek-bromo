import 'package:flutter/material.dart';

import '../models/kegiatan.dart';
import '../services/kegiatan_service.dart';
import '../widgets/kegiatan_card.dart';
import 'activity_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onBrowseActivities,
    required this.onCreateActivity,
  });

  final VoidCallback onBrowseActivities;
  final VoidCallback onCreateActivity;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = KegiatanService();
  late Future<List<Kegiatan>> _futureKegiatan;

  @override
  void initState() {
    super.initState();
    _futureKegiatan = _service.fetchAll();
    KegiatanService.refreshNotifier.addListener(_reload);
  }

  @override
  void dispose() {
    KegiatanService.refreshNotifier.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    setState(() {
      _futureKegiatan = _service.fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cari Teman Sparing Voli & Basket',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(
                onPressed: widget.onBrowseActivities,
                child: const Text('Lihat Daftar Kegiatan'),
              ),
              OutlinedButton(
                onPressed: widget.onCreateActivity,
                child: const Text('Buat Ajakan Baru'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Ajakan Sparing Terbaru',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<Kegiatan>>(
              future: _futureKegiatan,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat ajakan: ${snapshot.error}'),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: _reload,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return const Center(
                    child: Text('Belum ada ajakan sparing'),
                  );
                }

                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return KegiatanCard(
                      kegiatan: item,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ActivityDetailScreen(
                              kegiatanId: item.id,
                              initialData: item,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
