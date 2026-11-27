/// Schema for the `weight_entries` table.
class WeightEntriesTable {
  WeightEntriesTable._();

  static const String tableName = 'weight_entries';

  static const String colId = 'id';
  static const String colWeight = 'weight';
  static const String colLoggedAt = 'logged_at';
  static const String colDayId = 'day_id';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colWeight REAL NOT NULL,
      $colLoggedAt TEXT NOT NULL,
      $colDayId INTEGER,
      FOREIGN KEY ($colDayId) REFERENCES days (id) ON DELETE SET NULL
    )
  ''';
}
