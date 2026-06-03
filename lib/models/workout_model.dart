class WorkoutModel {
  final int? id;
  final String exerciseType;
  final int duration; // in minutes
  final double calories; // calories burned
  final String notes;
  final String date; // YYYY-MM-DD format (or ISO string)

  WorkoutModel({
    this.id,
    required this.exerciseType,
    required this.duration,
    required this.calories,
    required this.notes,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'exercise_type': exerciseType,
      'duration': duration,
      'calories': calories,
      'notes': notes,
      'date': date,
    };
  }

  factory WorkoutModel.fromMap(Map<String, dynamic> map) {
    return WorkoutModel(
      id: map['id'] as int?,
      exerciseType: map['exercise_type'] as String? ?? 'Walking',
      duration: map['duration'] as int? ?? 0,
      calories: (map['calories'] as num? ?? 0.0).toDouble(),
      notes: map['notes'] as String? ?? '',
      date: map['date'] as String? ?? DateTime.now().toIso8601String().substring(0, 10),
    );
  }

  WorkoutModel copyWith({
    int? id,
    String? exerciseType,
    int? duration,
    double? calories,
    String? notes,
    String? date,
  }) {
    return WorkoutModel(
      id: id ?? this.id,
      exerciseType: exerciseType ?? this.exerciseType,
      duration: duration ?? this.duration,
      calories: calories ?? this.calories,
      notes: notes ?? this.notes,
      date: date ?? this.date,
    );
  }
}
