import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../services/activity_service.dart';

class ActivityDetailScreen extends StatefulWidget {
  const ActivityDetailScreen({
    super.key,
    this.activityId,
    this.initialData,
    this.currentUserId,
  });

  final int? activityId;
  final Activity? initialData;
  final int? currentUserId;

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  final _service = ActivityService();
  Future<Activity>? _futureDetail;
  Activity? _latestActivity;
  bool _joined = false;
  bool _hasUpdated = false;

  static const List<String> _statusOptions = ['Open', 'Full', 'Completed'];

  @override
  void initState() {
    super.initState();
    _latestActivity = widget.initialData;
    final targetId = widget.activityId ?? widget.initialData?.activityId;
    if (targetId != null) {
      _futureDetail = _service.fetchActivityById(targetId).then((loaded) {
        if (mounted) {
          setState(() => _latestActivity = loaded);
        }
        return loaded;
      });
    }
  }

  void _reload() {
    final targetId =
        _latestActivity?.activityId ?? widget.activityId ?? widget.initialData?.activityId;
    if (targetId == null) return;
    setState(() {
      _futureDetail = _service.fetchActivityById(targetId).then((loaded) {
        if (mounted) {
          setState(() => _latestActivity = loaded);
        }
        return loaded;
      });
    });
  }

  bool _isOwner(Activity activity) {
    if (widget.currentUserId == null || activity.userId == null) {
      return true;
    }
    return widget.currentUserId == activity.userId;
  }

  String _formatStatusLabel(String status) {
    switch (status) {
      case 'Open':
        return 'Open (Mencari)';
      case 'Full':
        return 'Full (Penuh)';
      case 'Completed':
        return 'Completed (Selesai)';
      default:
        return status;
    }
  }

  String _formatSchedule(DateTime dt) {
    final d =
        '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    final t =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '$d | $t';
  }

  Future<void> _openEditSheet(Activity current) async {
    final updated = await showModalBottomSheet<Activity>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _EditActivitySheet(
        activity: current,
        service: _service,
        statusOptions: _statusOptions,
        statusLabelBuilder: _formatStatusLabel,
      ),
    );

    if (updated != null && mounted) {
      setState(() {
        _latestActivity = updated;
        _hasUpdated = true;
        if (updated.status == 'Open') {
          _joined = false;
        }
        if (updated.activityId != null) {
          _futureDetail = Future<Activity>.value(updated);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perubahan kegiatan berhasil disimpan.')),
      );
    }
  }

  void _popWithResult() {
    Navigator.of(context).pop(_hasUpdated ? _latestActivity : null);
  }

  @override
  Widget build(BuildContext context) {
    final activeData = _latestActivity ?? widget.initialData;
    final showEditButton = activeData != null && _isOwner(activeData);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _popWithResult();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detail Kegiatan'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _popWithResult,
          ),
          actions: [
            if (showEditButton)
              IconButton(
                tooltip: 'Edit Kegiatan',
                icon: const Icon(Icons.edit),
                onPressed: () => _openEditSheet(activeData),
              ),
          ],
        ),
        body: FutureBuilder<Activity>(
          future: _futureDetail,
          initialData: activeData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError && !snapshot.hasData) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Gagal memuat detail: ${snapshot.error}'),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: _reload,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final activity = snapshot.data ?? activeData;
            if (activity == null) {
              return const Center(child: Text('Kegiatan tidak ditemukan.'));
            }

