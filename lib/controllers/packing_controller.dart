import 'package:flutter/foundation.dart';

import '../models/packing_item.dart';
import '../repositories/packing_repository.dart';

class PackingController extends ChangeNotifier {
  final String tripId;
  final PackingRepository _repo = PackingRepository();

  PackingController(this.tripId);

  List<PackingItem> items = [];
  bool isLoading = false;

  int get packedCount => items.where((i) => i.isPacked).length;

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    items = await _repo.getItems(tripId);
    isLoading = false;
    notifyListeners();
  }

  Future<void> save(PackingItem item) async {
    await _repo.saveItem(item);
    await load();
  }

  Future<void> togglePacked(PackingItem item) async {
    await _repo.saveItem(item.copyWith(isPacked: !item.isPacked));
    await load();
  }

  Future<void> delete(String id) async {
    await _repo.deleteItem(id);
    await load();
  }
}