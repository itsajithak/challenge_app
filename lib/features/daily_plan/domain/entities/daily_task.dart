import 'package:equatable/equatable.dart';

/// A generic timeline entry for a day that isn't already represented by a
/// meal or workout completion record (e.g. "Morning water + breakfast
/// prep", "Final water & daily review").
class DailyTask extends Equatable {
  const DailyTask({
    required this.id,
    required this.dayId,
    required this.taskType,
    required this.title,
    this.description,
    required this.scheduledTime,
    required this.completed,
    this.completedAt,
  });

  final int id;
  final int dayId;
  final String taskType;
  final String title;
  final String? description;
  final String scheduledTime;
  final bool completed;
  final String? completedAt;

  @override
  List<Object?> get props => [
    id,
    dayId,
    taskType,
    title,
    description,
    scheduledTime,
    completed,
    completedAt,
  ];
}
