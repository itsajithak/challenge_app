/// Global, non-persisted app defaults. Persisted overrides live in
/// `app_settings` / `users` and always win over these values.
class AppConstants {
  AppConstants._();

  static const String appName = '100 Days Fat Loss';
  static const int planDurationDays = 100;

  static const double defaultStartingWeight = 100.0;
  static const int defaultDailyCalorieTarget = 2500;
  static const int defaultWaterTargetMl = 3000;
  static const String defaultDietStyle = 'South Indian';

  /// Default weights used by the end-of-day completion calculation.
  /// Configurable later via `app_settings`. Must sum to 1.0.
  static const double defaultMealWeight = 0.40;
  static const double defaultWorkoutWeight = 0.30;
  static const double defaultWaterWeight = 0.20;
  static const double defaultCalorieWeight = 0.10;

  /// Completion percentage thresholds.
  static const double completedThreshold = 100;
  static const double veryGoodThreshold = 80;
  static const double partialThreshold = 50;

  /// A meal is considered "within target" if actual calories fall within
  /// this fraction of the daily calorie target.
  static const double calorieTargetTolerance = 0.15;

  static const List<String> workoutIntensities = [
    'beginner',
    'intermediate',
    'advanced',
  ];
}