            final isClosed =
                activity.status == 'Full' || activity.status == 'Completed';
            final displayStatus = _joined
                ? 'Menunggu'
                : _formatStatusLabel(activity.status);
            final isButtonDisabled = isClosed || _joined;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (activity.venuePhotoUrl != null &&
                    activity.venuePhotoUrl!.isNotEmpty) ...[
                  _VenuePhoto(url: activity.venuePhotoUrl!),
                  const SizedBox(height: 16),
                ],
                Text(
                  activity.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                _InfoRow(
                  label: 'Cabang Olahraga',
                  value: activity.sportCategory,
                ),
                _InfoRow(
                  label: 'Lokasi Lapangan',
                  value: activity.venueLocation,
                ),
                _InfoRow(
                  label: 'Jadwal',
                  value: _formatSchedule(activity.schedule),
                ),
                _InfoRow(label: 'Status', value: displayStatus),
                _InfoRow(
                  label: 'Kuota Slot',
                  value: '${activity.slotQuota} pemain',
                ),
                _InfoRow(
                  label: 'Syarat Pemain/Tim',
                  value: activity.requirements.isEmpty
                      ? '-'
                      : activity.requirements,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: isButtonDisabled
                      ? null
                      : () {
                          setState(() => _joined = true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Permintaan gabung dikirim (status: Menunggu).',
                              ),
                            ),
                          );
                        },
                  child: Text(
                    _joined
                        ? 'Menunggu Konfirmasi'
                        : isClosed
                            ? 'Kuota Tidak Tersedia (${_formatStatusLabel(activity.status)})'
                            : 'Ikut Gabung',
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EditActivitySheet extends StatefulWidget {
  const _EditActivitySheet({
    required this.activity,
    required this.service,
    required this.statusOptions,
    required this.statusLabelBuilder,
  });

  final Activity activity;
  final ActivityService service;
  final List<String> statusOptions;
  final String Function(String) statusLabelBuilder;

  @override
  State<_EditActivitySheet> createState() => _EditActivitySheetState();
}

class _EditActivitySheetState extends State<_EditActivitySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _locationController;
  late final TextEditingController _quotaController;
  late final TextEditingController _requirementsController;

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late String _selectedStatus;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _locationController =
        TextEditingController(text: widget.activity.venueLocation);
    _quotaController =
        TextEditingController(text: widget.activity.slotQuota.toString());
    _requirementsController =
        TextEditingController(text: widget.activity.requirements);
    _selectedDate = DateTime(
      widget.activity.schedule.year,
      widget.activity.schedule.month,
      widget.activity.schedule.day,
    );
    _selectedTime = TimeOfDay.fromDateTime(widget.activity.schedule);
    _selectedStatus = widget.statusOptions.contains(widget.activity.status)
        ? widget.activity.status
        : 'Open';
  }

  @override
  void dispose() {
    _locationController.dispose();
    _quotaController.dispose();
    _requirementsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final updatedSchedule = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final updatedDraft = Activity(
      activityId: widget.activity.activityId,
      userId: widget.activity.userId,
      title: widget.activity.title,
      sportCategory: widget.activity.sportCategory,
      venueLocation: _locationController.text.trim(),
      schedule: updatedSchedule,
      slotQuota: int.parse(_quotaController.text.trim()),
      requirements: _requirementsController.text.trim(),
      venuePhotoUrl: widget.activity.venuePhotoUrl,
      status: _selectedStatus,
    );

    try {
      final result = await widget.service.updateActivity(updatedDraft);
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan perubahan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final dateText =
        '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}';
    final timeText =
        '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 16),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit Kegiatan',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Lokasi Lapangan *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Lokasi lapangan wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(dateText),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : _pickTime,
                      icon: const Icon(Icons.access_time),
                      label: Text(timeText),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status Ketersediaan Slot *',
                  border: OutlineInputBorder(),
                ),
                items: widget.statusOptions
                    .map(
                      (st) => DropdownMenuItem<String>(
                        value: st,
                        child: Text(widget.statusLabelBuilder(st)),
                      ),
                    )
                    .toList(),
                onChanged: _saving
                    ? null
                    : (val) {
                        if (val != null) setState(() => _selectedStatus = val);
                      },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quotaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kuota Slot *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null || n < 1) return 'Kuota minimal 1';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _requirementsController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Syarat Pemain/Tim',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Menyimpan...' : 'Simpan Perubahan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VenuePhoto extends StatelessWidget {
  const _VenuePhoto({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    Widget image;
    if (url.startsWith('data:image/')) {
      final base64Part = url.split(',').last;
      image = Image.memory(
        base64Decode(base64Part),
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    } else {
      image = Image.network(
        url,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox(
          height: 120,
          child: Center(child: Text('Foto lapangan gagal dimuat.')),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: image,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}