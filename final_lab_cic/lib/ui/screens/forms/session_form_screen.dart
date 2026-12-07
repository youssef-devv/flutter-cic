import 'package:flutter/material.dart';

import '../../../logic/event_controller.dart';
import '../../../logic/validators.dart';
import '../../../models/session.dart';

class SessionFormScreen extends StatefulWidget {
  final EventController controller;
  final Session? existingSession;

  const SessionFormScreen({
    super.key,
    required this.controller,
    this.existingSession,
  });

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _topicController;
  late final TextEditingController _speakerController;
  late final TextEditingController _capacityController;
  late final TextEditingController _priceController;

  int? _selectedEventId;
  bool _isSaving = false;

  bool get _isEditing => widget.existingSession != null;

  @override
  void initState() {
    super.initState();
    final session = widget.existingSession;
    _topicController = TextEditingController(text: session?.topic ?? '');
    _speakerController = TextEditingController(text: session?.speaker ?? '');
    _capacityController = TextEditingController(
      text: session != null ? session.capacity.toString() : '',
    );
    _priceController = TextEditingController(
      text: session != null ? session.ticketPrice.toString() : '',
    );

    final events = widget.controller.events;
    if (session != null) {
      _selectedEventId = session.eventId;
    } else if (widget.controller.selectedEventIdForSessions != null) {
      _selectedEventId = widget.controller.selectedEventIdForSessions;
    } else if (events.isNotEmpty) {
      _selectedEventId = events.first.id;
    }
  }

  @override
  void dispose() {
    _topicController.dispose();
    _speakerController.dispose();
    _capacityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) {
      return;
    }
    if (_selectedEventId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an event first.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final topic = _topicController.text.trim();
    final speaker = _speakerController.text.trim();
    final capacity = int.parse(_capacityController.text.trim());
    final ticketPrice = double.parse(_priceController.text.trim());

    if (_isEditing) {
      final updated = widget.existingSession!.copyWith(
        eventId: _selectedEventId!,
        topic: topic,
        speaker: speaker,
        capacity: capacity,
        ticketPrice: ticketPrice,
      );
      await widget.controller.updateSession(updated);
    } else {
      final created = Session(
        eventId: _selectedEventId!,
        topic: topic,
        speaker: speaker,
        capacity: capacity,
        ticketPrice: ticketPrice,
      );
      await widget.controller.addSession(created);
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
    final events = widget.controller.events;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Session' : 'Add Session'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _selectedEventId,
              decoration: const InputDecoration(
                labelText: 'Event',
              ),
              items: [
                for (final event in events)
                  if (event.id != null)
                    DropdownMenuItem<int>(
                      value: event.id,
                      child: Text(event.title),
                    ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedEventId = value;
                });
              },
              validator: (value) =>
              value == null ? 'Event is required.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _topicController,
              decoration: const InputDecoration(
                labelText: 'Topic',
                hintText: 'e.g., State Management with ChangeNotifier',
              ),
              validator: (v) => Validators.requiredText(v, 'Topic'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _speakerController,
              decoration: const InputDecoration(
                labelText: 'Speaker',
                hintText: 'e.g., Omar Hassan',
              ),
              validator: (v) => Validators.requiredText(v, 'Speaker'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _capacityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Capacity',
                hintText: 'e.g., 50',
              ),
              validator: (v) => Validators.positiveInt(v, 'Capacity'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Ticket Price',
                hintText: 'e.g., 25.00',
              ),
              validator: (v) => Validators.nonNegativeDouble(v, 'Ticket price'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: Text(_isSaving ? 'Saving...' : 'Save Session'),
            ),
          ],
        ),
      ),
    );
  }
}