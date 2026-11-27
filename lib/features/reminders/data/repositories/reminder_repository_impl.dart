import '../../../../core/notifications/notification_service.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasources/reminder_local_data_source.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  ReminderRepositoryImpl(this._dataSource, this._notificationService);

  final ReminderLocalDataSource _dataSource;
  final NotificationService _notificationService;

  @override
  Future<List<Reminder>> getAll() => _dataSource.getAll();

  @override
  Future<void> update(Reminder reminder) async {
    await _dataSource.update(reminder);
    if (reminder.enabled) {
      await _notificationService.scheduleDaily(
        id: reminder.notificationId,
        title: reminder.title,
        body: reminder.body,
        hour: reminder.hour,
        minute: reminder.minute,
      );
    } else {
      await _notificationService.cancel(reminder.notificationId);
    }
  }

  @override
  Future<void> rescheduleAll() async {
    final reminders = await _dataSource.getAll();
    for (final reminder in reminders) {
      if (reminder.enabled) {
        await _notificationService.scheduleDaily(
          id: reminder.notificationId,
          title: reminder.title,
          body: reminder.body,
          hour: reminder.hour,
          minute: reminder.minute,
        );
      } else {
        await _notificationService.cancel(reminder.notificationId);
      }
    }
  }
}
