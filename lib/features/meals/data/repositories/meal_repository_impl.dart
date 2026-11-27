import '../../domain/entities/daily_meal_view.dart';
import '../../domain/entities/ingredient.dart';
import '../../domain/repositories/meal_repository.dart';
import '../datasources/meal_local_data_source.dart';

class MealRepositoryImpl implements MealRepository {
  MealRepositoryImpl(this._dataSource);

  final MealLocalDataSource _dataSource;

  @override
  Future<List<DailyMealView>> getDailyMeals(int dayId) =>
      _dataSource.getDailyMeals(dayId);

  @override
  Future<DailyMealView?> getDailyMealById(int dailyMealId) =>
      _dataSource.getDailyMealById(dailyMealId);

  @override
  Future<List<Ingredient>> getIngredientsForMeal(int mealId) =>
      _dataSource.getIngredientsForMeal(mealId);

  @override
  Future<void> setCompleted(int dailyMealId, bool completed) =>
      _dataSource.setCompleted(dailyMealId, completed);

  @override
  Future<void> updateServing(
    int dailyMealId, {
    double? servingMultiplier,
    int? customCalories,
    bool clearCustomCalories = false,
    String? notes,
  }) => _dataSource.updateServing(
    dailyMealId,
    servingMultiplier: servingMultiplier,
    customCalories: customCalories,
    clearCustomCalories: clearCustomCalories,
    notes: notes,
  );

  @override
  Future<(int completed, int total)> completionCounts(int dayId) =>
      _dataSource.completionCounts(dayId);

  @override
  Future<int> consumedCalories(int dayId) => _dataSource.consumedCalories(dayId);

  @override
  Future<int> plannedCalories(int dayId) => _dataSource.plannedCalories(dayId);

  @override
  Future<List<AggregatedIngredient>> aggregatedIngredientsForDays(
    List<int> dayIds,
  ) => _dataSource.aggregatedIngredientsForDays(dayIds);
}
