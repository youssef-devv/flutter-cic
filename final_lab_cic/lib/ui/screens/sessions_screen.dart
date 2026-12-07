import 'package:flutter/material.dart';

import '../../logic/event_controller.dart';
import '../../models/session.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/state_views.dart';
import 'forms/session_form_screen.dart';

class SessionsScreen extends StatefulWidget {
  final EventController controller;

  const SessionsScreen({
    super.key,
    required this.controller,
  });

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({Session? existingSession}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SessionFormScreen(
          controller: widget.controller,
          existingSession: existingSession,
        ),
      ),
    );
  }

  Future<void> _confirmAndDelete(Session session) async {
    if (session.id == null) {
      return;
    }
    final confirmed = await showConfirmDeleteDialog(
      context: context,
      title: 'Delete Session',
      message:
      'Delete "${session.topic}"? This also removes its bookings.',
    );
    if (confirmed && mounted) {
      await widget.controller.deleteSession(session.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sessions'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final events = widget.controller.events;
          final sessions = widget.controller.sessions;
          final selectedEventId = widget.controller.selectedEventIdForSessions;

          final eventTitlesById = <int, String>{
            for (final e in events)
              if (e.id != null) e.id!: e.title,
          };

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by topic or speaker',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        widget.controller.filterSessions(query: '');
                        setState(() {});
                      },
                    ),
                  ),
                  onChanged: (value) {
                    widget.controller.filterSessions(query: value);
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
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All Events'),
                        selected: selectedEventId == null,
                        onSelected: (_) {
                          widget.controller.filterSessions(eventId: null);
                        },
                      ),
                    ),
                    for (final event in events)
                      if (event.id != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(event.title),
                            selected: selectedEventId == event.id,
                            onSelected: (_) {
                              widget.controller.filterSessions(
                                eventId: selectedEventId == event.id
                                    ? null
                                    : event.id,
                              );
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
                    if (widget.controller.isLoading && sessions.isEmpty) {
                      return const LoadingStateView(
                        message: 'Loading sessions...',
                      );
                    }

                    if (widget.controller.errorMessage != null &&
                        sessions.isEmpty) {
                      return ErrorStateView(
                        message: widget.controller.errorMessage!,
                        onRetry: () => widget.controller.loadAll(),
                      );
                    }

                    if (sessions.isEmpty) {
                      final hasFilter = _searchController.text.trim().isNotEmpty ||
                          selectedEventId != null;
                      return EmptyStateView(
                        title: hasFilter
                            ? 'No matching sessions'
                            : 'No sessions yet',
                        subtitle: hasFilter
                            ? 'Try another search term or select All Events.'
                            : 'Add an event first, then tap + to add a session.',
                        actionLabel: hasFilter ? null : 'Add Session',
                        onAction: hasFilter ? null : () => _openForm(),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () => widget.controller.loadAll(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: sessions.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final session = sessions[index];
                          final eventTitle =
                              eventTitlesById[session.eventId] ??
                                  'Event #${session.eventId}';

                          return Card(
                            child: ListTile(
                              title: Text(session.topic),
                              subtitle: Text(
                                '$eventTitle • ${session.speaker} • Cap: ${session.capacity} • \$${session.ticketPrice.toStringAsFixed(2)}',
                              ),
                              onTap: () => _openForm(existingSession: session),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _confirmAndDelete(session),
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