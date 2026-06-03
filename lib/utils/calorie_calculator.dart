class CalorieCalculator {
  // Formula: Calories Burned = Distance Walked (km) * Body Weight (kg) * 1.036
  static double calculateWalkCalories({
    required double distanceKm,
    required double weightKg,
  }) {
    return distanceKm * weightKg * 1.036;
  }

  // Formula: BMI = Weight (kg) / (Height (m) * Height (m))
  static double calculateBMI({
    required double weightKg,
    required double heightCm,
  }) {
    if (heightCm <= 0) return 0.0;
    double heightMeters = heightCm / 100.0;
    return weightKg / (heightMeters * heightMeters);
  }

  // Get BMI Category text
  static String getBMICategory(double bmi) {
    if (bmi <= 0) return 'Unknown';
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }

  // Estimate calories for manual workout logging using MET (Metabolic Equivalent of Task)
  // Formula: Calories = MET * 3.5 * Weight (kg) / 200 * Duration (mins)
  static double estimateWorkoutCalories({
    required String exerciseType,
    required int durationMinutes,
    required double weightKg,
  }) {
    double met = 3.0; // fallback

    switch (exerciseType.toLowerCase()) {
      case 'walking':
        met = 3.5;
        break;
      case 'running':
        met = 8.0;
        break;
      case 'cycling':
        met = 6.0;
        break;
      case 'yoga':
        met = 2.5;
        break;
      case 'gym':
        met = 5.0;
        break;
      case 'swimming':
        met = 7.0;
        break;
      case 'football':
        met = 7.0;
        break;
      case 'basketball':
        met = 6.5;
        break;
      default:
        met = 4.0;
        break;
    }

    return (met * 3.5 * weightKg / 200.0) * durationMinutes;
  }
}
