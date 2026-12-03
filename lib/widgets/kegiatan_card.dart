import 'package:flutter/material.dart';

import '../models/kegiatan.dart';

class KegiatanCard extends StatelessWidget {
  const KegiatanCard({
    super.key,
    required this.kegiatan,
    required this.onTap,
  });

  final Kegiatan kegiatan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = kegiatan.isClosed
        ? colorScheme.errorContainer
        : colorScheme.primaryContainer;
    final statusTextColor = kegiatan.isClosed
        ? colorScheme.onErrorContainer
        : colorScheme.onPrimaryContainer;

    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(kegiatan.judul),
        subtitle: Text(
          '${kegiatan.kategori} | ${kegiatan.lokasi}\n${kegiatan.jadwal}',
        ),
        isThreeLine: true,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            kegiatan.status,
            style: TextStyle(color: statusTextColor, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
