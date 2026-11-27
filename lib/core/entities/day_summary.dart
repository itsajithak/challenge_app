import 'package:equatable/equatable.dart';

import 'day.dart';

/// Everything shown on the Calendar's day-detail sheet / Daily Plan
/// header for a single day.
class DaySummary extends Equatable {
  const DaySummary({
    required this.day,
    required this.mealsCompleted,
    required this.mealsTotal,
    required this.workoutCompleted,
    required this.waterMl,
    required this.waterTargetMl,
    required this.caloriesConsumed,
    required this.calorieTarget,
    required this.overallPercentage,
    this.weight,
  });

  final Day day;
  final int mealsCompleted;
  final int mealsTotal;
  final bool workoutCompleted;
  final int waterMl;
  final int waterTargetMl;
  final int caloriesConsumed;
  final int calorieTarget;
  final double overallPercentage;
  final double? weight;

  @override
  List<Object?> get props => [
    day,
    mealsCompleted,
    mealsTotal,
    workoutCompleted,
    waterMl,
    waterTargetMl,
    caloriesConsumed,
    calorieTarget,
    overallPercentage,
    weight,
  ];
}
