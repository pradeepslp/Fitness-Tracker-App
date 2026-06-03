class GoalModel {
  final int? id;
  final int dailySteps;
  final int weeklyExercise; // in minutes
  final double weightGoal; // in kg

  GoalModel({
    this.id,
    required this.dailySteps,
    required this.weeklyExercise,
    required this.weightGoal,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'daily_steps': dailySteps,
      'weekly_exercise': weeklyExercise,
      'weight_goal': weightGoal,
    };
  }

  factory GoalModel.fromMap(Map<String, dynamic> map) {
    return GoalModel(
      id: map['id'] as int?,
      dailySteps: map['daily_steps'] as int? ?? 10000,
      weeklyExercise: map['weekly_exercise'] as int? ?? 150,
      weightGoal: (map['weight_goal'] as num? ?? 70.0).toDouble(),
    );
  }

  GoalModel copyWith({
    int? id,
    int? dailySteps,
    int? weeklyExercise,
    double? weightGoal,
  }) {
    return GoalModel(
      id: id ?? this.id,
      dailySteps: dailySteps ?? this.dailySteps,
      weeklyExercise: weeklyExercise ?? this.weeklyExercise,
      weightGoal: weightGoal ?? this.weightGoal,
    );
  }
}
