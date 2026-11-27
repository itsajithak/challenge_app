/// Schema for the `meal_ingredients` table.
class MealIngredientsTable {
  MealIngredientsTable._();

  static const String tableName = 'meal_ingredients';

  static const String colId = 'id';
  static const String colMealId = 'meal_id';
  static const String colIngredientName = 'ingredient_name';
  static const String colQuantity = 'quantity';
  static const String colUnit = 'unit';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colMealId INTEGER NOT NULL,
      $colIngredientName TEXT NOT NULL,
      $colQuantity REAL NOT NULL,
      $colUnit TEXT NOT NULL,
      FOREIGN KEY ($colMealId) REFERENCES ${_MealsRef.tableName} (${_MealsRef.colId}) ON DELETE CASCADE
    )
  ''';
}

class _MealsRef {
  static const String tableName = 'meals';
  static const String colId = 'id';
}
