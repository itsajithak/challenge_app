import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/notifications/notification_service.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import 'reminder_state.dart';

class ReminderCubit extends Cubit<ReminderState> {
  ReminderCubit({
    required ReminderRepository reminderRepository,
    required NotificationService notificationService,
  }) : _reminderRepository = reminderRepository,
       _notificationService = notificationService,
       super(const ReminderLoading());

  final ReminderRepository _reminderRepository;
  final NotificationService _notificationService;

  Future<void> load() async {
    emit(const ReminderLoading());
    try {
      final reminders = await _reminderRepository.getAll();
      emit(ReminderLoaded(reminders));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<bool> requestPermission() => _notificationService.requestPermission();

  Future<void> setEnabled(Reminder reminder, bool enabled) async {
    await _reminderRepository.update(reminder.copyWith(enabled: enabled));
    await load();
  }

  Future<void> updateTime(Reminder reminder, int hour, int minute) async {
    await _reminderRepository.update(reminder.copyWith(hour: hour, minute: minute));
    await load();
  }

  Future<void> updateText(Reminder reminder, {String? title, String? body}) async {
    await _reminderRepository.update(reminder.copyWith(title: title, body: body));
    await load();
  }
}
