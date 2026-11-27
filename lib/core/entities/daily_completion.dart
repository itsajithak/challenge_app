import 'package:equatable/equatable.dart';

import '../database/tables/daily_completion_table.dart';

enum CompletionStatus { completed, veryGood, partial, missed }

extension CompletionStatusX on CompletionStatus {
  String get value {
    switch (this) {
      case CompletionStatus.completed:
        return CompletionStatusValue.completed;
      case CompletionStatus.veryGood:
        return CompletionStatusValue.veryGood;
      case CompletionStatus.partial:
        return CompletionStatusValue.partial;
      case CompletionStatus.missed:
        return CompletionStatusValue.missed;
    }
  }

  String get label {
    switch (this) {
      case CompletionStatus.completed:
        return 'COMPLETED';
      case CompletionStatus.veryGood:
        return 'VERY GOOD';
      case CompletionStatus.partial:
        return 'PARTIAL';
      case CompletionStatus.missed:
        return 'MISSED';
    }
  }

  static CompletionStatus fromValue(String value) {
    switch (value) {
      case CompletionStatusValue.completed:
        return CompletionStatus.completed;
      case CompletionStatusValue.veryGood:
        return CompletionStatus.veryGood;
      case CompletionStatusValue.partial:
        return CompletionStatus.partial;
      default:
        return CompletionStatus.missed;
    }
  }
}

/// The end-of-day evaluation result for a single day.
class DailyCompletion extends Equatable {
  const DailyCompletion({
    required this.id,
    required this.dayId,
    required this.mealPercentage,
    required this.workoutPercentage,
    required this.waterPercentage,
    required this.caloriePercentage,
    required this.overallPercentage,
    required this.status,
    this.completedAt,
  });

  final int id;
  final int dayId;
  final double mealPercentage;
  final double workoutPercentage;
  final double waterPercentage;
  final double caloriePercentage;
  final double overallPercentage;
  final CompletionStatus status;
  final String? completedAt;

  @override
  List<Object?> get props => [
    id,
    dayId,
    mealPercentage,
    workoutPercentage,
    waterPercentage,
    caloriePercentage,
    overallPercentage,
    status,
    completedAt,
  ];
}
