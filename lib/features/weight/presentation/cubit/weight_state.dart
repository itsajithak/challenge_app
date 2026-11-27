import 'package:equatable/equatable.dart';

import '../../domain/entities/weight_entry.dart';

abstract class WeightState extends Equatable {
  const WeightState();

  @override
  List<Object?> get props => [];
}

class WeightLoading extends WeightState {
  const WeightLoading();
}

class WeightLoaded extends WeightState {
  const WeightLoaded({
    required this.entries,
    required this.startingWeight,
    this.targetWeight,
  });

  final List<WeightEntry> entries;
  final double startingWeight;
  final double? targetWeight;

  double get currentWeight =>
      entries.isEmpty ? startingWeight : entries.last.weight;

  double get totalChange => currentWeight - startingWeight;

  double? get averageWeeklyChange {
    if (entries.length < 2) return null;
    final first = DateTime.parse(entries.first.loggedAt);
    final last = DateTime.parse(entries.last.loggedAt);
    final weeks = last.difference(first).inDays / 7;
    if (weeks <= 0) return null;
    return (entries.last.weight - entries.first.weight) / weeks;
  }

  @override
  List<Object?> get props => [entries, startingWeight, targetWeight];
}

class WeightError extends WeightState {
  const WeightError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
