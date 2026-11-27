import 'package:equatable/equatable.dart';

class WorkoutExercise extends Equatable {
  const WorkoutExercise({
    required this.id,
    required this.workoutId,
    required this.name,
    this.sets,
    this.reps,
    this.durationSeconds,
    this.restSeconds,
    required this.orderIndex,
  });

  final int id;
  final int workoutId;
  final String name;
  final int? sets;
  final int? reps;
  final int? durationSeconds;
  final int? restSeconds;
  final int orderIndex;

  String get prescriptionLabel {
    if (sets != null && reps != null) return '$sets × $reps';
    if (durationSeconds != null) {
      if (durationSeconds! >= 60) {
        final minutes = durationSeconds! / 60;
        return '${minutes % 1 == 0 ? minutes.toInt() : minutes.toStringAsFixed(1)} min';
      }
      return '$durationSeconds sec';
    }
    if (sets != null) return '$sets sets';
    return '';
  }

  @override
  List<Object?> get props => [
    id,
    workoutId,
    name,
    sets,
    reps,
    durationSeconds,
    restSeconds,
    orderIndex,
  ];
}
