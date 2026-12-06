import 'package:sqflite/sqflite.dart';

import '../models/booking.dart';
import '../models/event.dart';
import '../models/session.dart';
import 'database_helper.dart';

class EventRepository {
  final DatabaseHelper _dbHelper;

  EventRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;


  // Event
  Future<int> insertEvent(Event event) async {
    final db = await _dbHelper.database;
    return db.insert(
      DatabaseHelper.tableEvents,
      event.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Event>> getEvents({String? query}) async {
    final db = await _dbHelper.database;
    final trimmed = query?.trim() ?? '';
    if (trimmed.isEmpty) {
      final rows = await db.query(
        DatabaseHelper.tableEvents,
        orderBy: 'event_date ASC, id DESC',
      );
      return rows.map(Event.fromMap).toList();
    }
    final pattern = '%$trimmed%';
    final rows = await db.query(
      DatabaseHelper.tableEvents,
      where: 'title LIKE ? OR venue LIKE ? OR category LIKE ?',
      whereArgs: [pattern, pattern, pattern],
      orderBy: 'event_date ASC, id DESC',
    );
    return rows.map(Event.fromMap).toList();
  }

  Future<int> updateEvent(Event event) async {
    final db = await _dbHelper.database;
    return db.update(
      DatabaseHelper.tableEvents,
      event.toMap(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }

  Future<int> deleteEvent(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DatabaseHelper.tableEvents,
      where: 'id = ?',
      whereArgs: [id],
    );
  }


  // Session
  Future<int> insertSession(Session session) async {
    final db = await _dbHelper.database;
    return db.insert(
      DatabaseHelper.tableSessions,
      session.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Session>> getSessions({int? eventId, String? query}) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <Object?>[];

    if (eventId != null) {
      conditions.add('event_id = ?');
      args.add(eventId);
    }

    final trimmed = query?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      final pattern = '%$trimmed%';
      conditions.add('(topic LIKE ? OR speaker LIKE ?)');
      args.addAll([pattern, pattern]);
    }

    final rows = await db.query(
      DatabaseHelper.tableSessions,
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'id DESC',
    );
    return rows.map(Session.fromMap).toList();
  }

  Future<int> updateSession(Session session) async {
    final db = await _dbHelper.database;
    return db.update(
      DatabaseHelper.tableSessions,
      session.toMap(),
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  Future<int> deleteSession(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DatabaseHelper.tableSessions,
      where: 'id = ?',
      whereArgs: [id],
    );
  }


  // Booking
  Future<int> insertBooking(Booking booking) async {
    final db = await _dbHelper.database;
    return db.insert(
      DatabaseHelper.tableBookings,
      booking.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Booking>> getBookings({
    int? sessionId,
    String? status,
    String? query,
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <Object?>[];

    if (sessionId != null) {
      conditions.add('session_id = ?');
      args.add(sessionId);
    }

    if (status != null && status.isNotEmpty && status != 'All') {
      conditions.add('status = ?');
      args.add(status);
    }

    final trimmed = query?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      final pattern = '%$trimmed%';
      conditions.add('(attendee_name LIKE ? OR attendee_email LIKE ?)');
      args.addAll([pattern, pattern]);
    }

    final rows = await db.query(
      DatabaseHelper.tableBookings,
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'id DESC',
    );
    return rows.map(Booking.fromMap).toList();
  }

  Future<int> updateBooking(Booking booking) async {
    final db = await _dbHelper.database;
    return db.update(
      DatabaseHelper.tableBookings,
      booking.toMap(),
      where: 'id = ?',
      whereArgs: [booking.id],
    );
  }

  Future<int> deleteBooking(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      DatabaseHelper.tableBookings,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String,int>> getSummaryCounts() async {
    final db = await _dbHelper.database;
    final eventCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableEvents}'),
    ) ??
        0;
    final sessionCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableSessions}'),
    ) ??
        0;
    final bookingCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableBookings}'),
    ) ??
        0;

    return {
      'events': eventCount,
      'sessions': sessionCount,
      'bookings': bookingCount,
    };
  }
}