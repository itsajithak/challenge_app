import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/daily_workouts_table.dart';
import '../../../../core/database/tables/workout_exercises_table.dart';
import '../../../../core/database/tables/workouts_table.dart';
import '../../domain/entities/daily_workout_view.dart';
import '../../domain/entities/workout_exercise.dart';
import '../../domain/entities/workout_template.dart';

class NewExercise {
  const NewExercise({
    required this.name,
    this.sets,
    this.reps,
    this.durationSeconds,
    this.restSeconds,
    required this.orderIndex,
  });

  final String name;
  final int? sets;
  final int? reps;
  final int? durationSeconds;
  final int? restSeconds;
  final int orderIndex;
}

/// Local SQLite access for `workouts`, `workout_exercises` and
/// `daily_workouts`.
class WorkoutLocalDataSource {
  WorkoutLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<int> workoutCount() async {
    final db = await _appDatabase.database;
    final rows = await db.query(WorkoutsTable.tableName);
    return rows.length;
  }

  /// Ids of the 7 weekly-rotation templates for [intensity], in insertion
  /// order (Day1..Day7) — matches [WorkoutSeedData.weeklyPlan].
  Future<List<int>> getWorkoutIdsByIntensity(String intensity) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      WorkoutsTable.tableName,
      columns: [WorkoutsTable.colId],
      where: '${WorkoutsTable.colIntensity} = ?',
      whereArgs: [intensity],
      orderBy: '${WorkoutsTable.colId} ASC',
    );
    return rows.map((row) => row[WorkoutsTable.colId] as int).toList();
  }

  Future<int> insertWorkoutTemplate({
    required String name,
    String? description,
    required int durationMinutes,
    required int caloriesEstimate,
    required String intensity,
    required String workoutType,
  }) async {
    final db = await _appDatabase.database;
    return db.insert(WorkoutsTable.tableName, {
      WorkoutsTable.colName: name,
      WorkoutsTable.colDescription: description,
      WorkoutsTable.colDurationMinutes: durationMinutes,
      WorkoutsTable.colCaloriesEstimate: caloriesEstimate,
      WorkoutsTable.colIntensity: intensity,
      WorkoutsTable.colWorkoutType: workoutType,
    });
  }

  Future<void> insertExercises(
    int workoutId,
    List<NewExercise> exercises,
  ) async {
    final db = await _appDatabase.database;
    final batch = db.batch();
    for (final exercise in exercises) {
      batch.insert(WorkoutExercisesTable.tableName, {
        WorkoutExercisesTable.colWorkoutId: workoutId,
        WorkoutExercisesTable.colName: exercise.name,
        WorkoutExercisesTable.colSets: exercise.sets,
        WorkoutExercisesTable.colReps: exercise.reps,
        WorkoutExercisesTable.colDurationSeconds: exercise.durationSeconds,
        WorkoutExercisesTable.colRestSeconds: exercise.restSeconds,
        WorkoutExercisesTable.colOrderIndex: exercise.orderIndex,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<int> scheduleDailyWorkout({
    required int dayId,
    required int workoutId,
  }) async {
    final db = await _appDatabase.database;
    return db.insert(DailyWorkoutsTable.tableName, {
      DailyWorkoutsTable.colDayId: dayId,
      DailyWorkoutsTable.colWorkoutId: workoutId,
      DailyWorkoutsTable.colCompleted: 0,
      DailyWorkoutsTable.colCompletedExerciseIds: '',
    });
  }

  Future<DailyWorkoutView?> getDailyWorkout(int dayId) async {
    final db = await _appDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT dw.${DailyWorkoutsTable.colId} AS daily_workout_id,
             dw.${DailyWorkoutsTable.colDayId} AS day_id,
             dw.${DailyWorkoutsTable.colWorkoutId} AS workout_id,
             dw.${DailyWorkoutsTable.colCompleted} AS completed,
             dw.${DailyWorkoutsTable.colCompletedAt} AS completed_at,
             dw.${DailyWorkoutsTable.colCompletedExerciseIds} AS completed_exercise_ids,
             w.${WorkoutsTable.colName} AS workout_name,
             w.${WorkoutsTable.colDescription} AS description,
             w.${WorkoutsTable.colDurationMinutes} AS duration_minutes,
             w.${WorkoutsTable.colCaloriesEstimate} AS calories_estimate,
             w.${WorkoutsTable.colIntensity} AS intensity,
             w.${WorkoutsTable.colWorkoutType} AS workout_type
      FROM ${DailyWorkoutsTable.tableName} dw
      JOIN ${WorkoutsTable.tableName} w ON w.${WorkoutsTable.colId} = dw.${DailyWorkoutsTable.colWorkoutId}
      WHERE dw.${DailyWorkoutsTable.colDayId} = ?
      LIMIT 1
      ''',
      [dayId],
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    final exercises = await getExercises(row['workout_id'] as int);
    return _fromMap(row, exercises);
  }

  Future<List<WorkoutExercise>> getExercises(int workoutId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      WorkoutExercisesTable.tableName,
      where: '${WorkoutExercisesTable.colWorkoutId} = ?',
      whereArgs: [workoutId],
      orderBy: '${WorkoutExercisesTable.colOrderIndex} ASC',
    );
    return rows.map(_exerciseFromMap).toList();
  }

  Future<void> toggleExercise({
    required int dailyWorkoutId,
    required Set<int> completedExerciseIds,
  }) async {
    final db = await _appDatabase.database;
    await db.update(
      DailyWorkoutsTable.tableName,
      {
        DailyWorkoutsTable.colCompletedExerciseIds: completedExerciseIds.join(
          ',',
        ),
      },
      where: '${DailyWorkoutsTable.colId} = ?',
      whereArgs: [dailyWorkoutId],
    );
  }

  Future<void> setCompleted(int dailyWorkoutId, bool completed) async {
    final db = await _appDatabase.database;
    await db.update(
      DailyWorkoutsTable.tableName,
      {
        DailyWorkoutsTable.colCompleted: completed ? 1 : 0,
        DailyWorkoutsTable.colCompletedAt: completed
            ? DateTime.now().toIso8601String()
            : null,
      },
      where: '${DailyWorkoutsTable.colId} = ?',
      whereArgs: [dailyWorkoutId],
    );
  }

  Future<bool> isCompleted(int dayId) async {
    final db = await _appDatabase.database;
    final rows = await db.rawQuery(
      '''
      SELECT ${DailyWorkoutsTable.colCompleted} AS completed
      FROM ${DailyWorkoutsTable.tableName}
      WHERE ${DailyWorkoutsTable.colDayId} = ?
      LIMIT 1
      ''',
      [dayId],
    );
    if (rows.isEmpty) return false;
    return (rows.first['completed'] as int) == 1;
  }

  WorkoutTemplate templateFromView(DailyWorkoutView view) => WorkoutTemplate(
    id: view.workoutId,
    name: view.workoutName,
    description: view.description,
    durationMinutes: view.durationMinutes,
    caloriesEstimate: view.caloriesEstimate,
    intensity: view.intensity,
    workoutType: view.workoutType,
  );

  DailyWorkoutView _fromMap(
    Map<String, Object?> map,
    List<WorkoutExercise> exercises,
  ) {
    final rawIds = map['completed_exercise_ids'] as String? ?? '';
    final completedIds = rawIds.isEmpty
        ? <int>{}
        : rawIds.split(',').map(int.parse).toSet();
    return DailyWorkoutView(
      dailyWorkoutId: map['daily_workout_id'] as int,
      dayId: map['day_id'] as int,
      workoutId: map['workout_id'] as int,
      workoutName: map['workout_name'] as String,
      description: map['description'] as String?,
      durationMinutes: map['duration_minutes'] as int,
      caloriesEstimate: map['calories_estimate'] as int,
      intensity: map['intensity'] as String,
      workoutType: map['workout_type'] as String,
      completed: (map['completed'] as int) == 1,
      completedAt: map['completed_at'] as String?,
      completedExerciseIds: completedIds,
      exercises: exercises,
    );
  }

  WorkoutExercise _exerciseFromMap(Map<String, Object?> map) =>
      WorkoutExercise(
        id: map[WorkoutExercisesTable.colId] as int,
        workoutId: map[WorkoutExercisesTable.colWorkoutId] as int,
        name: map[WorkoutExercisesTable.colName] as String,
        sets: map[WorkoutExercisesTable.colSets] as int?,
        reps: map[WorkoutExercisesTable.colReps] as int?,
        durationSeconds: map[WorkoutExercisesTable.colDurationSeconds] as int?,
        restSeconds: map[WorkoutExercisesTable.colRestSeconds] as int?,
        orderIndex: map[WorkoutExercisesTable.colOrderIndex] as int,
      );
}
