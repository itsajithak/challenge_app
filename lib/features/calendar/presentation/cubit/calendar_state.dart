import 'package:equatable/equatable.dart';

import '../../../../core/entities/day.dart';
import '../../../../core/services/streak_calculator.dart';

abstract class CalendarState extends Equatable {
  const CalendarState();

  @override
  List<Object?> get props => [];
}

class CalendarLoading extends CalendarState {
  const CalendarLoading();
}

class CalendarLoaded extends CalendarState {
  const CalendarLoaded({required this.days, required this.stats});

  final List<Day> days;
  final StreakStats stats;

  @override
  List<Object?> get props => [days, stats];
}

class CalendarError extends CalendarState {
  const CalendarError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
