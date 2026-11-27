import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/reminders_table.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/reminder.dart';

class ReminderLocalDataSource {
  ReminderLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<int> count() async {
    final db = await _appDatabase.database;
    final rows = await db.query(RemindersTable.tableName);
    return rows.length;
  }

  Future<void> insertDefault({
    required String type,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    final db = await _appDatabase.database;
    await db.insert(RemindersTable.tableName, {
      RemindersTable.colType: type,
      RemindersTable.colTitle: title,
      RemindersTable.colBody: body,
      RemindersTable.colTime: AppDateUtils.formatHourMinute(hour, minute),
      RemindersTable.colEnabled: 1,
    });
  }

  Future<List<Reminder>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      RemindersTable.tableName,
      orderBy: '${RemindersTable.colTime} ASC',
    );
    return rows.map(_fromMap).toList();
  }

  Future<void> update(Reminder reminder) async {
    final db = await _appDatabase.database;
    await db.update(
      RemindersTable.tableName,
      {
        RemindersTable.colTitle: reminder.title,
        RemindersTable.colBody: reminder.body,
        RemindersTable.colTime: AppDateUtils.formatHourMinute(
          reminder.hour,
          reminder.minute,
        ),
        RemindersTable.colEnabled: reminder.enabled ? 1 : 0,
      },
      where: '${RemindersTable.colId} = ?',
      whereArgs: [reminder.id],
    );
  }

  Reminder _fromMap(Map<String, Object?> map) {
    final (hour, minute) = AppDateUtils.parseHourMinute(
      map[RemindersTable.colTime] as String,
    );
    return Reminder(
      id: map[RemindersTable.colId] as int,
      type: map[RemindersTable.colType] as String,
      title: map[RemindersTable.colTitle] as String,
      body: map[RemindersTable.colBody] as String,
      hour: hour,
      minute: minute,
      enabled: (map[RemindersTable.colEnabled] as int) == 1,
    );
  }
}
