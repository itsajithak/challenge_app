import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/water_entries_table.dart';
import '../../domain/entities/water_entry.dart';

class WaterLocalDataSource {
  WaterLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<int> addEntry({required int dayId, required int amountMl}) async {
    final db = await _appDatabase.database;
    return db.insert(WaterEntriesTable.tableName, {
      WaterEntriesTable.colDayId: dayId,
      WaterEntriesTable.colAmountMl: amountMl,
      WaterEntriesTable.colLoggedAt: DateTime.now().toIso8601String(),
    });
  }

  Future<void> deleteEntry(int id) async {
    final db = await _appDatabase.database;
    await db.delete(
      WaterEntriesTable.tableName,
      where: '${WaterEntriesTable.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<WaterEntry>> getEntriesForDay(int dayId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      WaterEntriesTable.tableName,
      where: '${WaterEntriesTable.colDayId} = ?',
      whereArgs: [dayId],
      orderBy: '${WaterEntriesTable.colLoggedAt} ASC',
    );
    return rows.map(_fromMap).toList();
  }

  Future<int> getTotalForDay(int dayId) async {
    final db = await _appDatabase.database;
    final result = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COALESCE(SUM(${WaterEntriesTable.colAmountMl}), 0) FROM ${WaterEntriesTable.tableName} WHERE ${WaterEntriesTable.colDayId} = ?',
        [dayId],
      ),
    );
    return result ?? 0;
  }

  Future<Map<int, int>> getTotalsForDays(List<int> dayIds) async {
    if (dayIds.isEmpty) return {};
    final db = await _appDatabase.database;
    final placeholders = List.filled(dayIds.length, '?').join(', ');
    final rows = await db.rawQuery(
      '''
      SELECT ${WaterEntriesTable.colDayId} AS day_id,
             SUM(${WaterEntriesTable.colAmountMl}) AS total
      FROM ${WaterEntriesTable.tableName}
      WHERE ${WaterEntriesTable.colDayId} IN ($placeholders)
      GROUP BY ${WaterEntriesTable.colDayId}
      ''',
      dayIds,
    );
    return {
      for (final row in rows)
        row['day_id'] as int: (row['total'] as num).toInt(),
    };
  }

  WaterEntry _fromMap(Map<String, Object?> map) => WaterEntry(
    id: map[WaterEntriesTable.colId] as int,
    dayId: map[WaterEntriesTable.colDayId] as int,
    amountMl: map[WaterEntriesTable.colAmountMl] as int,
    loggedAt: map[WaterEntriesTable.colLoggedAt] as String,
  );
}
