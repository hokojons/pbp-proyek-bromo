import 'package:flutter/material.dart';
import 'activity_detail_screen.dart';

class ActivityListScreen extends StatefulWidget {
  const ActivityListScreen({super.key});

  @override
  State<ActivityListScreen> createState() => _ActivityListScreenState();
}

class _ActivityListScreenState extends State<ActivityListScreen> {
  String _selectedSport = 'Semua';

  // shortcut: data contoh statis sementara, ganti dengan GET /kegiatan saat integrasi API (#11)
  final List<Map<String, String>> _sampleItems = const [
    {
      'title': 'Sparing Voli Akhir Pekan',
      'sport': 'Voli',
      'location': 'GOR Bromo',
      'status': 'Mencari',
    },
    {
      'title': 'Basket 5v5 Malam',
      'sport': 'Basket',
      'location': 'Lapangan Kampus',
      'status': 'Mencari',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedSport == 'Semua'
        ? _sampleItems
        : _sampleItems.where((e) => e['sport'] == _selectedSport).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: ['Semua', 'Voli', 'Basket'].map((sport) {
              return ChoiceChip(
                label: Text(sport),
                selected: _selectedSport == sport,
                onSelected: (_) => setState(() => _selectedSport = sport),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Belum ada ajakan sparing.'))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return Card(
                        child: ListTile(
                          title: Text(item['title']!),
                          subtitle: Text('${item['sport']} | ${item['location']}'),
                          trailing: Text(item['status']!),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ActivityDetailScreen(
                                  title: item['title']!,
                                  sport: item['sport']!,
                                  location: item['location']!,
                                  status: item['status']!,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
