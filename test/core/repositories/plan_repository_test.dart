import 'package:challenge_app/core/database/daos/completion_dao.dart';
import 'package:challenge_app/core/database/daos/day_dao.dart';
import 'package:challenge_app/core/database/daos/settings_dao.dart';
import 'package:challenge_app/core/database/daos/user_dao.dart';
import 'package:challenge_app/core/database/seed/meal_seed_data.dart';
import 'package:challenge_app/core/database/seed/seed_service.dart';
import 'package:challenge_app/core/database/tables/workouts_table.dart';
import 'package:challenge_app/core/entities/day_status.dart';
import 'package:challenge_app/core/repositories/plan_repository.dart';
import 'package:challenge_app/core/repositories/settings_repository.dart';
import 'package:challenge_app/core/repositories/user_repository.dart';
import 'package:challenge_app/core/utils/date_utils.dart';
import 'package:challenge_app/features/meals/data/datasources/meal_local_data_source.dart';
import 'package:challenge_app/features/meals/data/repositories/meal_repository_impl.dart';
import 'package:challenge_app/features/reminders/data/datasources/reminder_local_data_source.dart';
import 'package:challenge_app/features/water/data/datasources/water_local_data_source.dart';
import 'package:challenge_app/features/water/data/repositories/water_repository_impl.dart';
import 'package:challenge_app/features/weight/data/datasources/weight_local_data_source.dart';
import 'package:challenge_app/features/weight/data/repositories/weight_repository_impl.dart';
import 'package:challenge_app/features/workouts/data/datasources/workout_local_data_source.dart';
import 'package:challenge_app/features/workouts/data/repositories/workout_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/in_memory_app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'end-of-day evaluation scores a fully-logged day as COMPLETED and an '
    'untouched past day as MISSED, then updates the calendar status',
    () async {
      final db = createInMemoryAppDatabase();

      final dayDao = DayDao(db);
      final completionDao = CompletionDao(db);
      final userRepository = UserRepository(UserDao(db));
      final settingsRepository = SettingsRepository(SettingsDao(db));

      final mealDataSource = MealLocalDataSource(db);
      final mealRepository = MealRepositoryImpl(mealDataSource);
      final workoutDataSource = WorkoutLocalDataSource(db);
      final workoutRepository = WorkoutRepositoryImpl(workoutDataSource);
      final waterDataSource = WaterLocalDataSource(db);
      final waterRepository = WaterRepositoryImpl(waterDataSource);
      final weightRepository = WeightRepositoryImpl(WeightLocalDataSource(db));

      final seedService = SeedService(
        appDatabase: db,
        mealDataSource: mealDataSource,
        workoutDataSource: workoutDataSource,
        reminderDataSource: ReminderLocalDataSource(db),
      );

      final planRepository = PlanRepository(
        dayDao: dayDao,
        completionDao: completionDao,
        userRepository: userRepository,
        settingsRepository: settingsRepository,
        mealRepository: mealRepository,
        workoutRepository: workoutRepository,
        waterRepository: waterRepository,
        weightRepository: weightRepository,
      );

      // Day 1's calorie target matches exactly what day 1's rotation
      // schedules, so a fully-completed day 1 scores a clean 100%.
      final day1ExpectedCalories = MealSeedData.breakfasts[0].calories +
          MealSeedData.lunches[0].calories +
          MealSeedData.snacks[0].calories +
          MealSeedData.dinners[0].calories;

      final startDate = AppDateUtils.addDays(
        AppDateUtils.dateOnlyNow(),
        -2,
      );
      final user = await userRepository.createUser(
        name: 'Test User',
        startingWeight: 100,
        dailyCalorieTarget: day1ExpectedCalories,
        waterTargetMl: 3000,
        workoutIntensity: IntensityLevel.beginner,
        skippingIntensity: SkippingIntensityValue.normal,
        startDate: AppDateUtils.toDateOnly(startDate),
      );

      await seedService.generateFullPlan(user);

      final day1 = (await planRepository.getDayByNumber(1))!;
      final day2 = (await planRepository.getDayByNumber(2))!;

      // Fully complete day 1.
      final day1Meals = await mealRepository.getDailyMeals(day1.id);
      for (final meal in day1Meals) {
        await mealRepository.setCompleted(meal.dailyMealId, true);
      }
      final day1Workout = await workoutRepository.getDailyWorkout(day1.id);
      await workoutRepository.setCompleted(day1Workout!.dailyWorkoutId, true);
      await waterRepository.addEntry(dayId: day1.id, amountMl: 3000);

      // Day 2 is left completely untouched.

      await planRepository.refreshAndEvaluate();

      final evaluatedDay1 = (await planRepository.getDayByNumber(1))!;
      final evaluatedDay2 = (await planRepository.getDayByNumber(2))!;

      expect(evaluatedDay1.status, DayStatus.completed);
      expect(evaluatedDay2.status, DayStatus.missed);

      final completion1 = await planRepository.getCompletionForDay(day1.id);
      expect(completion1!.overallPercentage, closeTo(100, 0.01));

      final completion2 = await planRepository.getCompletionForDay(day2.id);
      expect(completion2!.overallPercentage, 0);

      // Today's row (day 3) should have been promoted from `future` to
      // `today`, and never auto-finalized just because midnight passed.
      final day3 = (await planRepository.getDayByNumber(3))!;
      expect(day3.status, DayStatus.today);

      await db.close();
    },
  );
}
