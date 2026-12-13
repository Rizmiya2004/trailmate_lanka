import 'package:flutter/foundation.dart';

import '../models/itinerary_item.dart';
import '../repositories/itinerary_repository.dart';

class ItineraryController extends ChangeNotifier {
  final String tripId;
  final ItineraryRepository _repo = ItineraryRepository();

  ItineraryController(this.tripId);

  List<ItineraryItem> items = [];
  bool isLoading = false;

  int get doneCount => items.where((i) => i.isDone).length;

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    items = await _repo.getItems(tripId);
    isLoading = false;
    notifyListeners();
  }

  Future<void> save(ItineraryItem item) async {
    await _repo.saveItem(item);
    await load();
  }

  Future<void> toggleDone(ItineraryItem item) async {
    await _repo.saveItem(item.copyWith(isDone: !item.isDone));
    await load();
  }

  Future<void> delete(String id) async {
    await _repo.deleteItem(id);
    await load();
  }
}