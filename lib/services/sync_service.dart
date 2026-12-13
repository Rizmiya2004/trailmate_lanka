import '../database/local_database.dart';
import '../models/trip.dart';
import 'firestore_service.dart';

// Keeps SQLite (offline) and Firestore (online) matching.
class SyncService {
  final LocalDatabase _local = LocalDatabase.instance;
  final FirestoreService _remote = FirestoreService();

  Trip _asSynced(Trip t) {
    return Trip(
      id: t.id,
      title: t.title,
      destination: t.destination,
      startDate: t.startDate,
      endDate: t.endDate,
      budget: t.budget,
      updatedAt: t.updatedAt,
      isSynced: true,
    );
  }

  Future<void> syncAll() async {
    // STEP 1: send offline changes to Firebase
    final pending = await _local.getUnsyncedTrips();
    for (final trip in pending) {
      if (trip.isDeleted) {
        await _remote.deleteTrip(trip.id);
        await _local.deletePermanently(trip.id);
        continue;
      }

      final online = await _remote.getTrip(trip.id);
      if (online != null && online.updatedAt > trip.updatedAt) {
        // CONFLICT: the online copy is newer, so it wins
        await _local.saveTrip(online);
      } else {
        await _remote.setTrip(trip);
        await _local.saveTrip(_asSynced(trip));
      }
    }

    // STEP 2: bring new or newer online trips to the device
    final onlineTrips = await _remote.getAllTrips();
    for (final online in onlineTrips) {
      final local = await _local.getTrip(online.id);
      if (local == null ||
          (local.isSynced && online.updatedAt > local.updatedAt)) {
        await _local.saveTrip(online);
      }
    }
  }
}