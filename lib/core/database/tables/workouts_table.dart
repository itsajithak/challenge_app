/// Schema for the `workouts` table — reusable workout templates.
class WorkoutsTable {
  WorkoutsTable._();

  static const String tableName = 'workouts';

  static const String colId = 'id';
  static const String colName = 'name';
  static const String colDescription = 'description';
  static const String colDurationMinutes = 'duration_minutes';
  static const String colCaloriesEstimate = 'calories_estimate';
  static const String colIntensity = 'intensity';
  static const String colWorkoutType = 'workout_type';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colName TEXT NOT NULL,
      $colDescription TEXT,
      $colDurationMinutes INTEGER NOT NULL DEFAULT 0,
      $colCaloriesEstimate INTEGER NOT NULL DEFAULT 0,
      $colIntensity TEXT NOT NULL,
      $colWorkoutType TEXT NOT NULL
    )
  ''';
}

/// Values stored in [WorkoutsTable.colIntensity].
class IntensityLevel {
  IntensityLevel._();

  static const String beginner = 'beginner';
  static const String intermediate = 'intermediate';
  static const String advanced = 'advanced';

  /// A user-selectable level meaning "ramp automatically with the plan
  /// day", per the 100-day progressive intensity schedule.
  static const String progressive = 'progressive';

  static const List<String> all = [beginner, intermediate, advanced];
  static const List<String> selectable = [
    progressive,
    beginner,
    intermediate,
    advanced,
  ];
}

/// Values for the user's skipping preference. `lowImpact` swaps every
/// "Skipping" exercise for a walking/cycling alternative — used when the
/// user reports joint pain.
class SkippingIntensityValue {
  SkippingIntensityValue._();

  static const String normal = 'normal';
  static const String lowImpact = 'low_impact';

  static const List<String> all = [normal, lowImpact];
}

/// Values stored in [WorkoutsTable.colWorkoutType].
class WorkoutTypeValue {
  WorkoutTypeValue._();

  static const String strength = 'strength';
  static const String skipping = 'skipping';
  static const String walking = 'walking';
  static const String core = 'core';
  static const String mobility = 'mobility';
  static const String recovery = 'recovery';
  static const String fullBody = 'full_body';
  static const String mixed = 'mixed';
}
