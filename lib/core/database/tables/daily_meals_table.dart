/// Schema for the `daily_meals` table — links a day to a meal template,
/// with per-day overrides so editing a day never mutates the template.
class DailyMealsTable {
  DailyMealsTable._();

  static const String tableName = 'daily_meals';

  static const String colId = 'id';
  static const String colDayId = 'day_id';
  static const String colMealId = 'meal_id';
  static const String colScheduledTime = 'scheduled_time';
  static const String colCompleted = 'completed';
  static const String colCompletedAt = 'completed_at';
  static const String colServingMultiplier = 'serving_multiplier';
  static const String colCustomCalories = 'custom_calories';
  static const String colNotes = 'notes';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colDayId INTEGER NOT NULL,
      $colMealId INTEGER NOT NULL,
      $colScheduledTime TEXT NOT NULL,
      $colCompleted INTEGER NOT NULL DEFAULT 0,
      $colCompletedAt TEXT,
      $colServingMultiplier REAL NOT NULL DEFAULT 1.0,
      $colCustomCalories INTEGER,
      $colNotes TEXT,
      FOREIGN KEY ($colDayId) REFERENCES days (id) ON DELETE CASCADE,
      FOREIGN KEY ($colMealId) REFERENCES meals (id) ON DELETE CASCADE
    )
  ''';
}
