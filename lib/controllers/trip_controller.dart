import 'package:flutter/foundation.dart';

import '../models/trip.dart';
import '../repositories/trip_repository.dart';

// Holds the app's trip data. Screens listen to it through Provider.
class TripController extends ChangeNotifier {
  final TripRepository _repo = TripRepository();

  List<Trip> _trips = [];
  bool isLoading = false;
  bool isOnline = true; // result of the last sync attempt
  String _query = '';

  List<Trip> get trips {
    if (_query.isEmpty) return _trips;
    final q = _query.toLowerCase();
    return _trips
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            t.destination.toLowerCase().contains(q))
        .toList();
  }

  void search(String query) {
    _query = query.trim();
    notifyListeners();
  }

  // Show saved trips immediately, then try to sync in the background
  Future<void> loadTrips() async {
    isLoading = true;
    notifyListeners();
    _trips = await _repo.getTrips();
    isLoading = false;
    notifyListeners();

    isOnline = await _repo.trySync();
    _trips = await _repo.getTrips();
    notifyListeners();
  }

  // Returns true if Firebase was updated, false if saved offline only
  Future<bool> saveTrip(Trip trip) async {
    final synced = await _repo.saveTrip(trip);
    isOnline = synced;
    _trips = await _repo.getTrips();
    notifyListeners();
    return synced;
  }

  Future<bool> deleteTrip(String id) async {
    final synced = await _repo.deleteTrip(id);
    isOnline = synced;
    _trips = await _repo.getTrips();
    notifyListeners();
    return synced;
  }
}