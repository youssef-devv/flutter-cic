import 'package:flutter/material.dart';

import '../../../logic/event_controller.dart';
import '../../../logic/validators.dart';
import '../../../models/booking.dart';

class BookingFormScreen extends StatefulWidget {
  final EventController controller;
  final Booking? existingBooking;

  const BookingFormScreen({
    super.key,
    required this.controller,
    this.existingBooking,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _seatsController;

  static const List<String> _statuses = [
    'Confirmed',
    'Pending',
    'Cancelled',
  ];

  int? _selectedSessionId;
  String _selectedStatus = 'Confirmed';
  bool _isSaving = false;

  bool get _isEditing => widget.existingBooking != null;

  @override
  void initState() {
    super.initState();
    final booking = widget.existingBooking;
    _nameController = TextEditingController(text: booking?.attendeeName ?? '');
    _emailController =
        TextEditingController(text: booking?.attendeeEmail ?? '');
    _seatsController = TextEditingController(
      text: booking != null ? booking.seatsCount.toString() : '1',
    );

    if (booking != null && _statuses.contains(booking.status)) {
      _selectedStatus = booking.status;
    }

    final sessions = widget.controller.sessions;
    if (booking != null) {
      _selectedSessionId = booking.sessionId;
    } else if (widget.controller.selectedSessionIdForBookings != null) {
      _selectedSessionId = widget.controller.selectedSessionIdForBookings;
    } else if (sessions.isNotEmpty) {
      _selectedSessionId = sessions.first.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _seatsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) {
      return;
    }
    if (_selectedSessionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a session first.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final attendeeName = _nameController.text.trim();
    final attendeeEmail = _emailController.text.trim();
    final seatsCount = int.parse(_seatsController.text.trim());

    if (_isEditing) {
      final updated = widget.existingBooking!.copyWith(
        sessionId: _selectedSessionId!,
        attendeeName: attendeeName,
        attendeeEmail: attendeeEmail,
        seatsCount: seatsCount,
        status: _selectedStatus,
      );
      await widget.controller.updateBooking(updated);
    } else {
      final created = Booking(
        sessionId: _selectedSessionId!,
        attendeeName: attendeeName,
        attendeeEmail: attendeeEmail,
        seatsCount: seatsCount,
        status: _selectedStatus,
      );
      await widget.controller.addBooking(created);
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
    final sessions = widget.controller.sessions;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Booking' : 'Add Booking'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _selectedSessionId,
              decoration: const InputDecoration(
                labelText: 'Session',
              ),
              items: [
                for (final session in sessions)
                  if (session.id != null)
                    DropdownMenuItem<int>(
                      value: session.id,
                      child: Text(session.topic),
                    ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedSessionId = value;
                });
              },
              validator: (value) =>
              value == null ? 'Session is required.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Attendee Name',
                hintText: 'e.g., Sara Mahmoud',
              ),
              validator: (v) => Validators.requiredText(v, 'Attendee name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Attendee Email',
                hintText: 'e.g., sara@example.com',
              ),
              validator: Validators.validEmail,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _seatsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Seats Count',
                hintText: 'e.g., 2',
              ),
              validator: (v) => Validators.positiveInt(v, 'Seats count'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
              ),
              items: [
                for (final status in _statuses)
                  DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedStatus = value;
                  });
                }
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: Text(_isSaving ? 'Saving...' : 'Save Booking'),
            ),
          ],
        ),
      ),
    );
  }
}