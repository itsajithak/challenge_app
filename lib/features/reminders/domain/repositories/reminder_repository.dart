import '../entities/reminder.dart';

abstract class ReminderRepository {
  Future<List<Reminder>> getAll();

  Future<void> update(Reminder reminder);

  /// (Re)schedules every enabled reminder's local notification and cancels
  /// the notification for any disabled one.
  Future<void> rescheduleAll();
}
