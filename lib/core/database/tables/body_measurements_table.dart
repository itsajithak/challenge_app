/// Schema for the `body_measurements` table.
class BodyMeasurementsTable {
  BodyMeasurementsTable._();

  static const String tableName = 'body_measurements';

  static const String colId = 'id';
  static const String colWaist = 'waist';
  static const String colChest = 'chest';
  static const String colHip = 'hip';
  static const String colNeck = 'neck';
  static const String colArm = 'arm';
  static const String colThigh = 'thigh';
  static const String colLoggedAt = 'logged_at';
  static const String colDayId = 'day_id';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colWaist REAL,
      $colChest REAL,
      $colHip REAL,
      $colNeck REAL,
      $colArm REAL,
      $colThigh REAL,
      $colLoggedAt TEXT NOT NULL,
      $colDayId INTEGER,
      FOREIGN KEY ($colDayId) REFERENCES days (id) ON DELETE SET NULL
    )
  ''';
}
