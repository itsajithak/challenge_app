import 'package:equatable/equatable.dart';

import '../../../weight/domain/entities/weight_entry.dart';

class DayMetricPoint extends Equatable {
  const DayMetricPoint({required this.dayNumber, required this.value});

  final int dayNumber;
  final double value;

  @override
  List<Object?> get props => [dayNumber, value];
}

class ProgressData extends Equatable {
  const ProgressData({
    required this.currentDayNumber,
    required this.totalDays,
    required this.startingWeight,
    required this.currentWeight,
    required this.completedDays,
    required this.partialDays,
    required this.missedDays,
    required this.currentStreak,
    required this.longestStreak,
    required this.mealAdherencePct,
    required this.workoutAdherencePct,
    required this.waterAdherencePct,
    required this.weightEntries,
    required this.completionSeries,
    required this.waterSeries,
    required this.workoutSeries,
  });

  final int currentDayNumber;
  final int totalDays;
  final double startingWeight;
  final double currentWeight;
  final int completedDays;
  final int partialDays;
  final int missedDays;
  final int currentStreak;
  final int longestStreak;
  final double mealAdherencePct;
  final double workoutAdherencePct;
  final double waterAdherencePct;
  final List<WeightEntry> weightEntries;
  final List<DayMetricPoint> completionSeries;
  final List<DayMetricPoint> waterSeries;
  final List<DayMetricPoint> workoutSeries;

  double get weightChange => currentWeight - startingWeight;

  @override
  List<Object?> get props => [
    currentDayNumber,
    totalDays,
    startingWeight,
    currentWeight,
    completedDays,
    partialDays,
    missedDays,
    currentStreak,
    longestStreak,
    mealAdherencePct,
    workoutAdherencePct,
    waterAdherencePct,
    weightEntries,
    completionSeries,
    waterSeries,
    workoutSeries,
  ];
}
