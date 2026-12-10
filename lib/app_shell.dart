import 'package:flutter/material.dart';

import 'pages/create_activity_page.dart';
import 'pengaturan.dart';
import 'screens/activity_list_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'services/activity_service.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.pengaturan});

  final Pengaturan pengaturan;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _openCreateForm() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CreateActivityPage(activityService: ActivityService()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onBrowseActivities: () => setState(() => _selectedIndex = 1),
        onCreateActivity: _openCreateForm,
      ),
      const ActivityListScreen(),
      ProfileScreen(pengaturan: widget.pengaturan),
    ];

    const destinations = [
      NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Beranda'),
      NavigationDestination(
        icon: Icon(Icons.sports_volleyball_outlined),
        label: 'Kegiatan',
      ),
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;

        return Scaffold(
          appBar: AppBar(title: const Text('Sparin')),
          body: Row(
            children: [
              if (isWide)
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedIndex = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      label: Text('Beranda'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.sports_volleyball_outlined),
                      label: Text('Kegiatan'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      label: Text('Profil'),
                    ),
                  ],
                ),
              Expanded(child: pages[_selectedIndex]),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openCreateForm,
            icon: const Icon(Icons.add),
            label: const Text('Buat Ajakan'),
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedIndex = i),
                  destinations: destinations,
                ),
        );
      },
    );
  }
}
