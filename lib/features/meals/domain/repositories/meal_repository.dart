import '../entities/daily_meal_view.dart';
import '../entities/ingredient.dart';

abstract class MealRepository {
  Future<List<DailyMealView>> getDailyMeals(int dayId);

  Future<DailyMealView?> getDailyMealById(int dailyMealId);

  Future<List<Ingredient>> getIngredientsForMeal(int mealId);

  Future<void> setCompleted(int dailyMealId, bool completed);

  Future<void> updateServing(
    int dailyMealId, {
    double? servingMultiplier,
    int? customCalories,
    bool clearCustomCalories = false,
    String? notes,
  });

  Future<(int completed, int total)> completionCounts(int dayId);

  Future<int> consumedCalories(int dayId);

  Future<int> plannedCalories(int dayId);

  Future<List<AggregatedIngredient>> aggregatedIngredientsForDays(
    List<int> dayIds,
  );
}
