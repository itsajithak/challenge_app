/// Schema for the `reminders` table.
class RemindersTable {
  RemindersTable._();

  static const String tableName = 'reminders';

  static const String colId = 'id';
  static const String colType = 'type';
  static const String colTitle = 'title';
  static const String colBody = 'body';
  static const String colTime = 'time';
  static const String colEnabled = 'enabled';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colType TEXT NOT NULL UNIQUE,
      $colTitle TEXT NOT NULL,
      $colBody TEXT NOT NULL,
      $colTime TEXT NOT NULL,
      $colEnabled INTEGER NOT NULL DEFAULT 1
    )
  ''';
}

/// Values stored in [RemindersTable.colType].
class ReminderTypeValue {
  ReminderTypeValue._();

  static const String morningWater = 'morning_water';
  static const String breakfast = 'breakfast';
  static const String midMorningWater = 'mid_morning_water';
  static const String lunch = 'lunch';
  static const String eveningSnack = 'evening_snack';
  static const String workout = 'workout';
  static const String dinner = 'dinner';
  static const String finalWater = 'final_water';

  static const List<String> all = [
    morningWater,
    breakfast,
    midMorningWater,
    lunch,
    eveningSnack,
    workout,
    dinner,
    finalWater,
  ];
}
