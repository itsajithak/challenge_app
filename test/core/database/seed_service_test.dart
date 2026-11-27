import 'package:challenge_app/core/constants/app_constants.dart';
import 'package:challenge_app/core/database/daos/day_dao.dart';
import 'package:challenge_app/core/database/seed/seed_service.dart';
import 'package:challenge_app/core/database/tables/workouts_table.dart';
import 'package:challenge_app/core/entities/day_status.dart';
import 'package:challenge_app/core/entities/user_profile.dart';
import 'package:challenge_app/core/utils/date_utils.dart';
import 'package:challenge_app/features/meals/data/datasources/meal_local_data_source.dart';
import 'package:challenge_app/features/reminders/data/datasources/reminder_local_data_source.dart';
import 'package:challenge_app/features/workouts/data/datasources/workout_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/in_memory_app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SeedService.generateFullPlan', () {
    test('generates exactly 100 days with the right dates and schedule', () async {
      final db = createInMemoryAppDatabase();
      final dayDao = DayDao(db);
      final mealDataSource = MealLocalDataSource(db);
      final workoutDataSource = WorkoutLocalDataSource(db);
      final reminderDataSource = ReminderLocalDataSource(db);

      final seedService = SeedService(
        appDatabase: db,
        mealDataSource: mealDataSource,
        workoutDataSource: workoutDataSource,
        reminderDataSource: reminderDataSource,
      );

      final startDate = AppDateUtils.dateOnlyNow();
      final user = UserProfile(
        id: 1,
        name: 'Test User',
        startingWeight: 100,
        dailyCalorieTarget: 2500,
        waterTargetMl: 3000,
        workoutIntensity: IntensityLevel.progressive,
        skippingIntensity: SkippingIntensityValue.normal,
        startDate: AppDateUtils.toDateOnly(startDate),
        createdAt: DateTime.now().toIso8601String(),
      );

      await seedService.generateFullPlan(user);

      final days = await dayDao.getAll();
      expect(days.length, AppConstants.planDurationDays);

      final day1 = days.firstWhere((d) => d.dayNumber == 1);
      expect(day1.date, AppDateUtils.toDateOnly(startDate));
      expect(day1.status, DayStatus.today);

      final day100 = days.firstWhere((d) => d.dayNumber == 100);
      expect(
        day100.date,
        AppDateUtils.toDateOnly(AppDateUtils.addDays(startDate, 99)),
      );
      expect(day100.status, DayStatus.future);

      for (final day in days) {
        final meals = await mealDataSource.getDailyMeals(day.id);
        expect(meals.length, 4, reason: 'Day ${day.dayNumber} should have 4 meals');

        final workout = await workoutDataSource.getDailyWorkout(day.id);
        expect(workout, isNotNull, reason: 'Day ${day.dayNumber} should have a workout');
      }

      // Progressive intensity: early days are beginner, late days advanced.
      final earlyWorkout = await workoutDataSource.getDailyWorkout(
        days.firstWhere((d) => d.dayNumber == 1).id,
      );
      final lateWorkout = await workoutDataSource.getDailyWorkout(
        days.firstWhere((d) => d.dayNumber == 95).id,
      );
      expect(earlyWorkout!.intensity, IntensityLevel.beginner);
      expect(lateWorkout!.intensity, IntensityLevel.advanced);

      final reminders = await reminderDataSource.getAll();
      expect(reminders.length, 8);

      await db.close();
    });

    test('the UNIQUE date constraint prevents accidental double generation', () async {
      final db = createInMemoryAppDatabase();
      final mealDataSource = MealLocalDataSource(db);
      final workoutDataSource = WorkoutLocalDataSource(db);
      final reminderDataSource = ReminderLocalDataSource(db);

      final seedService = SeedService(
        appDatabase: db,
        mealDataSource: mealDataSource,
        workoutDataSource: workoutDataSource,
        reminderDataSource: reminderDataSource,
      );

      final user = UserProfile(
        id: 1,
        name: 'Test User',
        startingWeight: 100,
        dailyCalorieTarget: 2500,
        waterTargetMl: 3000,
        workoutIntensity: IntensityLevel.beginner,
        skippingIntensity: SkippingIntensityValue.normal,
        startDate: AppDateUtils.todayDateOnly(),
        createdAt: DateTime.now().toIso8601String(),
      );

      await seedService.generateFullPlan(user);
      final mealCountAfterFirstRun = await mealDataSource.mealCount();
      final workoutCountAfterFirstRun = await workoutDataSource.workoutCount();
      expect(mealCountAfterFirstRun, greaterThan(0));
      expect(workoutCountAfterFirstRun, greaterThan(0));

      // Calling it again for the same dates must fail loudly (unique
      // constraint on days.date) instead of silently duplicating the plan.
      await expectLater(
        () => seedService.generateFullPlan(user),
        throwsA(anything),
      );

      // Templates are seed-once and were not touched by the failed retry.
      expect(await mealDataSource.mealCount(), mealCountAfterFirstRun);
      expect(await workoutDataSource.workoutCount(), workoutCountAfterFirstRun);

      await db.close();
    });
  });
}
