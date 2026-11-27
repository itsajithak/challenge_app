/// Schema for the `meals` table — reusable meal templates.
class MealsTable {
  MealsTable._();

  static const String tableName = 'meals';

  static const String colId = 'id';
  static const String colName = 'name';
  static const String colMealType = 'meal_type';
  static const String colDescription = 'description';
  static const String colCalories = 'calories';
  static const String colProtein = 'protein';
  static const String colCarbs = 'carbs';
  static const String colFat = 'fat';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colName TEXT NOT NULL,
      $colMealType TEXT NOT NULL,
      $colDescription TEXT,
      $colCalories INTEGER NOT NULL DEFAULT 0,
      $colProtein REAL NOT NULL DEFAULT 0,
      $colCarbs REAL NOT NULL DEFAULT 0,
      $colFat REAL NOT NULL DEFAULT 0
    )
  ''';
}

/// Values stored in [MealsTable.colMealType].
class MealTypeValue {
  MealTypeValue._();

  static const String breakfast = 'breakfast';
  static const String lunch = 'lunch';
  static const String snack = 'snack';
  static const String dinner = 'dinner';

  static const List<String> all = [breakfast, lunch, snack, dinner];
}
