/// Schema for the `workout_exercises` table.
class WorkoutExercisesTable {
  WorkoutExercisesTable._();

  static const String tableName = 'workout_exercises';

  static const String colId = 'id';
  static const String colWorkoutId = 'workout_id';
  static const String colName = 'name';
  static const String colSets = 'sets';
  static const String colReps = 'reps';
  static const String colDurationSeconds = 'duration_seconds';
  static const String colRestSeconds = 'rest_seconds';
  static const String colOrderIndex = 'order_index';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colWorkoutId INTEGER NOT NULL,
      $colName TEXT NOT NULL,
      $colSets INTEGER,
      $colReps INTEGER,
      $colDurationSeconds INTEGER,
      $colRestSeconds INTEGER,
      $colOrderIndex INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY ($colWorkoutId) REFERENCES workouts (id) ON DELETE CASCADE
    )
  ''';
}
