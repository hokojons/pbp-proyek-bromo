import 'package:flutter/material.dart';

import '../models/activity.dart';

class KegiatanCard extends StatelessWidget {
  const KegiatanCard({
    super.key,
    required this.activity,
    required this.onTap,
  });

  final Activity activity;
  final VoidCallback onTap;

  String _formatSchedule(DateTime dt) {
    final d =
        '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    final t =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '$d | $t';
  }

  String _displayCategory(String category) {
    if (category == 'Volleyball') return 'Voli';
    if (category == 'Basketball') return 'Basket';
    return category;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isClosed =
        activity.status == 'Full' || activity.status == 'Completed';
    final statusColor = isClosed
        ? colorScheme.errorContainer
        : colorScheme.primaryContainer;
    final statusTextColor = isClosed
        ? colorScheme.onErrorContainer
        : colorScheme.onPrimaryContainer;

    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(activity.title),
        subtitle: Text(
          '${_displayCategory(activity.sportCategory)} | ${activity.venueLocation}\n${_formatSchedule(activity.schedule)}',
        ),
        isThreeLine: true,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            activity.status,
            style: TextStyle(color: statusTextColor, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
