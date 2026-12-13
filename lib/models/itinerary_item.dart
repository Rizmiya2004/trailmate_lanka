class ItineraryItem {
  final String id;
  final String tripId;
  final int day;
  final String title;
  final String notes;
  final bool isDone;

  ItineraryItem({
    required this.id,
    required this.tripId,
    required this.day,
    required this.title,
    required this.notes,
    this.isDone = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tripId': tripId,
      'day': day,
      'title': title,
      'notes': notes,
      'isDone': isDone ? 1 : 0,
    };
  }

  factory ItineraryItem.fromMap(Map<String, dynamic> map) {
    return ItineraryItem(
      id: map['id'] as String,
      tripId: map['tripId'] as String,
      day: map['day'] as int,
      title: map['title'] ?? '',
      notes: map['notes'] ?? '',
      isDone: map['isDone'] == 1,
    );
  }

  ItineraryItem copyWith({
    int? day,
    String? title,
    String? notes,
    bool? isDone,
  }) {
    return ItineraryItem(
      id: id,
      tripId: tripId,
      day: day ?? this.day,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      isDone: isDone ?? this.isDone,
    );
  }
}