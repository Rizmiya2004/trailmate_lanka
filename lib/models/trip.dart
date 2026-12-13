class Trip {
  final String id;
  final String title;
  final String destination;
  final String startDate; // YYYY-MM-DD
  final String endDate; // YYYY-MM-DD
  final double budget;
  final int updatedAt; // last change, to handle sync conflicts
  final bool isSynced; // false = not yet sent to Firebase
  final bool isDeleted; // true = waiting to be deleted online

  Trip({
    required this.id,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.updatedAt,
    this.isSynced = false,
    this.isDeleted = false,
  });

  // Data sent to Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'destination': destination,
      'startDate': startDate,
      'endDate': endDate,
      'budget': budget,
      'updatedAt': updatedAt,
    };
  }

  // Data saved in SQLite (it has no true/false type, so use 1/0)
  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      ...toMap(),
      'isSynced': isSynced ? 1 : 0,
      'isDeleted': isDeleted ? 1 : 0,
    };
  }

  // Turns saved data back into a Trip
  factory Trip.fromMap(String id, Map<String, dynamic> map) {
    return Trip(
      id: id,
      title: map['title'] ?? '',
      destination: map['destination'] ?? '',
      startDate: map['startDate'] ?? '',
      endDate: map['endDate'] ?? '',
      budget: (map['budget'] as num?)?.toDouble() ?? 0,
      updatedAt: map['updatedAt'] ?? 0,
      // Firestore data has no isSynced field, so it counts as synced
      isSynced: (map['isSynced'] ?? 1) == 1,
      isDeleted: map['isDeleted'] == 1,
    );
  }
}