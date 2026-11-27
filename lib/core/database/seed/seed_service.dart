import '../../../features/meals/data/datasources/meal_local_data_source.dart';
import '../../../features/meals/domain/entities/meal_type.dart';
import '../../../features/reminders/data/datasources/reminder_local_data_source.dart';
import '../../../features/workouts/data/datasources/workout_local_data_source.dart';
import '../../constants/app_constants.dart';
import '../../entities/day_status.dart';
import '../../entities/user_profile.dart';
import '../../services/workout_intensity_resolver.dart';
import '../../utils/date_utils.dart';
import '../app_database.dart';
import '../tables/daily_meals_table.dart';
import '../tables/daily_tasks_table.dart';
import '../tables/daily_workouts_table.dart';
import '../tables/days_table.dart';
import '../tables/workouts_table.dart';
import 'meal_seed_data.dart';
import 'reminder_seed_data.dart';
import 'workout_seed_data.dart';

/// Generates the full offline 100-day plan on first launch: meal and
/// workout templates (seeded once, reused forever), 100 [DaysTable] rows,
/// their scheduled meals/workout/tasks, and the default reminders.
///
/// Safe to call more than once — templates and reminders are only
/// inserted if the corresponding table is empty; day generation is
/// gated by the caller checking [SettingsRepository.isOnboardingComplete]
/// first, and `days.date` is UNIQUE so accidental re-generation for the
/// same start date would fail loudly rather than silently duplicate.
class SeedService {
  SeedService({
    required AppDatabase appDatabase,
    required MealLocalDataSource mealDataSource,
    required WorkoutLocalDataSource workoutDataSource,
    required ReminderLocalDataSource reminderDataSource,
    WorkoutIntensityResolver intensityResolver = const WorkoutIntensityResolver(),
  }) : _appDatabase = appDatabase,
       _mealDataSource = mealDataSource,
       _workoutDataSource = workoutDataSource,
       _reminderDataSource = reminderDataSource,
       _intensityResolver = intensityResolver;

  final AppDatabase _appDatabase;
  final MealLocalDataSource _mealDataSource;
  final WorkoutLocalDataSource _workoutDataSource;
  final ReminderLocalDataSource _reminderDataSource;
  final WorkoutIntensityResolver _intensityResolver;

  Future<void> generateFullPlan(UserProfile user) async {
    await _ensureReminderDefaults();
    final mealIds = await _ensureMealTemplates();
    final workoutIds = await _ensureWorkoutTemplates();
    await _generateDays(user, mealIds, workoutIds);
  }

  Future<Map<MealType, List<int>>> _ensureMealTemplates() async {
    if (await _mealDataSource.mealCount() == 0) {
      for (final type in MealType.values) {
        for (final template in MealSeedData.forType(type)) {
          final id = await _mealDataSource.insertMealTemplate(
            name: template.name,
            mealType: type,
            description: template.description,
            calories: template.calories,
            protein: template.protein,
            carbs: template.carbs,
            fat: template.fat,
          );
          await _mealDataSource.insertIngredients(id, template.ingredients);
        }
      }
    }
    return {
      for (final type in MealType.values)
        type: await _mealDataSource.getMealIdsByType(type),
    };
  }

  Future<Map<String, List<int>>> _ensureWorkoutTemplates() async {
    if (await _workoutDataSource.workoutCount() == 0) {
      for (final intensity in IntensityLevel.all) {
        for (final template in WorkoutSeedData.weeklyPlan(intensity)) {
          final id = await _workoutDataSource.insertWorkoutTemplate(
            name: template.name,
            description: template.description,
            durationMinutes: template.durationMinutes,
            caloriesEstimate: template.caloriesEstimate,
            intensity: template.intensity,
            workoutType: template.workoutType,
          );
          await _workoutDataSource.insertExercises(id, template.exercises);
        }
      }
    }
    return {
      for (final intensity in IntensityLevel.all)
        intensity: await _workoutDataSource.getWorkoutIdsByIntensity(
          intensity,
        ),
    };
  }

