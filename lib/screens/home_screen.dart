import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../services/activity_service.dart';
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
  final _service = ActivityService();
  late Future<List<Activity>> _futureActivities;

  @override
  void initState() {
    super.initState();
    _futureActivities = _service.fetchActivities();
    ActivityService.refreshNotifier.addListener(_reload);
  }

  @override
  void dispose() {
    ActivityService.refreshNotifier.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    setState(() {
      _futureActivities = _service.fetchActivities();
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
            child: FutureBuilder<List<Activity>>(
              future: _futureActivities,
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
                      activity: item,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ActivityDetailScreen(
                              activityId: item.activityId,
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
