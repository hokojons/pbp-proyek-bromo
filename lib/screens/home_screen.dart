import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onBrowseActivities,
    required this.onCreateActivity,
  });

  final VoidCallback onBrowseActivities;
  final VoidCallback onCreateActivity;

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
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Belum ada ajakan sparing terbaru.'),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(
                onPressed: onBrowseActivities,
                child: const Text('Lihat Daftar Kegiatan'),
              ),
              OutlinedButton(
                onPressed: onCreateActivity,
                child: const Text('Buat Ajakan Baru'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
