import 'package:equatable/equatable.dart';

import '../../domain/entities/ingredient.dart';

abstract class WeeklyIngredientsState extends Equatable {
  const WeeklyIngredientsState();

  @override
  List<Object?> get props => [];
}

class WeeklyIngredientsLoading extends WeeklyIngredientsState {
  const WeeklyIngredientsLoading();
}

class WeeklyIngredientsLoaded extends WeeklyIngredientsState {
  const WeeklyIngredientsLoaded({
    required this.weekStartDay,
    required this.weekEndDay,
    required this.ingredients,
  });

  final int weekStartDay;
  final int weekEndDay;
  final List<AggregatedIngredient> ingredients;

  @override
  List<Object?> get props => [weekStartDay, weekEndDay, ingredients];
}

class WeeklyIngredientsError extends WeeklyIngredientsState {
  const WeeklyIngredientsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
