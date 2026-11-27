import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/weight_entries_table.dart';
import '../../domain/entities/weight_entry.dart';

class WeightLocalDataSource {
  WeightLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<int> addEntry({
    required double weight,
    int? dayId,
    String? loggedAt,
  }) async {
    final db = await _appDatabase.database;
    return db.insert(WeightEntriesTable.tableName, {
      WeightEntriesTable.colWeight: weight,
      WeightEntriesTable.colLoggedAt:
          loggedAt ?? DateTime.now().toIso8601String(),
      WeightEntriesTable.colDayId: dayId,
    });
  }

  Future<void> deleteEntry(int id) async {
    final db = await _appDatabase.database;
    await db.delete(
      WeightEntriesTable.tableName,
      where: '${WeightEntriesTable.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<WeightEntry>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      WeightEntriesTable.tableName,
      orderBy: '${WeightEntriesTable.colLoggedAt} ASC',
    );
    return rows.map(_fromMap).toList();
  }

  Future<WeightEntry?> getLatest() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      WeightEntriesTable.tableName,
      orderBy: '${WeightEntriesTable.colLoggedAt} DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  Future<WeightEntry?> getForDay(int dayId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      WeightEntriesTable.tableName,
      where: '${WeightEntriesTable.colDayId} = ?',
      whereArgs: [dayId],
      orderBy: '${WeightEntriesTable.colLoggedAt} DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  WeightEntry _fromMap(Map<String, Object?> map) => WeightEntry(
    id: map[WeightEntriesTable.colId] as int,
    weight: (map[WeightEntriesTable.colWeight] as num).toDouble(),
    loggedAt: map[WeightEntriesTable.colLoggedAt] as String,
    dayId: map[WeightEntriesTable.colDayId] as int?,
  );
}
