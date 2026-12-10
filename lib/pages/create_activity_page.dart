import 'package:flutter/material.dart';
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
  bool _isSubmitting = false;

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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.add_a_photo_outlined),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('Venue photo upload will be added in B-05.'),
                  ),
                ],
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