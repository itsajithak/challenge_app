/// Schema for the `water_entries` table.
class WaterEntriesTable {
  WaterEntriesTable._();

  static const String tableName = 'water_entries';

  static const String colId = 'id';
  static const String colDayId = 'day_id';
  static const String colAmountMl = 'amount_ml';
  static const String colLoggedAt = 'logged_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colDayId INTEGER NOT NULL,
      $colAmountMl INTEGER NOT NULL,
      $colLoggedAt TEXT NOT NULL,
      FOREIGN KEY ($colDayId) REFERENCES days (id) ON DELETE CASCADE
    )
  ''';
}
