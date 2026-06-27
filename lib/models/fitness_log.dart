class FitnessLog {
  final int? id;
  final String type; // 'steps', 'workout', 'calories'
  final double value; // counts (steps), minutes (workout), kcal (calories)
  final String details; // workout type name or food intake description
  final DateTime timestamp;

  static const String typeSteps = 'steps';
  static const String typeWorkout = 'workout';
  static const String typeCalories = 'calories';

  FitnessLog({
    this.id,
    required this.type,
    required this.value,
    required this.details,
    required this.timestamp,
  });

  // Convert a FitnessLog object into a Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'type': type,
      'value': value,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // Convert a Map from SQLite into a FitnessLog object
  factory FitnessLog.fromMap(Map<String, dynamic> map) {
    return FitnessLog(
      id: map['id'] as int?,
      type: map['type'] as String,
      value: (map['value'] as num).toDouble(),
      details: map['details'] as String? ?? '',
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  FitnessLog copyWith({
    int? id,
    String? type,
    double? value,
    String? details,
    DateTime? timestamp,
  }) {
    return FitnessLog(
      id: id ?? this.id,
      type: type ?? this.type,
      value: value ?? this.value,
      details: details ?? this.details,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
