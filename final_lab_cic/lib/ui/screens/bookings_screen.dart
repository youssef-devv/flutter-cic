import 'package:flutter/material.dart';

import '../../logic/event_controller.dart';
import '../../models/booking.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/state_views.dart';
import 'forms/booking_form_screen.dart';

class BookingsScreen extends StatefulWidget {
  final EventController controller;

  const BookingsScreen({
    super.key,
    required this.controller,
  });

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final TextEditingController _searchController = TextEditingController();
  static const List<String> _statusOptions = [
    'All',
    'Confirmed',
    'Pending',
    'Cancelled',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({Booking? existingBooking}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BookingFormScreen(
          controller: widget.controller,
          existingBooking: existingBooking,
        ),
      ),
    );
  }

  Future<void> _confirmAndDelete(Booking booking) async {
    if (booking.id == null) {
      return;
    }
    final confirmed = await showConfirmDeleteDialog(
      context: context,
      title: 'Delete Booking',
      message: 'Delete booking for "${booking.attendeeName}"?',
    );
    if (confirmed && mounted) {
      await widget.controller.deleteBooking(booking.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final sessions = widget.controller.sessions;
          final bookings = widget.controller.bookings;
          final selectedStatus = widget.controller.selectedBookingStatus;
          final selectedSessionId =
              widget.controller.selectedSessionIdForBookings;

          final sessionTopicsById = <int, String>{
            for (final s in sessions)
              if (s.id != null) s.id!: s.topic,
          };

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by attendee name or email',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        widget.controller.filterBookings(query: '');
                        setState(() {});
                      },
                    ),
                  ),
                  onChanged: (value) {
                    widget.controller.filterBookings(query: value);
                    setState(() {});
                  },
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final status in _statusOptions)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(status),
                          selected: selectedStatus == status,
                          onSelected: (_) {
                            widget.controller.filterBookings(status: status);
                          },
                        ),
                      ),
                    if (selectedSessionId != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InputChip(
                          label: Text(
                            'Session: ${sessionTopicsById[selectedSessionId] ?? '#$selectedSessionId'}',
                          ),
                          onDeleted: () {
                            widget.controller.filterBookings(sessionId: null);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (widget.controller.isLoading && bookings.isEmpty) {
                      return const LoadingStateView(
                        message: 'Loading bookings...',
                      );
                    }

                    if (widget.controller.errorMessage != null &&
                        bookings.isEmpty) {
                      return ErrorStateView(
                        message: widget.controller.errorMessage!,
                        onRetry: () => widget.controller.loadAll(),
                      );
                    }

                    if (bookings.isEmpty) {
                      final hasFilter =
                          _searchController.text.trim().isNotEmpty ||
                              selectedStatus != 'All' ||
                              selectedSessionId != null;
                      return EmptyStateView(
                        title: hasFilter
                            ? 'No matching bookings'
                            : 'No bookings yet',
                        subtitle: hasFilter
                            ? 'Try another search term or reset the status filter.'
                            : 'Add a session first, then tap + to add a booking.',
                        actionLabel: hasFilter ? null : 'Add Booking',
                        onAction: hasFilter ? null : () => _openForm(),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () => widget.controller.loadAll(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: bookings.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final booking = bookings[index];
                          final sessionTopic =
                              sessionTopicsById[booking.sessionId] ??
                                  'Session #${booking.sessionId}';

                          return Card(
                            child: ListTile(
                              title: Text(booking.attendeeName),
                              subtitle: Text(
                                '$sessionTopic • ${booking.attendeeEmail} • Seats: ${booking.seatsCount} • ${booking.status}',
                              ),
                              onTap: () =>
                                  _openForm(existingBooking: booking),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _confirmAndDelete(booking),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}