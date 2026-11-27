import '../entities/daily_workout_view.dart';

abstract class WorkoutRepository {
  Future<DailyWorkoutView?> getDailyWorkout(int dayId);

  Future<void> toggleExercise({
    required DailyWorkoutView workout,
    required int exerciseId,
  });

  Future<void> setCompleted(int dailyWorkoutId, bool completed);

  Future<bool> isCompleted(int dayId);
}
