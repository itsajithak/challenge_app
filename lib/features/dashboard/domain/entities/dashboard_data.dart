import 'package:equatable/equatable.dart';

import '../../../../core/entities/day.dart';
import '../../../../core/services/streak_calculator.dart';
import '../../../meals/domain/entities/daily_meal_view.dart';
import '../../../reminders/domain/entities/reminder.dart';
import '../../../workouts/domain/entities/daily_workout_view.dart';

class DashboardData extends Equatable {
  const DashboardData({
    required this.userName,
    required this.day,
    required this.streak,
    required this.startingWeight,
    this.currentWeight,
    required this.calorieTarget,
    required this.caloriesConsumed,
    required this.waterTargetMl,
    required this.waterConsumedMl,
    required this.meals,
    this.workout,
    required this.overallPercentage,
    required this.isDayDone,
    this.nextReminder,
  });

  final String userName;
  final Day day;
  final StreakStats streak;
  final double startingWeight;
  final double? currentWeight;
  final int calorieTarget;
  final int caloriesConsumed;
  final int waterTargetMl;
  final int waterConsumedMl;
  final List<DailyMealView> meals;
  final DailyWorkoutView? workout;
  final double overallPercentage;
  final bool isDayDone;
  final Reminder? nextReminder;

  double get weightChange => (currentWeight ?? startingWeight) - startingWeight;

  int get mealsCompleted => meals.where((m) => m.completed).length;

  @override
  List<Object?> get props => [
    userName,
    day,
    streak,
    startingWeight,
    currentWeight,
    calorieTarget,
    caloriesConsumed,
    waterTargetMl,
    waterConsumedMl,
    meals,
    workout,
    overallPercentage,
    isDayDone,
    nextReminder,
  ];
}
