import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/activity.dart';
import '../services/activity_service.dart';

class CreateActivityPage extends StatefulWidget {
  final ActivityService activityService;

  const CreateActivityPage({super.key, required this.activityService});

  @override
  State<CreateActivityPage> createState() => _CreateActivityPageState();
}

class _CreateActivityPageState extends State<CreateActivityPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _quotaController = TextEditingController(text: '4');
  final _requirementsController = TextEditingController();

  String _selectedCategory = 'Volleyball';
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  Uint8List? _photoBytes;
  bool _isSubmitting = false;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _quotaController.dispose();
    _requirementsController.dispose();
    super.dispose();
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

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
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

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: _isAndroid ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _photoBytes = bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick photo: $e')),
      );
    }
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

    final draft = Activity(
      title: _titleController.text.trim(),
      sportCategory: _selectedCategory,
      venueLocation: _locationController.text.trim(),
      schedule: finalSchedule,
      slotQuota: int.parse(_quotaController.text.trim()),
      requirements: _requirementsController.text.trim(),
      // shortcut: kirim foto sebagai data-URI base64 di venuePhotoUrl; ganti ke multipart saat endpoint media backend siap.
      venuePhotoUrl: _photoBytes == null
          ? null
          : 'data:image/jpeg;base64,${base64Encode(_photoBytes!)}',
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
            TextFormField(
              controller: _quotaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Player/Team Slot Quota *',
                border: OutlineInputBorder(),
              ),
              validator: (val) {
                final n = int.tryParse((val ?? '').trim());
                if (n == null || n < 1) return 'Minimum quota is 1';
                return null;
              },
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
            const SizedBox(height: 12),
            if (_photoBytes != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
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
                    onPressed: _isSubmitting ? null : _pickPhoto,
                    icon: Icon(
                      _isAndroid ? Icons.camera_alt_outlined : Icons.upload_file,
                    ),
                    label: Text(
                      _isAndroid
                          ? (_photoBytes == null
                              ? 'Take Venue Photo'
                              : 'Retake Photo')
                          : (_photoBytes == null
                              ? 'Upload Venue Photo'
                              : 'Change Photo'),
                    ),
                  ),
                ),
                if (_photoBytes != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Remove photo',
                    onPressed: _isSubmitting
                        ? null
                        : () => setState(() => _photoBytes = null),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ],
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