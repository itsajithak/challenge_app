import 'package:equatable/equatable.dart';

import 'workout_exercise.dart';

/// The workout scheduled for a specific day, with its exercises and the
/// set of exercise ids the user has already checked off.
class DailyWorkoutView extends Equatable {
  const DailyWorkoutView({
    required this.dailyWorkoutId,
    required this.dayId,
    required this.workoutId,
    required this.workoutName,
    this.description,
    required this.durationMinutes,
    required this.caloriesEstimate,
    required this.intensity,
    required this.workoutType,
    required this.completed,
    this.completedAt,
    required this.completedExerciseIds,
    required this.exercises,
  });

  final int dailyWorkoutId;
  final int dayId;
  final int workoutId;
  final String workoutName;
  final String? description;
  final int durationMinutes;
  final int caloriesEstimate;
  final String intensity;
  final String workoutType;
  final bool completed;
  final String? completedAt;
  final Set<int> completedExerciseIds;
  final List<WorkoutExercise> exercises;

  bool isExerciseCompleted(int exerciseId) =>
      completedExerciseIds.contains(exerciseId);

  int get completedExerciseCount => exercises
      .where((exercise) => completedExerciseIds.contains(exercise.id))
      .length;

  @override
  List<Object?> get props => [
    dailyWorkoutId,
    dayId,
    workoutId,
    workoutName,
    description,
    durationMinutes,
    caloriesEstimate,
    intensity,
    workoutType,
    completed,
    completedAt,
    completedExerciseIds,
    exercises,
  ];
}
