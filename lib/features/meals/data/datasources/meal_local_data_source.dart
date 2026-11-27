import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/daily_meals_table.dart';
import '../../../../core/database/tables/meal_ingredients_table.dart';
import '../../../../core/database/tables/meals_table.dart';
import '../../domain/entities/daily_meal_view.dart';
import '../../domain/entities/ingredient.dart';
import '../../domain/entities/meal_template.dart';
import '../../domain/entities/meal_type.dart';

class NewIngredient {
  const NewIngredient({
    required this.name,
    required this.quantity,
    required this.unit,
  });

  final String name;
  final double quantity;
  final String unit;
}

/// Local SQLite access for `meals`, `meal_ingredients` and `daily_meals`.
class MealLocalDataSource {
  MealLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<int> mealCount() async {
    final db = await _appDatabase.database;
    final rows = await db.query(MealsTable.tableName);
    return rows.length;
  }

  /// Ids of every template of [mealType], in insertion order — matches
  /// the order they were declared in [MealSeedData].
  Future<List<int>> getMealIdsByType(MealType mealType) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      MealsTable.tableName,
      columns: [MealsTable.colId],
      where: '${MealsTable.colMealType} = ?',
      whereArgs: [mealType.value],
      orderBy: '${MealsTable.colId} ASC',
    );
    return rows.map((row) => row[MealsTable.colId] as int).toList();
  }

  Future<int> insertMealTemplate({
    required String name,
    required MealType mealType,
    String? description,
    required int calories,
    double protein = 0,
    double carbs = 0,
    double fat = 0,
  }) async {
    final db = await _appDatabase.database;
    return db.insert(MealsTable.tableName, {
      MealsTable.colName: name,
      MealsTable.colMealType: mealType.value,
      MealsTable.colDescription: description,
      MealsTable.colCalories: calories,
      MealsTable.colProtein: protein,
      MealsTable.colCarbs: carbs,
      MealsTable.colFat: fat,
    });
  }

  Future<void> insertIngredients(
    int mealId,
    List<NewIngredient> ingredients,
  ) async {
    final db = await _appDatabase.database;
    final batch = db.batch();
    for (final ingredient in ingredients) {
      batch.insert(MealIngredientsTable.tableName, {
        MealIngredientsTable.colMealId: mealId,
        MealIngredientsTable.colIngredientName: ingredient.name,
        MealIngredientsTable.colQuantity: ingredient.quantity,
        MealIngredientsTable.colUnit: ingredient.unit,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<int> scheduleDailyMeal({
    required int dayId,
    required int mealId,
    required String scheduledTime,
  }) async {
    final db = await _appDatabase.database;
    return db.insert(DailyMealsTable.tableName, {
      DailyMealsTable.colDayId: dayId,
      DailyMealsTable.colMealId: mealId,
      DailyMealsTable.colScheduledTime: scheduledTime,
      DailyMealsTable.colCompleted: 0,
      DailyMealsTable.colServingMultiplier: 1.0,
    });
  }

  Future<List<DailyMealView>> getDailyMeals(int dayId) async {
    final db = await _appDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT dm.${DailyMealsTable.colId} AS daily_meal_id,
             dm.${DailyMealsTable.colDayId} AS day_id,
             dm.${DailyMealsTable.colMealId} AS meal_id,
             dm.${DailyMealsTable.colScheduledTime} AS scheduled_time,
             dm.${DailyMealsTable.colCompleted} AS completed,
             dm.${DailyMealsTable.colCompletedAt} AS completed_at,
             dm.${DailyMealsTable.colServingMultiplier} AS serving_multiplier,
             dm.${DailyMealsTable.colCustomCalories} AS custom_calories,
             dm.${DailyMealsTable.colNotes} AS notes,
             m.${MealsTable.colName} AS meal_name,
             m.${MealsTable.colMealType} AS meal_type,
             m.${MealsTable.colDescription} AS description,
             m.${MealsTable.colCalories} AS base_calories,
             m.${MealsTable.colProtein} AS protein,
             m.${MealsTable.colCarbs} AS carbs,
             m.${MealsTable.colFat} AS fat
      FROM ${DailyMealsTable.tableName} dm
      JOIN ${MealsTable.tableName} m ON m.${MealsTable.colId} = dm.${DailyMealsTable.colMealId}
      WHERE dm.${DailyMealsTable.colDayId} = ?
      ORDER BY dm.${DailyMealsTable.colScheduledTime} ASC
      ''',
      [dayId],
    );
    return rows.map(_dailyMealFromMap).toList();
  }

  Future<DailyMealView?> getDailyMealById(int dailyMealId) async {
    final db = await _appDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT dm.${DailyMealsTable.colId} AS daily_meal_id,
             dm.${DailyMealsTable.colDayId} AS day_id,
             dm.${DailyMealsTable.colMealId} AS meal_id,
             dm.${DailyMealsTable.colScheduledTime} AS scheduled_time,
             dm.${DailyMealsTable.colCompleted} AS completed,
             dm.${DailyMealsTable.colCompletedAt} AS completed_at,
             dm.${DailyMealsTable.colServingMultiplier} AS serving_multiplier,
             dm.${DailyMealsTable.colCustomCalories} AS custom_calories,
             dm.${DailyMealsTable.colNotes} AS notes,
             m.${MealsTable.colName} AS meal_name,
             m.${MealsTable.colMealType} AS meal_type,
             m.${MealsTable.colDescription} AS description,
             m.${MealsTable.colCalories} AS base_calories,
             m.${MealsTable.colProtein} AS protein,
             m.${MealsTable.colCarbs} AS carbs,
             m.${MealsTable.colFat} AS fat
      FROM ${DailyMealsTable.tableName} dm
      JOIN ${MealsTable.tableName} m ON m.${MealsTable.colId} = dm.${DailyMealsTable.colMealId}
      WHERE dm.${DailyMealsTable.colId} = ?
      LIMIT 1
      ''',
      [dailyMealId],
    );
    if (rows.isEmpty) return null;
    return _dailyMealFromMap(rows.first);
  }

  Future<List<Ingredient>> getIngredientsForMeal(int mealId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      MealIngredientsTable.tableName,
      where: '${MealIngredientsTable.colMealId} = ?',
      whereArgs: [mealId],
    );
    return rows.map(_ingredientFromMap).toList();
  }

  Future<void> setCompleted(int dailyMealId, bool completed) async {
    final db = await _appDatabase.database;
    await db.update(
      DailyMealsTable.tableName,
      {
        DailyMealsTable.colCompleted: completed ? 1 : 0,
        DailyMealsTable.colCompletedAt: completed
            ? DateTime.now().toIso8601String()
            : null,
      },
      where: '${DailyMealsTable.colId} = ?',
      whereArgs: [dailyMealId],
    );
  }

  Future<void> updateServing(
    int dailyMealId, {
    double? servingMultiplier,
    int? customCalories,
    bool clearCustomCalories = false,
    String? notes,
  }) async {
    final db = await _appDatabase.database;
    final values = <String, Object?>{};
    if (servingMultiplier != null) {
      values[DailyMealsTable.colServingMultiplier] = servingMultiplier;
    }
    if (clearCustomCalories) {
      values[DailyMealsTable.colCustomCalories] = null;
    } else if (customCalories != null) {
      values[DailyMealsTable.colCustomCalories] = customCalories;
    }
    if (notes != null) {
      values[DailyMealsTable.colNotes] = notes;
    }
    if (values.isEmpty) return;
    await db.update(
      DailyMealsTable.tableName,
      values,
      where: '${DailyMealsTable.colId} = ?',
      whereArgs: [dailyMealId],
    );
  }

  Future<(int completed, int total)> completionCounts(int dayId) async {
    final db = await _appDatabase.database;
    final total =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM ${DailyMealsTable.tableName} WHERE ${DailyMealsTable.colDayId} = ?',
            [dayId],
          ),
        ) ??
        0;
    final completed =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM ${DailyMealsTable.tableName} WHERE ${DailyMealsTable.colDayId} = ? AND ${DailyMealsTable.colCompleted} = 1',
            [dayId],
          ),
        ) ??
        0;
    return (completed, total);
  }

  Future<int> consumedCalories(int dayId) async {
    final meals = await getDailyMeals(dayId);
    return meals
        .where((m) => m.completed)
        .fold<int>(0, (sum, m) => sum + m.effectiveCalories);
  }

  Future<int> plannedCalories(int dayId) async {
    final meals = await getDailyMeals(dayId);
    return meals.fold<int>(0, (sum, m) => sum + m.effectiveCalories);
  }

  Future<List<AggregatedIngredient>> aggregatedIngredientsForDays(
    List<int> dayIds,
  ) async {
    if (dayIds.isEmpty) return [];
    final db = await _appDatabase.database;
    final placeholders = List.filled(dayIds.length, '?').join(', ');
    final rows = await db.rawQuery(
      '''
      SELECT mi.${MealIngredientsTable.colIngredientName} AS name,
             mi.${MealIngredientsTable.colUnit} AS unit,
             SUM(mi.${MealIngredientsTable.colQuantity} * dm.${DailyMealsTable.colServingMultiplier}) AS total_quantity
      FROM ${DailyMealsTable.tableName} dm
      JOIN ${MealIngredientsTable.tableName} mi ON mi.${MealIngredientsTable.colMealId} = dm.${DailyMealsTable.colMealId}
      WHERE dm.${DailyMealsTable.colDayId} IN ($placeholders)
      GROUP BY mi.${MealIngredientsTable.colIngredientName}, mi.${MealIngredientsTable.colUnit}
      ORDER BY name ASC
      ''',
      dayIds,
    );
    return rows
        .map(
          (row) => AggregatedIngredient(
            name: row['name'] as String,
            quantity: (row['total_quantity'] as num).toDouble(),
            unit: row['unit'] as String,
          ),
        )
        .toList();
  }

  MealTemplate mealTemplateFromDailyMeal(DailyMealView view) => MealTemplate(
    id: view.mealId,
    name: view.mealName,
    mealType: view.mealType,
    description: view.description,
    calories: view.baseCalories,
    protein: view.protein,
    carbs: view.carbs,
    fat: view.fat,
  );

  DailyMealView _dailyMealFromMap(Map<String, Object?> map) => DailyMealView(
    dailyMealId: map['daily_meal_id'] as int,
    dayId: map['day_id'] as int,
    mealId: map['meal_id'] as int,
    mealName: map['meal_name'] as String,
    mealType: MealTypeX.fromValue(map['meal_type'] as String),
    description: map['description'] as String?,
    scheduledTime: map['scheduled_time'] as String,
    completed: (map['completed'] as int) == 1,
    completedAt: map['completed_at'] as String?,
    servingMultiplier: (map['serving_multiplier'] as num).toDouble(),
    baseCalories: map['base_calories'] as int,
    customCalories: map['custom_calories'] as int?,
    protein: (map['protein'] as num).toDouble(),
    carbs: (map['carbs'] as num).toDouble(),
    fat: (map['fat'] as num).toDouble(),
    notes: map['notes'] as String?,
  );

  Ingredient _ingredientFromMap(Map<String, Object?> map) => Ingredient(
    id: map[MealIngredientsTable.colId] as int,
    mealId: map[MealIngredientsTable.colMealId] as int,
    name: map[MealIngredientsTable.colIngredientName] as String,
    quantity: (map[MealIngredientsTable.colQuantity] as num).toDouble(),
    unit: map[MealIngredientsTable.colUnit] as String,
  );
}
