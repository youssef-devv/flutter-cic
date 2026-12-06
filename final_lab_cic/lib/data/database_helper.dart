import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'event_booking_manager.db';
  static const int _databaseVersion = 1;

  static const String tableEvents = 'events';
  static const String tableSessions = 'sessions';
  static const String tableBookings = 'bookings';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON;');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableEvents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        venue TEXT NOT NULL,
        event_date TEXT NOT NULL,
        category TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableSessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        event_id INTEGER NOT NULL,
        topic TEXT NOT NULL,
        speaker TEXT NOT NULL,
        capacity INTEGER NOT NULL CHECK (capacity > 0),
        ticket_price REAL NOT NULL CHECK (ticket_price >= 0),
        FOREIGN KEY (event_id) REFERENCES $tableEvents (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableBookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER NOT NULL,
        attendee_name TEXT NOT NULL,
        attendee_email TEXT NOT NULL,
        seats_count INTEGER NOT NULL CHECK (seats_count > 0),
        status TEXT NOT NULL,
        FOREIGN KEY (session_id) REFERENCES $tableSessions (id) ON DELETE CASCADE
      )
    ''');
  }
}