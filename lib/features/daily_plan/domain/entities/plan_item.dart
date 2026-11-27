import 'package:equatable/equatable.dart';

enum PlanItemType { generic, meal, workout, water }

/// A single row on the Daily Plan timeline, normalized from whichever
/// table it actually came from (`daily_tasks`, `daily_meals`,
/// `daily_workouts`, or the water total) so the UI only deals with one
/// shape.
class PlanItem extends Equatable {
  const PlanItem({
    required this.key,
    required this.type,
    required this.refId,
    required this.title,
    this.subtitle,
    required this.scheduledTime,
    required this.completed,
  });

  final String key;
  final PlanItemType type;
  final int refId;
  final String title;
  final String? subtitle;
  final String scheduledTime;
  final bool completed;

  @override
  List<Object?> get props => [
    key,
    type,
    refId,
    title,
    subtitle,
    scheduledTime,
    completed,
  ];
}
