import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/daily_tasks_table.dart';
import '../../domain/entities/daily_task.dart';

class DailyTaskLocalDataSource {
  DailyTaskLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<int> insertTask({
    required int dayId,
    required String taskType,
    required String title,
    String? description,
    required String scheduledTime,
  }) async {
    final db = await _appDatabase.database;
    return db.insert(DailyTasksTable.tableName, {
      DailyTasksTable.colDayId: dayId,
      DailyTasksTable.colTaskType: taskType,
      DailyTasksTable.colTitle: title,
      DailyTasksTable.colDescription: description,
      DailyTasksTable.colScheduledTime: scheduledTime,
      DailyTasksTable.colCompleted: 0,
    });
  }

  Future<List<DailyTask>> getForDay(int dayId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      DailyTasksTable.tableName,
      where: '${DailyTasksTable.colDayId} = ?',
      whereArgs: [dayId],
      orderBy: '${DailyTasksTable.colScheduledTime} ASC',
    );
    return rows.map(_fromMap).toList();
  }

  Future<void> setCompleted(int taskId, bool completed) async {
    final db = await _appDatabase.database;
    await db.update(
      DailyTasksTable.tableName,
      {
        DailyTasksTable.colCompleted: completed ? 1 : 0,
        DailyTasksTable.colCompletedAt: completed
            ? DateTime.now().toIso8601String()
            : null,
      },
      where: '${DailyTasksTable.colId} = ?',
      whereArgs: [taskId],
    );
  }

  DailyTask _fromMap(Map<String, Object?> map) => DailyTask(
    id: map[DailyTasksTable.colId] as int,
    dayId: map[DailyTasksTable.colDayId] as int,
    taskType: map[DailyTasksTable.colTaskType] as String,
    title: map[DailyTasksTable.colTitle] as String,
    description: map[DailyTasksTable.colDescription] as String?,
    scheduledTime: map[DailyTasksTable.colScheduledTime] as String,
    completed: (map[DailyTasksTable.colCompleted] as int) == 1,
    completedAt: map[DailyTasksTable.colCompletedAt] as String?,
  );
}
