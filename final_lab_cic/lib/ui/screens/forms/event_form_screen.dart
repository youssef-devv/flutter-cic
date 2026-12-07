import 'package:flutter/material.dart';

import '../../../logic/event_controller.dart';
import '../../../logic/validators.dart';
import '../../../models/event.dart';

class EventFormScreen extends StatefulWidget {
  final EventController controller;
  final Event? existingEvent;

  const EventFormScreen({
    super.key,
    required this.controller,
    this.existingEvent,
  });

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _venueController;
  late final TextEditingController _dateController;
  late final TextEditingController _categoryController;

  bool _isSaving = false;

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final event = widget.existingEvent;
    _titleController = TextEditingController(text: event?.title ?? '');
    _venueController = TextEditingController(text: event?.venue ?? '');
    _dateController = TextEditingController(text: event?.eventDate ?? '');
    _categoryController = TextEditingController(text: event?.category ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _venueController.dispose();
    _dateController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_dateController.text.trim()) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final year = picked.year.toString().padLeft(4, '0');
      final month = picked.month.toString().padLeft(2, '0');
      final day = picked.day.toString().padLeft(2, '0');
      _dateController.text = '$year-$month-$day';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final title = _titleController.text.trim();
    final venue = _venueController.text.trim();
    final eventDate = _dateController.text.trim();
    final category = _categoryController.text.trim();

    if (_isEditing) {
      final updated = widget.existingEvent!.copyWith(
        title: title,
        venue: venue,
        eventDate: eventDate,
        category: category,
      );
      await widget.controller.updateEvent(updated);
    } else {
      final created = Event(
        title: title,
        venue: venue,
        eventDate: eventDate,
        category: category,
      );
      await widget.controller.addEvent(created);
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSaving = false;
    });

    if (widget.controller.errorMessage == null) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.controller.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Event' : 'Add Event'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g., Flutter Workshop',
              ),
              validator: (v) => Validators.requiredText(v, 'Title'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _venueController,
              decoration: const InputDecoration(
                labelText: 'Venue',
                hintText: 'e.g., Main Auditorium',
              ),
              validator: (v) => Validators.requiredText(v, 'Venue'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dateController,
              decoration: InputDecoration(
                labelText: 'Event Date',
                hintText: 'YYYY-MM-DD',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _pickDate,
                ),
              ),
              validator: Validators.validDate,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'e.g., Tech, Design, Business',
              ),
              validator: (v) => Validators.requiredText(v, 'Category'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: Text(_isSaving ? 'Saving...' : 'Save Event'),
            ),
          ],
        ),
      ),
    );
  }
}