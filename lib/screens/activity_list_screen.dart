import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../services/activity_service.dart';
import '../widgets/kegiatan_card.dart';
import 'activity_detail_screen.dart';

class ActivityListScreen extends StatefulWidget {
  const ActivityListScreen({super.key});

  @override
  State<ActivityListScreen> createState() => _ActivityListScreenState();
}

class _ActivityListScreenState extends State<ActivityListScreen> {
  final _service = ActivityService();
  final _searchController = TextEditingController();

  late Future<List<Activity>> _futureActivities;
  String _selectedSport = 'Semua';
  String _locationQuery = '';

  @override
  void initState() {
    super.initState();
    _futureActivities = _service.fetchActivities();
    ActivityService.refreshNotifier.addListener(_reload);
  }

  @override
  void dispose() {
    ActivityService.refreshNotifier.removeListener(_reload);
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _futureActivities = _service.fetchActivities();
    });
  }

  bool _matchesSport(String sportCategory) {
    if (_selectedSport == 'Semua') return true;
    if (_selectedSport == 'Voli') {
      return sportCategory == 'Volleyball' || sportCategory == 'Voli';
    }
    if (_selectedSport == 'Basket') {
      return sportCategory == 'Basketball' || sportCategory == 'Basket';
    }
    return false;
  }

  List<Activity> _applyFilters(List<Activity> items) {
    final query = _locationQuery.trim().toLowerCase();
    return items.where((item) {
      final matchesSport = _matchesSport(item.sportCategory);
      final matchesLocation =
          query.isEmpty || item.venueLocation.toLowerCase().contains(query);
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
                      activity: item,
                      onTap: () async {
                        final result =
                            await Navigator.of(context).push<Activity>(
                          MaterialPageRoute<Activity>(
                            builder: (_) => ActivityDetailScreen(
                              activityId: item.activityId,
                              initialData: item,
                            ),
                          ),
                        );
                        if (result != null && mounted) {
                          _reload();
                        }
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