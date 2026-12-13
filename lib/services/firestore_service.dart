import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/trip.dart';

// Talks to Firebase. Each call gives up after 8 seconds, so the
// app never hangs when there is no internet.
class FirestoreService {
  final CollectionReference<Map<String, dynamic>> _trips =
      FirebaseFirestore.instance.collection('trips');

  static const _wait = Duration(seconds: 8);

  Future<void> setTrip(Trip trip) {
    return _trips.doc(trip.id).set(trip.toMap()).timeout(_wait);
  }

  Future<void> deleteTrip(String id) {
    return _trips.doc(id).delete().timeout(_wait);
  }

  Future<Trip?> getTrip(String id) async {
    final doc = await _trips.doc(id).get().timeout(_wait);
    if (!doc.exists) return null;
    return Trip.fromMap(doc.id, doc.data()!);
  }

  Future<List<Trip>> getAllTrips() async {
    final snap = await _trips.get().timeout(_wait);
    return snap.docs.map((d) => Trip.fromMap(d.id, d.data())).toList();
  }
}