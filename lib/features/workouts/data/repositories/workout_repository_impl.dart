import '../../domain/entities/daily_workout_view.dart';
import '../../domain/repositories/workout_repository.dart';
import '../datasources/workout_local_data_source.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  WorkoutRepositoryImpl(this._dataSource);

  final WorkoutLocalDataSource _dataSource;

  @override
  Future<DailyWorkoutView?> getDailyWorkout(int dayId) =>
      _dataSource.getDailyWorkout(dayId);

  @override
  Future<void> toggleExercise({
    required DailyWorkoutView workout,
    required int exerciseId,
  }) {
    final updated = {...workout.completedExerciseIds};
    if (!updated.remove(exerciseId)) {
      updated.add(exerciseId);
    }
    return _dataSource.toggleExercise(
      dailyWorkoutId: workout.dailyWorkoutId,
      completedExerciseIds: updated,
    );
  }

  @override
  Future<void> setCompleted(int dailyWorkoutId, bool completed) =>
      _dataSource.setCompleted(dailyWorkoutId, completed);

  @override
  Future<bool> isCompleted(int dayId) => _dataSource.isCompleted(dayId);
}
