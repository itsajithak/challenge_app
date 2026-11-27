/// Schema for the `daily_completion` table — the end-of-day evaluation
/// result for a single day.
class DailyCompletionTable {
  DailyCompletionTable._();

  static const String tableName = 'daily_completion';

  static const String colId = 'id';
  static const String colDayId = 'day_id';
  static const String colMealPercentage = 'meal_percentage';
  static const String colWorkoutPercentage = 'workout_percentage';
  static const String colWaterPercentage = 'water_percentage';
  static const String colCaloriePercentage = 'calorie_percentage';
  static const String colOverallPercentage = 'overall_percentage';
  static const String colStatus = 'status';
  static const String colCompletedAt = 'completed_at';
  static const String colCreatedAt = 'created_at';
  static const String colUpdatedAt = 'updated_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colDayId INTEGER NOT NULL UNIQUE,
      $colMealPercentage REAL NOT NULL DEFAULT 0,
      $colWorkoutPercentage REAL NOT NULL DEFAULT 0,
      $colWaterPercentage REAL NOT NULL DEFAULT 0,
      $colCaloriePercentage REAL NOT NULL DEFAULT 0,
      $colOverallPercentage REAL NOT NULL DEFAULT 0,
      $colStatus TEXT NOT NULL,
      $colCompletedAt TEXT,
      $colCreatedAt TEXT NOT NULL,
      $colUpdatedAt TEXT NOT NULL,
      FOREIGN KEY ($colDayId) REFERENCES days (id) ON DELETE CASCADE
    )
  ''';
}

/// Overall status values stored in [DailyCompletionTable.colStatus].
class CompletionStatusValue {
  CompletionStatusValue._();

  static const String completed = 'completed';
  static const String veryGood = 'very_good';
  static const String partial = 'partial';
  static const String missed = 'missed';
}
