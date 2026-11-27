import 'package:equatable/equatable.dart';

import '../../domain/entities/daily_meal_view.dart';
import '../../domain/entities/ingredient.dart';

abstract class MealDetailState extends Equatable {
  const MealDetailState();

  @override
  List<Object?> get props => [];
}

class MealDetailLoading extends MealDetailState {
  const MealDetailLoading();
}

class MealDetailLoaded extends MealDetailState {
  const MealDetailLoaded({required this.meal, required this.ingredients});

  final DailyMealView meal;
  final List<Ingredient> ingredients;

  @override
  List<Object?> get props => [meal, ingredients];
}

class MealDetailError extends MealDetailState {
  const MealDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
