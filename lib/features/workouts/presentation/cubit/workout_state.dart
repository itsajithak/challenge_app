import 'package:equatable/equatable.dart';

import '../../domain/entities/daily_workout_view.dart';

abstract class WorkoutState extends Equatable {
  const WorkoutState();

  @override
  List<Object?> get props => [];
}

class WorkoutInitial extends WorkoutState {
  const WorkoutInitial();
}

class WorkoutLoading extends WorkoutState {
  const WorkoutLoading();
}

class WorkoutLoaded extends WorkoutState {
  const WorkoutLoaded(this.workout);

  final DailyWorkoutView workout;

  @override
  List<Object?> get props => [workout];
}

class WorkoutCompleted extends WorkoutState {
  const WorkoutCompleted(this.workout);

  final DailyWorkoutView workout;

  @override
  List<Object?> get props => [workout];
}

class WorkoutError extends WorkoutState {
  const WorkoutError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
