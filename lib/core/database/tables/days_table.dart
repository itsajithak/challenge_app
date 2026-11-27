/// Schema for the `days` table — one row per day of the 100-day plan.
class DaysTable {
  DaysTable._();

  static const String tableName = 'days';

  static const String colId = 'id';
  static const String colDayNumber = 'day_number';
  static const String colDate = 'date';
  static const String colStatus = 'status';
  static const String colCompletionPercentage = 'completion_percentage';
  static const String colCreatedAt = 'created_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colDayNumber INTEGER NOT NULL UNIQUE,
      $colDate TEXT NOT NULL UNIQUE,
      $colStatus TEXT NOT NULL,
      $colCompletionPercentage REAL NOT NULL DEFAULT 0,
      $colCreatedAt TEXT NOT NULL
    )
  ''';
}

/// Status values stored in [DaysTable.colStatus].
class DayStatusValue {
  DayStatusValue._();

  static const String future = 'future';
  static const String today = 'today';
  static const String completed = 'completed';
  static const String veryGood = 'very_good';
  static const String partial = 'partial';
  static const String missed = 'missed';
}
