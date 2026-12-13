import '../database/local_database.dart';
import '../models/itinerary_item.dart';

class ItineraryRepository {
  final LocalDatabase _db = LocalDatabase.instance;

  Future<List<ItineraryItem>> getItems(String tripId) async {
    final rows = await _db.queryByTrip(
      'itinerary',
      tripId,
      orderBy: 'day ASC, title ASC',
    );
    return rows.map(ItineraryItem.fromMap).toList();
  }

  Future<void> saveItem(ItineraryItem item) {
    return _db.upsert('itinerary', item.toMap());
  }

  Future<void> deleteItem(String id) {
    return _db.remove('itinerary', id);
  }
}