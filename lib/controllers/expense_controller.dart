import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../repositories/expense_repository.dart';

class ExpenseController extends ChangeNotifier {
  final String tripId;
  final ExpenseRepository _repo = ExpenseRepository();

  ExpenseController(this.tripId);

  List<Expense> expenses = [];
  bool isLoading = false;

  double get total => expenses.fold(0.0, (sum, e) => sum + e.amount);

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    expenses = await _repo.getExpenses(tripId);
    isLoading = false;
    notifyListeners();
  }

  Future<void> save(Expense expense) async {
    await _repo.saveExpense(expense);
    await load();
  }

  Future<void> delete(String id) async {
    await _repo.deleteExpense(id);
    await load();
  }
}