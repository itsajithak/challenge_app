import 'package:equatable/equatable.dart';

import '../../domain/entities/daily_meal_view.dart';

abstract class MealState extends Equatable {
  const MealState();

  @override
  List<Object?> get props => [];
}

class MealLoading extends MealState {
  const MealLoading();
}

class MealLoaded extends MealState {
  const MealLoaded({required this.dayId, required this.dayNumber, required this.meals});

  final int dayId;
  final int dayNumber;
  final List<DailyMealView> meals;

  @override
  List<Object?> get props => [dayId, dayNumber, meals];
}

class MealError extends MealState {
  const MealError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
