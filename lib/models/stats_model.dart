class DailyStatsModel {
  final int? id;
  final String date; // YYYY-MM-DD
  final int steps;
  final double distance; // in km
  final double calories; // burned today
  final int activeTime; // in minutes

  DailyStatsModel({
    this.id,
    required this.date,
    required this.steps,
    required this.distance,
    required this.calories,
    required this.activeTime,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'date': date,
      'steps': steps,
      'distance': distance,
      'calories': calories,
      'active_time': activeTime,
    };
  }

  factory DailyStatsModel.fromMap(Map<String, dynamic> map) {
    return DailyStatsModel(
      id: map['id'] as int?,
      date: map['date'] as String? ?? '',
      steps: map['steps'] as int? ?? 0,
      distance: (map['distance'] as num? ?? 0.0).toDouble(),
      calories: (map['calories'] as num? ?? 0.0).toDouble(),
      activeTime: map['active_time'] as int? ?? 0,
    );
  }

  DailyStatsModel copyWith({
    int? id,
    String? date,
    int? steps,
    double? distance,
    double? calories,
    int? activeTime,
  }) {
    return DailyStatsModel(
      id: id ?? this.id,
      date: date ?? this.date,
      steps: steps ?? this.steps,
      distance: distance ?? this.distance,
      calories: calories ?? this.calories,
      activeTime: activeTime ?? this.activeTime,
    );
  }
}
