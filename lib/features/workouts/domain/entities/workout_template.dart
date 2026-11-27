import 'package:equatable/equatable.dart';

class WorkoutTemplate extends Equatable {
  const WorkoutTemplate({
    required this.id,
    required this.name,
    this.description,
    required this.durationMinutes,
    required this.caloriesEstimate,
    required this.intensity,
    required this.workoutType,
  });

  final int id;
  final String name;
  final String? description;
  final int durationMinutes;
  final int caloriesEstimate;
  final String intensity;
  final String workoutType;

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    durationMinutes,
    caloriesEstimate,
    intensity,
    workoutType,
  ];
}
