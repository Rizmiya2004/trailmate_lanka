import 'package:flutter/foundation.dart';

import '../models/trip.dart';
import '../repositories/expense_repository.dart';
import '../repositories/itinerary_repository.dart';
import '../repositories/packing_repository.dart';
import '../repositories/trip_repository.dart';

// The numbers behind the readiness card
class ReadinessData {
  final Trip trip;
  final double packing; // 0 to 1
  final double itinerary; // 0 to 1
  final double budget; // 0 to 1

  ReadinessData({
    required this.trip,
    required this.packing,
    required this.itinerary,
    required this.budget,
  });

  // Packing 40%, itinerary 40%, budget 20%
  double get score => packing * 40 + itinerary * 40 + budget * 20;
}

class DashboardController extends ChangeNotifier {
  final TripRepository _trips = TripRepository();
  final ItineraryRepository _itinerary = ItineraryRepository();
  final PackingRepository _packing = PackingRepository();
  final ExpenseRepository _expenses = ExpenseRepository();

  int tripCount = 0;
  ReadinessData? next;
  bool isLoading = false;

  Future<void> load() async {
    isLoading = true;
    notifyListeners();

    final trips = await _trips.getTrips(); // already sorted by start date
    tripCount = trips.length;

    // Pick the next trip that has not finished yet
    final today = DateTime.now().toIso8601String().substring(0, 10);
    Trip? upcoming;
    for (final t in trips) {
      if (t.endDate.compareTo(today) >= 0) {
        upcoming = t;
        break;
      }
    }
    upcoming ??= trips.isNotEmpty ? trips.last : null;

    next = upcoming == null ? null : await _compute(upcoming);
    isLoading = false;
    notifyListeners();
  }

  Future<ReadinessData> _compute(Trip trip) async {
    final activities = await _itinerary.getItems(trip.id);
    final items = await _packing.getItems(trip.id);
    final expenses = await _expenses.getExpenses(trip.id);

    final packedRatio = items.isEmpty
        ? 0.0
        : items.where((i) => i.isPacked).length / items.length;

    final doneRatio = activities.isEmpty
        ? 0.0
        : activities.where((a) => a.isDone).length / activities.length;

    final spent = expenses.fold(0.0, (sum, e) => sum + e.amount);
    double budgetRatio;
    if (trip.budget <= 0) {
      budgetRatio = 0;
    } else if (spent <= trip.budget) {
      budgetRatio = 1;
    } else {
      budgetRatio = trip.budget / spent;
    }

    return ReadinessData(
      trip: trip,
      packing: packedRatio,
      itinerary: doneRatio,
      budget: budgetRatio,
    );
  }
}