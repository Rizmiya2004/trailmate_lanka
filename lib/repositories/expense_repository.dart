import '../database/local_database.dart';
import '../models/expense.dart';

class ExpenseRepository {
  final LocalDatabase _db = LocalDatabase.instance;

  Future<List<Expense>> getExpenses(String tripId) async {
    final rows = await _db.queryByTrip(
      'expenses',
      tripId,
      orderBy: 'date DESC',
    );
    return rows.map(Expense.fromMap).toList();
  }

  Future<void> saveExpense(Expense expense) {
    return _db.upsert('expenses', expense.toMap());
  }

  Future<void> deleteExpense(String id) {
    return _db.remove('expenses', id);
  }
}