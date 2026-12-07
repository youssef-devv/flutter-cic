import 'package:flutter/material.dart';

import '../../logic/event_controller.dart';
import '../../models/event.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/state_views.dart';
import 'forms/event_form_screen.dart';

class EventsScreen extends StatefulWidget {
  final EventController controller;

  const EventsScreen({
    super.key,
    required this.controller,
  });

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({Event? existingEvent}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EventFormScreen(
          controller: widget.controller,
          existingEvent: existingEvent,
        ),
      ),
    );
  }

  Future<void> _confirmAndDelete(Event event) async {
    if (event.id == null) {
      return;
    }
    final confirmed = await showConfirmDeleteDialog(
      context: context,
      title: 'Delete Event',
      message:
      'Delete "${event.title}"? This also removes its sessions and bookings.',
    );
    if (confirmed && mounted) {
      await widget.controller.deleteEvent(event.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Events'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by title, venue, or category',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    widget.controller.searchEvents('');
                    setState(() {});
                  },
                ),
              ),
              onChanged: (value) {
                widget.controller.searchEvents(value);
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: widget.controller,
              builder: (context, _) {
                final events = widget.controller.events;

                if (widget.controller.isLoading && events.isEmpty) {
                  return const LoadingStateView(message: 'Loading events...');
                }

                if (widget.controller.errorMessage != null && events.isEmpty) {
                  return ErrorStateView(
                    message: widget.controller.errorMessage!,
                    onRetry: () => widget.controller.loadAll(),
                  );
                }

                if (events.isEmpty) {
                  final hasQuery = _searchController.text.trim().isNotEmpty;
                  return EmptyStateView(
                    title: hasQuery ? 'No matching events' : 'No events yet',
                    subtitle: hasQuery
                        ? 'Try another search term or clear the filter.'
                        : 'Tap + to add your first event.',
                    actionLabel: hasQuery ? null : 'Add Event',
                    onAction: hasQuery ? null : () => _openForm(),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => widget.controller.loadAll(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: events.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final event = events[index];
                      return Card(
                        child: ListTile(
                          title: Text(event.title),
                          subtitle: Text(
                            '${event.eventDate} • ${event.venue} • ${event.category}',
                          ),
                          onTap: () => _openForm(existingEvent: event),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _confirmAndDelete(event),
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
      ),
    );
  }
}