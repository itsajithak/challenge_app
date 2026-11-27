import '../../entities/daily_completion.dart';
import '../app_database.dart';
import '../tables/daily_completion_table.dart';

/// Data access for the `daily_completion` table.
class CompletionDao {
  CompletionDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<DailyCompletion?> getByDayId(int dayId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      DailyCompletionTable.tableName,
      where: '${DailyCompletionTable.colDayId} = ?',
      whereArgs: [dayId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  Future<List<DailyCompletion>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query(DailyCompletionTable.tableName);
    return rows.map(_fromMap).toList();
  }

  /// Inserts or replaces the completion row for [dayId] (upsert on the
  /// unique `day_id` column).
  Future<void> upsert({
    required int dayId,
    required double mealPercentage,
    required double workoutPercentage,
    required double waterPercentage,
    required double caloriePercentage,
    required double overallPercentage,
    required CompletionStatus status,
    String? completedAt,
  }) async {
    final db = await _appDatabase.database;
    final now = DateTime.now().toIso8601String();
    final existing = await getByDayId(dayId);

    final values = {
      DailyCompletionTable.colDayId: dayId,
      DailyCompletionTable.colMealPercentage: mealPercentage,
      DailyCompletionTable.colWorkoutPercentage: workoutPercentage,
      DailyCompletionTable.colWaterPercentage: waterPercentage,
      DailyCompletionTable.colCaloriePercentage: caloriePercentage,
      DailyCompletionTable.colOverallPercentage: overallPercentage,
      DailyCompletionTable.colStatus: status.value,
      DailyCompletionTable.colCompletedAt: completedAt,
      DailyCompletionTable.colUpdatedAt: now,
    };

    if (existing == null) {
      await db.insert(DailyCompletionTable.tableName, {
        ...values,
        DailyCompletionTable.colCreatedAt: now,
      });
    } else {
      await db.update(
        DailyCompletionTable.tableName,
        values,
        where: '${DailyCompletionTable.colDayId} = ?',
        whereArgs: [dayId],
      );
    }
  }

  DailyCompletion _fromMap(Map<String, Object?> map) => DailyCompletion(
    id: map[DailyCompletionTable.colId] as int,
    dayId: map[DailyCompletionTable.colDayId] as int,
    mealPercentage: (map[DailyCompletionTable.colMealPercentage] as num)
        .toDouble(),
    workoutPercentage:
        (map[DailyCompletionTable.colWorkoutPercentage] as num).toDouble(),
    waterPercentage: (map[DailyCompletionTable.colWaterPercentage] as num)
        .toDouble(),
    caloriePercentage: (map[DailyCompletionTable.colCaloriePercentage] as num)
        .toDouble(),
    overallPercentage: (map[DailyCompletionTable.colOverallPercentage] as num)
        .toDouble(),
    status: CompletionStatusX.fromValue(
      map[DailyCompletionTable.colStatus] as String,
    ),
    completedAt: map[DailyCompletionTable.colCompletedAt] as String?,
  );
}
