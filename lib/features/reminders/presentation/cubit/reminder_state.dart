import 'package:equatable/equatable.dart';

import '../../domain/entities/reminder.dart';

abstract class ReminderState extends Equatable {
  const ReminderState();

  @override
  List<Object?> get props => [];
}

class ReminderLoading extends ReminderState {
  const ReminderLoading();
}

class ReminderLoaded extends ReminderState {
  const ReminderLoaded(this.reminders);

  final List<Reminder> reminders;

  @override
  List<Object?> get props => [reminders];
}

class ReminderError extends ReminderState {
  const ReminderError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