  Future<void> _ensureReminderDefaults() async {
    if (await _reminderDataSource.count() == 0) {
      for (final reminder in ReminderSeedData.defaults) {
        await _reminderDataSource.insertDefault(
          type: reminder.type,
          title: reminder.title,
          body: reminder.body,
          hour: reminder.hour,
          minute: reminder.minute,
        );
      }
    }
  }

  Future<void> _generateDays(
    UserProfile user,
    Map<MealType, List<int>> mealIds,
    Map<String, List<int>> workoutIdsByIntensity,
  ) async {
    final db = await _appDatabase.database;
    final startDate = AppDateUtils.fromDateOnly(user.startDate);
    final today = AppDateUtils.dateOnlyNow();

    await db.transaction((txn) async {
      for (
        var dayNumber = 1;
        dayNumber <= AppConstants.planDurationDays;
        dayNumber++
      ) {
        final date = AppDateUtils.addDays(startDate, dayNumber - 1);
        // A backdated start date can put some days in the past the
        // instant they're generated — leave them as `today` (i.e. not
        // yet finalized) rather than guessing `missed`, so the very next
        // `PlanRepository.refreshAndEvaluate()` scores them for real
        // instead of a status no evaluation ever produced.
        final status = date.isAfter(today) ? DayStatus.future : DayStatus.today;

        final dayId = await txn.insert(DaysTable.tableName, {
          DaysTable.colDayNumber: dayNumber,
          DaysTable.colDate: AppDateUtils.toDateOnly(date),
          DaysTable.colStatus: status.value,
          DaysTable.colCompletionPercentage: 0,
          DaysTable.colCreatedAt: DateTime.now().toIso8601String(),
        });

        for (final mealType in MealType.values) {
          final ids = mealIds[mealType]!;
          final mealId = ids[(dayNumber - 1) % ids.length];
          await txn.insert(DailyMealsTable.tableName, {
            DailyMealsTable.colDayId: dayId,
            DailyMealsTable.colMealId: mealId,
            DailyMealsTable.colScheduledTime: _scheduledTimeFor(mealType),
            DailyMealsTable.colCompleted: 0,
            DailyMealsTable.colServingMultiplier: 1.0,
          });
        }

        final intensity = _intensityResolver.intensityForDay(
          dayNumber,
          user.workoutIntensity,
        );
        final workoutIds = workoutIdsByIntensity[intensity]!;
        final workoutId = workoutIds[(dayNumber - 1) % workoutIds.length];
        await txn.insert(DailyWorkoutsTable.tableName, {
          DailyWorkoutsTable.colDayId: dayId,
          DailyWorkoutsTable.colWorkoutId: workoutId,
          DailyWorkoutsTable.colCompleted: 0,
          DailyWorkoutsTable.colCompletedExerciseIds: '',
        });

        await txn.insert(DailyTasksTable.tableName, {
          DailyTasksTable.colDayId: dayId,
          DailyTasksTable.colTaskType: DailyTaskTypeValue.morningPrep,
          DailyTasksTable.colTitle: 'Morning water + breakfast preparation',
          DailyTasksTable.colDescription:
              'Drink a glass of water and prep breakfast.',
          DailyTasksTable.colScheduledTime: '05:30',
          DailyTasksTable.colCompleted: 0,
        });
        await txn.insert(DailyTasksTable.tableName, {
          DailyTasksTable.colDayId: dayId,
          DailyTasksTable.colTaskType: DailyTaskTypeValue.finalReview,
          DailyTasksTable.colTitle: 'Final water & daily review',
          DailyTasksTable.colDescription:
              "Top up water and review today's progress.",
          DailyTasksTable.colScheduledTime: '21:30',
          DailyTasksTable.colCompleted: 0,
        });
      }
    });
  }

  String _scheduledTimeFor(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return '07:30';
      case MealType.lunch:
        return '13:00';
      case MealType.snack:
        return '16:30';
      case MealType.dinner:
        return '20:00';
    }
  }
}
