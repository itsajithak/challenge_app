import 'package:challenge_app/core/database/app_database.dart';
import 'package:challenge_app/core/database/daos/day_dao.dart';
import 'package:challenge_app/core/entities/day.dart';
import 'package:challenge_app/core/entities/day_status.dart';
import 'package:challenge_app/features/meals/data/datasources/meal_local_data_source.dart';
import 'package:challenge_app/features/meals/domain/entities/meal_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/in_memory_app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<({DayDao dayDao, MealLocalDataSource meals, int dayId})> setUp(
    AppDatabase db,
  ) async {
    final dayDao = DayDao(db);
    final meals = MealLocalDataSource(db);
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
    return (dayDao: dayDao, meals: meals, dayId: day.id);
  }

  test('marking meals completed updates completion counts and consumed calories', () async {
    final db = createInMemoryAppDatabase();
    final ctx = await setUp(db);
    final meals = ctx.meals;

    final mealId = await meals.insertMealTemplate(
      name: 'Idli + Sambar',
      mealType: MealType.breakfast,
      calories: 400,
    );
    final dailyMealId = await meals.scheduleDailyMeal(
      dayId: ctx.dayId,
      mealId: mealId,
      scheduledTime: '07:30',
    );

    var (completed, total) = await meals.completionCounts(ctx.dayId);
    expect(completed, 0);
    expect(total, 1);
    expect(await meals.consumedCalories(ctx.dayId), 0);

    await meals.setCompleted(dailyMealId, true);

    (completed, total) = await meals.completionCounts(ctx.dayId);
    expect(completed, 1);
    expect(total, 1);
    expect(await meals.consumedCalories(ctx.dayId), 400);

    await db.close();
  });

  test('adjusting serving size scales the effective calories', () async {
    final db = createInMemoryAppDatabase();
    final ctx = await setUp(db);
    final meals = ctx.meals;

    final mealId = await meals.insertMealTemplate(
      name: 'Rice + Sambar',
      mealType: MealType.lunch,
      calories: 600,
    );
    final dailyMealId = await meals.scheduleDailyMeal(
      dayId: ctx.dayId,
      mealId: mealId,
      scheduledTime: '13:00',
    );

    await meals.updateServing(dailyMealId, servingMultiplier: 1.5);
    await meals.setCompleted(dailyMealId, true);

    expect(await meals.consumedCalories(ctx.dayId), 900);

    await db.close();
  });

  test('a custom calorie override wins over the scaled template value', () async {
    final db = createInMemoryAppDatabase();
    final ctx = await setUp(db);
    final meals = ctx.meals;

    final mealId = await meals.insertMealTemplate(
      name: 'Chicken Curry',
      mealType: MealType.dinner,
      calories: 500,
    );
    final dailyMealId = await meals.scheduleDailyMeal(
      dayId: ctx.dayId,
      mealId: mealId,
      scheduledTime: '20:00',
    );

    await meals.updateServing(dailyMealId, customCalories: 350);
    await meals.setCompleted(dailyMealId, true);

    expect(await meals.consumedCalories(ctx.dayId), 350);

    await db.close();
  });
}
