import 'package:flutter/material.dart';

import '../models/kegiatan.dart';
import '../services/kegiatan_service.dart';
import '../widgets/kegiatan_card.dart';
import 'activity_detail_screen.dart';

class ActivityListScreen extends StatefulWidget {
  const ActivityListScreen({super.key});

  @override
  State<ActivityListScreen> createState() => _ActivityListScreenState();
}

class _ActivityListScreenState extends State<ActivityListScreen> {
  final _service = KegiatanService();
  final _searchController = TextEditingController();

  late Future<List<Kegiatan>> _futureKegiatan;
  String _selectedSport = 'Semua';
  String _locationQuery = '';

  @override
  void initState() {
    super.initState();
    _futureKegiatan = _service.fetchAll();
    KegiatanService.refreshNotifier.addListener(_reload);
  }

  @override
  void dispose() {
    KegiatanService.refreshNotifier.removeListener(_reload);
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _futureKegiatan = _service.fetchAll();
    });
  }

  List<Kegiatan> _applyFilters(List<Kegiatan> items) {
    final query = _locationQuery.trim().toLowerCase();
    return items.where((item) {
      final matchesSport =
          _selectedSport == 'Semua' || item.kategori == _selectedSport;
      final matchesLocation =
          query.isEmpty || item.lokasi.toLowerCase().contains(query);
      return matchesSport && matchesLocation;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Cari lokasi lapangan',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _locationQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _locationQuery = '');
                      },
                      icon: const Icon(Icons.clear),
                    ),
              border: const OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => _locationQuery = value),
          ),
          const SizedBox(height: 12),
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
                        Text('Gagal memuat kegiatan: ${snapshot.error}'),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: _reload,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final allItems = snapshot.data ?? [];
                if (allItems.isEmpty) {
                  return const Center(
                    child: Text('Belum ada ajakan sparing'),
                  );
                }

                final filtered = _applyFilters(allItems);
                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('Tidak ada ajakan yang cocok dengan filter.'),
                  );
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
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
