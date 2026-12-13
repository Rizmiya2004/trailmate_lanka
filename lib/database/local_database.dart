import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/trip.dart';

class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    // Chrome needs the web version of SQLite
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    }
    final path = kIsWeb
        ? 'trailmate.db'
        : join(await getDatabasesPath(), 'trailmate.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) => _createTables(db),
      onUpgrade: (db, oldVersion, newVersion) => _createTables(db),
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS trips(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        destination TEXT NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL,
        budget REAL NOT NULL,
        updatedAt INTEGER NOT NULL,
        isSynced INTEGER NOT NULL,
        isDeleted INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS itinerary(
        id TEXT PRIMARY KEY,
        tripId TEXT NOT NULL,
        day INTEGER NOT NULL,
        title TEXT NOT NULL,
        notes TEXT NOT NULL,
        isDone INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS expenses(
        id TEXT PRIMARY KEY,
        tripId TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS packing(
        id TEXT PRIMARY KEY,
        tripId TEXT NOT NULL,
        name TEXT NOT NULL,
        isPacked INTEGER NOT NULL
      )
    ''');
  }

  // ---------- Trips ----------

  // CREATE and UPDATE (replaces the row if the id already exists)
  Future<void> saveTrip(Trip trip) async {
    final db = await database;
    await db.insert(
      'trips',
      trip.toLocalMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ: all trips except ones waiting to be deleted
  Future<List<Trip>> getTrips() async {
    final db = await database;
    final rows = await db.query(
      'trips',
      where: 'isDeleted = 0',
      orderBy: 'startDate ASC',
    );
    return rows.map((r) => Trip.fromMap(r['id'] as String, r)).toList();
  }

  // READ: one trip by id (also finds deleted ones, for sync)
  Future<Trip?> getTrip(String id) async {
    final db = await database;
    final rows = await db.query('trips', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Trip.fromMap(id, rows.first);
  }

  // Trips changed offline that still need to go to Firebase
  Future<List<Trip>> getUnsyncedTrips() async {
    final db = await database;
    final rows = await db.query('trips', where: 'isSynced = 0');
    return rows.map((r) => Trip.fromMap(r['id'] as String, r)).toList();
  }

  // DELETE step 1: hide the trip and remember to delete it online
  Future<void> markDeleted(String id) async {
    final db = await database;
    await db.update(
      'trips',
      {
        'isDeleted': 1,
        'isSynced': 0,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE step 2: remove the trip and its details for good
  Future<void> deletePermanently(String id) async {
    final db = await database;
    await db.delete('trips', where: 'id = ?', whereArgs: [id]);
    for (final table in ['itinerary', 'expenses', 'packing']) {
      await db.delete(table, where: 'tripId = ?', whereArgs: [id]);
    }
  }

  // ---------- Generic helpers for itinerary, expenses and packing ----------

  Future<List<Map<String, dynamic>>> queryByTrip(
    String table,
    String tripId, {
    String? orderBy,
  }) async {
    final db = await database;
    return db.query(
      table,
      where: 'tripId = ?',
      whereArgs: [tripId],
      orderBy: orderBy,
    );
  }

  Future<void> upsert(String table, Map<String, dynamic> values) async {
    final db = await database;
    await db.insert(
      table,
      values,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> remove(String table, String id) async {
    final db = await database;
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}