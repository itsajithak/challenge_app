import 'package:equatable/equatable.dart';

import 'meal_type.dart';

/// A meal scheduled for a specific day, flattened with its template's
/// display info. Servings can be adjusted per day without touching the
/// underlying [MealTemplate].
class DailyMealView extends Equatable {
  const DailyMealView({
    required this.dailyMealId,
    required this.dayId,
    required this.mealId,
    required this.mealName,
    required this.mealType,
    this.description,
    required this.scheduledTime,
    required this.completed,
    this.completedAt,
    required this.servingMultiplier,
    required this.baseCalories,
    this.customCalories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.notes,
  });

  final int dailyMealId;
  final int dayId;
  final int mealId;
  final String mealName;
  final MealType mealType;
  final String? description;
  final String scheduledTime;
  final bool completed;
  final String? completedAt;
  final double servingMultiplier;
  final int baseCalories;
  final int? customCalories;
  final double protein;
  final double carbs;
  final double fat;
  final String? notes;

  int get effectiveCalories =>
      customCalories ?? (baseCalories * servingMultiplier).round();

  @override
  List<Object?> get props => [
    dailyMealId,
    dayId,
    mealId,
    mealName,
    mealType,
    description,
    scheduledTime,
    completed,
    completedAt,
    servingMultiplier,
    baseCalories,
    customCalories,
    protein,
    carbs,
    fat,
    notes,
  ];
}
