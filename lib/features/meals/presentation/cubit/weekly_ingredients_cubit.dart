import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repositories/plan_repository.dart';
import '../../domain/repositories/meal_repository.dart';
import 'weekly_ingredients_state.dart';

class WeeklyIngredientsCubit extends Cubit<WeeklyIngredientsState> {
  WeeklyIngredientsCubit({
    required MealRepository mealRepository,
    required PlanRepository planRepository,
  }) : _mealRepository = mealRepository,
       _planRepository = planRepository,
       super(const WeeklyIngredientsLoading());

  final MealRepository _mealRepository;
  final PlanRepository _planRepository;

  Future<void> load() async {
    emit(const WeeklyIngredientsLoading());
    try {
      final today = await _planRepository.getToday();
      final anchorDayNumber = today?.dayNumber ?? 1;
      final weekStart = ((anchorDayNumber - 1) ~/ 7) * 7 + 1;
      final weekEnd = weekStart + 6;

      final allDays = await _planRepository.getAllDays();
      final weekDays = allDays.where(
        (d) => d.dayNumber >= weekStart && d.dayNumber <= weekEnd,
      );
      final dayIds = weekDays.map((d) => d.id).toList();

      final ingredients = await _mealRepository.aggregatedIngredientsForDays(
        dayIds,
      );

      emit(
        WeeklyIngredientsLoaded(
          weekStartDay: weekStart,
          weekEndDay: weekEnd,
          ingredients: ingredients,
        ),
      );
    } catch (e) {
      emit(WeeklyIngredientsError(e.toString()));
    }
  }
}
