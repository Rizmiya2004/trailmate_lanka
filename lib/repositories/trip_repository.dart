import '../database/local_database.dart';
import '../models/trip.dart';
import '../services/sync_service.dart';

// The only class the controller talks to.
// It always saves to SQLite first, then tries to sync.
class TripRepository {
  final LocalDatabase _local = LocalDatabase.instance;
  final SyncService _sync = SyncService();

  Future<List<Trip>> getTrips() => _local.getTrips();

  // Returns true if Firebase was updated, false if saved offline only
  Future<bool> saveTrip(Trip trip) async {
    await _local.saveTrip(trip);
    return trySync();
  }

  Future<bool> deleteTrip(String id) async {
    await _local.markDeleted(id);
    return trySync();
  }

  Future<bool> trySync() async {
    try {
      await _sync.syncAll().timeout(const Duration(seconds: 20));
      return true;
    } catch (_) {
      return false; // offline or Firebase error: data stays safe in SQLite
    }
  }
}