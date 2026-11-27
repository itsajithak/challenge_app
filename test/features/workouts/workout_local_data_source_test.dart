import 'package:challenge_app/core/database/daos/day_dao.dart';
import 'package:challenge_app/core/database/tables/workouts_table.dart';
import 'package:challenge_app/core/entities/day.dart';
import 'package:challenge_app/core/entities/day_status.dart';
import 'package:challenge_app/features/workouts/data/datasources/workout_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/in_memory_app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('completing exercises and the workout persists correctly', () async {
    final db = createInMemoryAppDatabase();
    final dayDao = DayDao(db);
    final workouts = WorkoutLocalDataSource(db);

    await dayDao.insertAll([
      const Day(
        id: 0,
        dayNumber: 1,
        date: '2026-01-01',
        status: DayStatus.today,
        completionPercentage: 0,
      ),
    ]);
    final day = (await dayDao.getAll()).single;

    final workoutId = await workouts.insertWorkoutTemplate(
      name: 'Full Body Strength',
      durationMinutes: 30,
      caloriesEstimate: 200,
      intensity: IntensityLevel.beginner,
      workoutType: WorkoutTypeValue.fullBody,
    );
    await workouts.insertExercises(workoutId, const [
      NewExercise(name: 'Squats', sets: 3, reps: 12, orderIndex: 0),
      NewExercise(name: 'Push-ups', sets: 3, reps: 10, orderIndex: 1),
    ]);
    final dailyWorkoutId = await workouts.scheduleDailyWorkout(
      dayId: day.id,
      workoutId: workoutId,
    );

    var view = await workouts.getDailyWorkout(day.id);
    expect(view!.exercises.length, 2);
    expect(view.completed, isFalse);
    expect(view.completedExerciseIds, isEmpty);

    await workouts.toggleExercise(
      dailyWorkoutId: dailyWorkoutId,
      completedExerciseIds: {view.exercises.first.id},
    );
    view = await workouts.getDailyWorkout(day.id);
    expect(view!.completedExerciseCount, 1);
    expect(await workouts.isCompleted(day.id), isFalse);

    await workouts.setCompleted(dailyWorkoutId, true);
    expect(await workouts.isCompleted(day.id), isTrue);

    await db.close();
  });
}
