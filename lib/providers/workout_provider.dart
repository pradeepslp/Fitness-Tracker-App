import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/workout_model.dart';
import '../utils/calorie_calculator.dart';

class WorkoutProvider with ChangeNotifier {
  List<WorkoutModel> _workouts = [];
  bool _isLoading = false;

  List<WorkoutModel> get workouts => _workouts;
  bool get isLoading => _isLoading;

  double get totalCaloriesBurned {
    return _workouts.fold(0.0, (sum, item) => sum + item.calories);
  }

  int get totalWorkoutDurationMinutes {
    return _workouts.fold(0, (sum, item) => sum + item.duration);
  }

  Future<void> loadWorkouts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _workouts = await DatabaseHelper.instance.getAllWorkouts();
    } catch (e) {
      debugPrint('Error loading workouts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addWorkout({
    required String exerciseType,
    required int duration,
    required double userWeight,
    double? customCalories,
    required String notes,
    required DateTime date,
  }) async {
    // If calories is not specified, calculate automatically using MET formula
    final double calories = customCalories ??
        CalorieCalculator.estimateWorkoutCalories(
          exerciseType: exerciseType,
          durationMinutes: duration,
          weightKg: userWeight,
        );

    final workout = WorkoutModel(
      exerciseType: exerciseType,
      duration: duration,
      calories: calories,
      notes: notes,
      date: date.toIso8601String().substring(0, 16).replaceAll('T', ' '), // "YYYY-MM-DD HH:MM"
    );

    try {
      final id = await DatabaseHelper.instance.insertWorkout(workout);
      final newWorkout = workout.copyWith(id: id);
      _workouts.insert(0, newWorkout);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding workout: $e');
    }
  }

  Future<void> editWorkout({
    required int id,
    required String exerciseType,
    required int duration,
    required double userWeight,
    double? customCalories,
    required String notes,
    required DateTime date,
  }) async {
    final double calories = customCalories ??
        CalorieCalculator.estimateWorkoutCalories(
          exerciseType: exerciseType,
          durationMinutes: duration,
          weightKg: userWeight,
        );

    final updatedWorkout = WorkoutModel(
      id: id,
      exerciseType: exerciseType,
      duration: duration,
      calories: calories,
      notes: notes,
      date: date.toIso8601String().substring(0, 16).replaceAll('T', ' '),
    );

    try {
      await DatabaseHelper.instance.updateWorkout(updatedWorkout);
      final index = _workouts.indexWhere((w) => w.id == id);
      if (index != -1) {
        _workouts[index] = updatedWorkout;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating workout: $e');
    }
  }

  Future<void> deleteWorkout(int id) async {
    try {
      await DatabaseHelper.instance.deleteWorkout(id);
      _workouts.removeWhere((w) => w.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting workout: $e');
    }
  }

  // Get total workout time for the current week (Sunday to Saturday or last 7 days)
  int getWeeklyWorkoutDuration(DateTime date) {
    final startOfWeek = date.subtract(Duration(days: date.weekday % 7));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    
    final startStr = startOfWeek.toIso8601String().substring(0, 10);
    final endStr = endOfWeek.toIso8601String().substring(0, 10);

    return _workouts.where((w) {
      final wDate = w.date.substring(0, 10);
      return wDate.compareTo(startStr) >= 0 && wDate.compareTo(endStr) <= 0;
    }).fold(0, (sum, w) => sum + w.duration);
  }
}
