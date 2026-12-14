import '../database/local_database.dart';
import '../models/packing_item.dart';

class PackingRepository {
  final LocalDatabase _db = LocalDatabase.instance;

  Future<List<PackingItem>> getItems(String tripId) async {
    final rows = await _db.queryByTrip(
      'packing',
      tripId,
      orderBy: 'isPacked ASC, name ASC',
    );
    return rows.map(PackingItem.fromMap).toList();
  }

  Future<void> saveItem(PackingItem item) {
    return _db.upsert('packing', item.toMap());
  }

  Future<void> deleteItem(String id) {
    return _db.remove('packing', id);
  }
}