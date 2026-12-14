class Expense {
  final String id;
  final String tripId;
  final String title;
  final String category;
  final double amount;
  final String date; // YYYY-MM-DD

  Expense({
    required this.id,
    required this.tripId,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tripId': tripId,
      'title': title,
      'category': category,
      'amount': amount,
      'date': date,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      tripId: map['tripId'] as String,
      title: map['title'] ?? '',
      category: map['category'] ?? 'Other',
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      date: map['date'] ?? '',
    );
  }
}