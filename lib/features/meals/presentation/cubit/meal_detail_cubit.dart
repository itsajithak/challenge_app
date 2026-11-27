import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/meal_repository.dart';
import 'meal_detail_state.dart';

class MealDetailCubit extends Cubit<MealDetailState> {
  MealDetailCubit({required MealRepository mealRepository})
    : _mealRepository = mealRepository,
      super(const MealDetailLoading());

  final MealRepository _mealRepository;
  int? _dailyMealId;

  Future<void> load(int dailyMealId) async {
    _dailyMealId = dailyMealId;
    emit(const MealDetailLoading());
    await _refresh();
  }

  Future<void> toggleCompleted() async {
    final state = this.state;
    if (state is! MealDetailLoaded) return;
    await _mealRepository.setCompleted(state.meal.dailyMealId, !state.meal.completed);
    await _refresh();
  }

  Future<void> updateServing({
    double? servingMultiplier,
    int? customCalories,
    bool clearCustomCalories = false,
  }) async {
    final id = _dailyMealId;
    if (id == null) return;
    await _mealRepository.updateServing(
      id,
      servingMultiplier: servingMultiplier,
      customCalories: customCalories,
      clearCustomCalories: clearCustomCalories,
    );
    await _refresh();
  }

  Future<void> _refresh() async {
    final id = _dailyMealId;
    if (id == null) return;
    try {
      final meal = await _mealRepository.getDailyMealById(id);
      if (meal == null) {
        emit(const MealDetailError('Meal not found.'));
        return;
      }
      final ingredients = await _mealRepository.getIngredientsForMeal(meal.mealId);
      final scaled = ingredients.map((i) => i.scaledBy(meal.servingMultiplier)).toList();
      emit(MealDetailLoaded(meal: meal, ingredients: scaled));
    } catch (e) {
      emit(MealDetailError(e.toString()));
    }
  }
}
