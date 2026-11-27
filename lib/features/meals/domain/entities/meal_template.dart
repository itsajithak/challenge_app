import 'package:equatable/equatable.dart';

import 'meal_type.dart';

/// A reusable meal template (e.g. "Idli + Sambar + Egg"). Editing a
/// scheduled day never mutates this template — see [DailyMealView].
class MealTemplate extends Equatable {
  const MealTemplate({
    required this.id,
    required this.name,
    required this.mealType,
    this.description,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  final int id;
  final String name;
  final MealType mealType;
  final String? description;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;

  @override
  List<Object?> get props => [
    id,
    name,
    mealType,
    description,
    calories,
    protein,
    carbs,
    fat,
  ];
}
