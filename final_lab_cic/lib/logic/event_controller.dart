import 'package:flutter/foundation.dart';

import '../data/event_repository.dart';
import '../models/booking.dart';
import '../models/event.dart';
import '../models/session.dart';

class EventController extends ChangeNotifier {
  final EventRepository _repository;

  EventController({EventRepository? repository})
      : _repository = repository ?? EventRepository();

  bool _isLoading = false;
  String? _errorMessage;

  List<Event> _events = [];
  List<Session> _sessions = [];
  List<Booking> _bookings = [];
  Map<String, int> _summaryCounts = {
    'events': 0,
    'sessions': 0,
    'bookings': 0,
  };

  String _eventQuery = '';
  String _sessionQuery = '';
  int? _selectedEventIdForSessions;
  String _bookingQuery = '';
  String _selectedBookingStatus = 'All';
  int? _selectedSessionIdForBookings;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Event> get events => List.unmodifiable(_events);
  List<Session> get sessions => List.unmodifiable(_sessions);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  Map<String, int> get summaryCounts => Map.unmodifiable(_summaryCounts);

  String get eventQuery => _eventQuery;
  String get sessionQuery => _sessionQuery;
  int? get selectedEventIdForSessions => _selectedEventIdForSessions;
  String get bookingQuery => _bookingQuery;
  String get selectedBookingStatus => _selectedBookingStatus;
  int? get selectedSessionIdForBookings => _selectedSessionIdForBookings;

  Future<void> loadAll() async {
    await _runTask(() async {
      _events = await _repository.getEvents(query: _eventQuery);
      _sessions = await _repository.getSessions(
        eventId: _selectedEventIdForSessions,
        query: _sessionQuery,
      );
      _bookings = await _repository.getBookings(
        sessionId: _selectedSessionIdForBookings,
        status: _selectedBookingStatus,
        query: _bookingQuery,
      );
      _summaryCounts = await _repository.getSummaryCounts();
    });
  }

  // Event
  Future<void> searchEvents(String query) async {
    _eventQuery = query;
    await _runTask(() async {
      _events = await _repository.getEvents(query: _eventQuery);
    });
  }

  Future<void> addEvent(Event event) async {
    await _runTask(() async {
      await _repository.insertEvent(event);
      await loadAll();
    });
  }

  Future<void> updateEvent(Event event) async {
    await _runTask(() async {
      await _repository.updateEvent(event);
      await loadAll();
    });
  }

  Future<void> deleteEvent(int id) async {
    await _runTask(() async {
      await _repository.deleteEvent(id);
      if (_selectedEventIdForSessions == id) {
        _selectedEventIdForSessions = null;
      }
      await loadAll();
    });
  }


  // Session
  Future<void> filterSessions({int? eventId, String? query}) async {
    _selectedEventIdForSessions = eventId;
    if (query != null) {
      _sessionQuery = query;
    }
    await _runTask(() async {
      _sessions = await _repository.getSessions(
        eventId: _selectedEventIdForSessions,
        query: _sessionQuery,
      );
    });
  }

  Future<void> addSession(Session session) async {
    await _runTask(() async {
      await _repository.insertSession(session);
      await loadAll();
    });
  }

  Future<void> updateSession(Session session) async {
    await _runTask(() async {
      await _repository.updateSession(session);
      await loadAll();
    });
  }

  Future<void> deleteSession(int id) async {
    await _runTask(() async {
      await _repository.deleteSession(id);
      if (_selectedSessionIdForBookings == id) {
        _selectedSessionIdForBookings = null;
      }
      await loadAll();
    });
  }


  // Booking
  Future<void> filterBookings({
    int? sessionId,
    String? status,
    String? query,
  }) async {
    _selectedSessionIdForBookings = sessionId;
    if (status != null) {
      _selectedBookingStatus = status;
    }
    if (query != null) {
      _bookingQuery = query;
    }
    await _runTask(() async {
      _bookings = await _repository.getBookings(
        sessionId: _selectedSessionIdForBookings,
        status: _selectedBookingStatus,
        query: _bookingQuery,
      );
    });
  }

  Future<void> addBooking(Booking booking) async {
    await _runTask(() async {
      await _repository.insertBooking(booking);
      await loadAll();
    });
  }

  Future<void> updateBooking(Booking booking) async {
    await _runTask(() async {
      await _repository.updateBooking(booking);
      await loadAll();
    });
  }

  Future<void> deleteBooking(int id) async {
    await _runTask(() async {
      await _repository.deleteBooking(id);
      await loadAll();
    });
  }

  Future<void> _runTask(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}