import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/goal_model.dart';

class GoalProvider with ChangeNotifier {
  GoalModel? _goals;
  bool _isLoading = false;

  GoalModel get goals => _goals ?? (throw StateError('Goals are not initialized. Please complete onboarding first.'));
  bool get hasGoals => _goals != null;

  bool get isLoading => _isLoading;

  Future<void> loadGoals() async {
    _isLoading = true;
    notifyListeners();

    try {
      _goals = await DatabaseHelper.instance.getGoals();
    } catch (e) {
      debugPrint('Error loading goals: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateGoals({
    required int dailySteps,
    required int weeklyExercise,
    required double weightGoal,
  }) async {
    final updatedGoals = GoalModel(
      id: 1,
      dailySteps: dailySteps,
      weeklyExercise: weeklyExercise,
      weightGoal: weightGoal,
    );

    _goals = updatedGoals;
    notifyListeners();

    try {
      await DatabaseHelper.instance.updateGoals(updatedGoals);
    } catch (e) {
      debugPrint('Error updating goals: $e');
    }
  }

  // Calculate percentage of completion
  double getStepsProgress(int currentSteps) {
    if (goals.dailySteps <= 0) return 0.0;
    return (currentSteps / goals.dailySteps).clamp(0.0, 1.0);
  }

  double getWeeklyExerciseProgress(int currentMinutes) {
    if (goals.weeklyExercise <= 0) return 0.0;
    return (currentMinutes / goals.weeklyExercise).clamp(0.0, 1.0);
  }
}
