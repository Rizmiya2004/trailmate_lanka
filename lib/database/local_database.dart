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
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE trips(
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
      },
    );
  }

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
    return rows
        .map((r) => Trip.fromMap(r['id'] as String, r))
        .toList();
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
    return rows
        .map((r) => Trip.fromMap(r['id'] as String, r))
        .toList();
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

  // DELETE step 2: remove the row for good (after Firebase is updated)
  Future<void> deletePermanently(String id) async {
    final db = await database;
    await db.delete('trips', where: 'id = ?', whereArgs: [id]);
  }
}