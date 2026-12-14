import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/activity.dart';
import '../services/activity_service.dart';

class CreateActivityPage extends StatefulWidget {
  final ActivityService activityService;

  CreateActivityPage({
    super.key,
    ActivityService? activityService,
  }) : activityService = activityService ?? ActivityService();

  @override
  State<CreateActivityPage> createState() => _CreateActivityPageState();
}

class _CreateActivityPageState extends State<CreateActivityPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _playerQuotaController = TextEditingController(text: '4');
  final _teamQuotaController = TextEditingController();
  final _requirementsController = TextEditingController();

  String _selectedCategory = 'Volleyball';
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  Uint8List? _photoBytes;
  String? _venuePhotoDataUrl;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _playerQuotaController.dispose();
    _teamQuotaController.dispose();
    _requirementsController.dispose();
    super.dispose();
  }

  Future<void> _pickVenuePhoto() async {
    ImageSource? source = ImageSource.gallery;
    final isMobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (isMobile) {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take Photo'),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
      if (source == null || !mounted) return;
    }

    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      final ext = picked.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _venuePhotoDataUrl = 'data:image/$ext;base64,${base64Encode(bytes)}';
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick photo: $e')),
      );
    }
  }

  Future<TimeOfDay?> _pickTime24Hour(TimeOfDay initial) {
    return showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }

  Future<void> _pickSchedule() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await _pickTime24Hour(_selectedTime ?? TimeOfDay.now());
    if (pickedTime == null || !mounted) return;

    setState(() {
      _selectedDate = pickedDate;
      _selectedTime = pickedTime;
    });
  }

  DateTime? _combineSchedule() {
    if (_selectedDate == null || _selectedTime == null) return null;
    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
  }

  String _formatScheduleLabel() {
    final dt = _combineSchedule();
    if (dt == null) return 'Select match date & time';
    final d =
        '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    final t =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '$d • $t';
  }

  int _resolveSlotQuota(int? playerQuota, int? teamQuota) {
    if (playerQuota != null && playerQuota > 0) return playerQuota;
    if (teamQuota != null && teamQuota > 0) return teamQuota;
    return 1;
  }

  String _buildRequirementsText() {
    final baseReq = _requirementsController.text.trim();
    final teamText = _teamQuotaController.text.trim();
    if (teamText.isEmpty) return baseReq;

    final teamNote = 'Team quota: $teamText';
    if (baseReq.isEmpty) return teamNote;
    if (baseReq.toLowerCase().contains('team quota')) return baseReq;
    return '$baseReq • $teamNote';
  }

  Future<void> _submitForm() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    final finalSchedule = _combineSchedule();

    if (!isValid || finalSchedule == null) {
      if (finalSchedule == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Match date & time are required.')),
        );
      }
      return;
    }

    setState(() => _isSubmitting = true);

    final playerQuota = int.tryParse(_playerQuotaController.text.trim());
    final teamQuota = int.tryParse(_teamQuotaController.text.trim());

    final draft = Activity(
      title: _titleController.text.trim(),
      sportCategory: _selectedCategory,
      venueLocation: _locationController.text.trim(),
      schedule: finalSchedule,
      slotQuota: _resolveSlotQuota(playerQuota, teamQuota),
      requirements: _buildRequirementsText(),
      venuePhotoUrl: _venuePhotoDataUrl,
      status: 'Open',
    );

    try {
      final created = await widget.activityService.createActivity(draft);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sparring activity published successfully.')),
      );
      Navigator.pop(context, created);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save activity: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Sparring Activity')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_photoBytes != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  _photoBytes!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : _pickVenuePhoto,
                    icon: const Icon(Icons.file_upload_outlined),
                    label: Text(
                      _photoBytes == null
                          ? 'Upload Venue Photo'
                          : 'Change Venue Photo',
                    ),
                  ),
                ),
                if (_photoBytes != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Remove photo',
                    onPressed: _isSubmitting
                        ? null
                        : () => setState(() {
                              _photoBytes = null;
                              _venuePhotoDataUrl = null;
                            }),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Activity Title *',
                border: OutlineInputBorder(),
              ),
              validator: (val) =>
                  (val == null || val.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Sport Category *',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Volleyball', child: Text('Volleyball')),
                DropdownMenuItem(value: 'Basketball', child: Text('Basketball')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedCategory = val);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Venue Location *',
                border: OutlineInputBorder(),
              ),
              validator: (val) => (val == null || val.trim().isEmpty)
                  ? 'Venue location is required'
                  : null,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickSchedule,
              icon: const Icon(Icons.calendar_today),
              label: Text(_formatScheduleLabel()),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _playerQuotaController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Player Quota (Max 3 digits)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      final playerText = (val ?? '').trim();
                      final teamText = _teamQuotaController.text.trim();
                      if (playerText.isEmpty && teamText.isEmpty) {
                        return 'Fill player or team quota';
                      }
                      if (playerText.isNotEmpty) {
                        final n = int.tryParse(playerText);
                        if (n == null || n < 1) return 'Min 1 player';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _teamQuotaController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Team Quota (Max 2 digits)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      final teamText = (val ?? '').trim();
                      if (teamText.isEmpty) return null;
                      final n = int.tryParse(teamText);
                      if (n == null || n < 1) return 'Min 1 team';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _requirementsController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Player / Team Requirements (Optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _isSubmitting ? null : _submitForm,
              child: Text(_isSubmitting ? 'Publishing...' : 'Publish Activity'),
            ),
          ],
        ),
      ),
    );
  }
}