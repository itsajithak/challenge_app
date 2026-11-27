import 'package:sqflite/sqflite.dart';

import '../../entities/day.dart';
import '../../entities/day_status.dart';
import '../app_database.dart';
import '../tables/days_table.dart';

/// Data access for the `days` table.
class DayDao {
  DayDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<int> count() async {
    final db = await _appDatabase.database;
    final result = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM ${DaysTable.tableName}'),
    );
    return result ?? 0;
  }

  /// Inserts all 100 days in a single transaction. Safe to call only once
  /// — callers must check [count] first to avoid duplicating the plan.
  Future<void> insertAll(List<Day> days) async {
    final db = await _appDatabase.database;
    final batch = db.batch();
    for (final day in days) {
      batch.insert(DaysTable.tableName, _toMap(day));
    }
    await batch.commit(noResult: true);
  }

  Future<Day?> getByDayNumber(int dayNumber) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      DaysTable.tableName,
      where: '${DaysTable.colDayNumber} = ?',
      whereArgs: [dayNumber],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  Future<Day?> getByDate(String date) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      DaysTable.tableName,
      where: '${DaysTable.colDate} = ?',
      whereArgs: [date],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  Future<Day?> getById(int id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      DaysTable.tableName,
      where: '${DaysTable.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  Future<List<Day>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      DaysTable.tableName,
      orderBy: '${DaysTable.colDayNumber} ASC',
    );
    return rows.map(_fromMap).toList();
  }

  Future<void> updateStatusAndCompletion({
    required int dayId,
    required DayStatus status,
    required double completionPercentage,
  }) async {
    final db = await _appDatabase.database;
    await db.update(
      DaysTable.tableName,
      {
        DaysTable.colStatus: status.value,
        DaysTable.colCompletionPercentage: completionPercentage,
      },
      where: '${DaysTable.colId} = ?',
      whereArgs: [dayId],
    );
  }

  Map<String, Object?> _toMap(Day day) => {
    DaysTable.colDayNumber: day.dayNumber,
    DaysTable.colDate: day.date,
    DaysTable.colStatus: day.status.value,
    DaysTable.colCompletionPercentage: day.completionPercentage,
    DaysTable.colCreatedAt: DateTime.now().toIso8601String(),
  };

  Day _fromMap(Map<String, Object?> map) => Day(
    id: map[DaysTable.colId] as int,
    dayNumber: map[DaysTable.colDayNumber] as int,
    date: map[DaysTable.colDate] as String,
    status: DayStatusX.fromValue(map[DaysTable.colStatus] as String),
    completionPercentage: (map[DaysTable.colCompletionPercentage] as num)
        .toDouble(),
  );
}
