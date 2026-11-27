import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repositories/plan_repository.dart';
import '../../domain/repositories/workout_repository.dart';
import 'workout_state.dart';

class WorkoutCubit extends Cubit<WorkoutState> {
  WorkoutCubit({
    required WorkoutRepository workoutRepository,
    required PlanRepository planRepository,
  }) : _workoutRepository = workoutRepository,
       _planRepository = planRepository,
       super(const WorkoutInitial());

  final WorkoutRepository _workoutRepository;
  final PlanRepository _planRepository;

  int? _dayId;

  Future<void> load() async {
    emit(const WorkoutLoading());
    try {
      final day = await _planRepository.getToday();
      if (day == null) {
        emit(const WorkoutError('Your plan hasn\'t started yet.'));
        return;
      }
      _dayId = day.id;
      await _refresh();
    } catch (e) {
      emit(WorkoutError(e.toString()));
    }
  }

  Future<void> toggleExercise(int exerciseId) async {
    final state = this.state;
    final workout = state is WorkoutLoaded
        ? state.workout
        : (state is WorkoutCompleted ? state.workout : null);
    if (workout == null) return;
    await _workoutRepository.toggleExercise(
      workout: workout,
      exerciseId: exerciseId,
    );
    await _refresh();
  }

  Future<void> completeWorkout() async {
    final state = this.state;
    final workout = state is WorkoutLoaded ? state.workout : null;
    if (workout == null) return;
    await _workoutRepository.setCompleted(workout.dailyWorkoutId, true);
    await _refresh();
  }

  Future<void> _refresh() async {
    final dayId = _dayId;
    if (dayId == null) return;
    try {
      final workout = await _workoutRepository.getDailyWorkout(dayId);
      if (workout == null) {
        emit(const WorkoutError('No workout scheduled for today.'));
        return;
      }
      emit(workout.completed ? WorkoutCompleted(workout) : WorkoutLoaded(workout));
    } catch (e) {
      emit(WorkoutError(e.toString()));
    }
  }
}
