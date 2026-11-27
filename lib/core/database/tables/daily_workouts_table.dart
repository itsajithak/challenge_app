/// Schema for the `daily_workouts` table — links a day to a workout template.
class DailyWorkoutsTable {
  DailyWorkoutsTable._();

  static const String tableName = 'daily_workouts';

  static const String colId = 'id';
  static const String colDayId = 'day_id';
  static const String colWorkoutId = 'workout_id';
  static const String colCompleted = 'completed';
  static const String colCompletedAt = 'completed_at';
  static const String colCompletedExerciseIds = 'completed_exercise_ids';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colDayId INTEGER NOT NULL,
      $colWorkoutId INTEGER NOT NULL,
      $colCompleted INTEGER NOT NULL DEFAULT 0,
      $colCompletedAt TEXT,
      $colCompletedExerciseIds TEXT NOT NULL DEFAULT '',
      FOREIGN KEY ($colDayId) REFERENCES days (id) ON DELETE CASCADE,
      FOREIGN KEY ($colWorkoutId) REFERENCES workouts (id) ON DELETE CASCADE
    )
  ''';
}
