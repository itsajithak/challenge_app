/// Schema for the `daily_tasks` table — generic timeline tasks for a day
/// that are not already represented by meals/workout completion (e.g.
/// "Morning water + breakfast prep", "Final water & daily review").
class DailyTasksTable {
  DailyTasksTable._();

  static const String tableName = 'daily_tasks';

  static const String colId = 'id';
  static const String colDayId = 'day_id';
  static const String colTaskType = 'task_type';
  static const String colTitle = 'title';
  static const String colDescription = 'description';
  static const String colScheduledTime = 'scheduled_time';
  static const String colCompleted = 'completed';
  static const String colCompletedAt = 'completed_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colDayId INTEGER NOT NULL,
      $colTaskType TEXT NOT NULL,
      $colTitle TEXT NOT NULL,
      $colDescription TEXT,
      $colScheduledTime TEXT NOT NULL,
      $colCompleted INTEGER NOT NULL DEFAULT 0,
      $colCompletedAt TEXT,
      FOREIGN KEY ($colDayId) REFERENCES days (id) ON DELETE CASCADE
    )
  ''';
}

/// Values stored in [DailyTasksTable.colTaskType].
class DailyTaskTypeValue {
  DailyTaskTypeValue._();

  static const String morningPrep = 'morning_prep';
  static const String finalReview = 'final_review';
}
