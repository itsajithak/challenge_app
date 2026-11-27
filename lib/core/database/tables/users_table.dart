/// Schema for the `users` table — a single-row app profile.
class UsersTable {
  UsersTable._();

  static const String tableName = 'users';

  static const String colId = 'id';
  static const String colName = 'name';
  static const String colGender = 'gender';
  static const String colAge = 'age';
  static const String colHeightCm = 'height_cm';
  static const String colStartingWeight = 'starting_weight';
  static const String colTargetWeight = 'target_weight';
  static const String colDailyCalorieTarget = 'daily_calorie_target';
  static const String colWaterTargetMl = 'water_target_ml';
  static const String colWorkoutIntensity = 'workout_intensity';
  static const String colSkippingIntensity = 'skipping_intensity';
  static const String colStartDate = 'start_date';
  static const String colCreatedAt = 'created_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colName TEXT NOT NULL,
      $colGender TEXT,
      $colAge INTEGER,
      $colHeightCm REAL,
      $colStartingWeight REAL NOT NULL,
      $colTargetWeight REAL,
      $colDailyCalorieTarget INTEGER NOT NULL,
      $colWaterTargetMl INTEGER NOT NULL,
      $colWorkoutIntensity TEXT NOT NULL,
      $colSkippingIntensity TEXT NOT NULL,
      $colStartDate TEXT NOT NULL,
      $colCreatedAt TEXT NOT NULL
    )
  ''';
}
