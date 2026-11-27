import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repositories/plan_repository.dart';
import '../../domain/repositories/meal_repository.dart';
import 'meal_state.dart';

class MealCubit extends Cubit<MealState> {
  MealCubit({required MealRepository mealRepository, required PlanRepository planRepository})
    : _mealRepository = mealRepository,
      _planRepository = planRepository,
      super(const MealLoading());

  final MealRepository _mealRepository;
  final PlanRepository _planRepository;

  int? _dayId;
  int? _dayNumber;

  Future<void> loadToday() async {
    emit(const MealLoading());
    try {
      final day = await _planRepository.getToday();
      if (day == null) {
        emit(const MealError('Your plan hasn\'t started yet.'));
        return;
      }
      _dayId = day.id;
      _dayNumber = day.dayNumber;
      await _refresh();
    } catch (e) {
      emit(MealError(e.toString()));
    }
  }

  Future<void> toggleCompleted(int dailyMealId, bool completed) async {
    await _mealRepository.setCompleted(dailyMealId, completed);
    await _refresh();
  }

  Future<void> updateServing(
    int dailyMealId, {
    double? servingMultiplier,
    int? customCalories,
    bool clearCustomCalories = false,
  }) async {
    await _mealRepository.updateServing(
      dailyMealId,
      servingMultiplier: servingMultiplier,
      customCalories: customCalories,
      clearCustomCalories: clearCustomCalories,
    );
    await _refresh();
  }

  Future<void> _refresh() async {
    final dayId = _dayId;
    if (dayId == null) return;
    try {
      final meals = await _mealRepository.getDailyMeals(dayId);
      emit(MealLoaded(dayId: dayId, dayNumber: _dayNumber ?? 0, meals: meals));
    } catch (e) {
      emit(MealError(e.toString()));
    }
  }
}
