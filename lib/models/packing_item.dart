class PackingItem {
  final String id;
  final String tripId;
  final String name;
  final bool isPacked;

  PackingItem({
    required this.id,
    required this.tripId,
    required this.name,
    this.isPacked = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tripId': tripId,
      'name': name,
      'isPacked': isPacked ? 1 : 0,
    };
  }

  factory PackingItem.fromMap(Map<String, dynamic> map) {
    return PackingItem(
      id: map['id'] as String,
      tripId: map['tripId'] as String,
      name: map['name'] ?? '',
      isPacked: map['isPacked'] == 1,
    );
  }

  PackingItem copyWith({String? name, bool? isPacked}) {
    return PackingItem(
      id: id,
      tripId: tripId,
      name: name ?? this.name,
      isPacked: isPacked ?? this.isPacked,
    );
  }
}