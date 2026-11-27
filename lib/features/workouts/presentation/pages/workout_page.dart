import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/daily_workout_view.dart';
import '../../domain/entities/workout_exercise.dart';
import '../cubit/workout_cubit.dart';
import '../cubit/workout_state.dart';
import '../widgets/exercise_timer_sheet.dart';

class WorkoutPage extends StatelessWidget {
  const WorkoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WorkoutCubit>()..load(),
      child: const _WorkoutView(),
    );
  }
}

class _WorkoutView extends StatelessWidget {
  const _WorkoutView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Today's Workout")),
      body: BlocBuilder<WorkoutCubit, WorkoutState>(
        builder: (context, state) {
          if (state is WorkoutInitial || state is WorkoutLoading) {
            return const LoadingView();
          }
          if (state is WorkoutError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<WorkoutCubit>().load(),
            );
          }
          final workout = state is WorkoutCompleted
              ? state.workout
              : (state as WorkoutLoaded).workout;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(workout.workoutName, style: AppTextStyles.headline),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${workout.durationMinutes} min · ~${workout.caloriesEstimate} kcal · ${workout.intensity}',
                style: AppTextStyles.caption.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (state is WorkoutCompleted) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.statusCompleted.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Text('✓', style: TextStyle(fontSize: 22, color: AppColors.statusCompleted)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Workout completed. Great effort today!',
                          style: AppTextStyles.bodyStrong.copyWith(
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              ...workout.exercises.map(
                (exercise) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ExerciseTile(workout: workout, exercise: exercise),
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: workout.completed ? '✓ Workout Completed' : 'Complete Workout',
                icon: Icons.check_circle_outline,
                onPressed: workout.completed
                    ? null
                    : () => context.read<WorkoutCubit>().completeWorkout(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({required this.workout, required this.exercise});

  final DailyWorkoutView workout;
  final WorkoutExercise exercise;

  @override
  Widget build(BuildContext context) {
    final done = workout.isExerciseCompleted(exercise.id);
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name, style: AppTextStyles.bodyStrong),
                const SizedBox(height: 2),
                Text(
                  exercise.prescriptionLabel,
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (exercise.durationSeconds != null)
            TextButton(
              onPressed: () => showExerciseTimerSheet(
                context,
                exerciseName: exercise.name,
                durationSeconds: exercise.durationSeconds!,
              ),
              child: const Text('START'),
            ),
          GestureDetector(
            onTap: () => context.read<WorkoutCubit>().toggleExercise(exercise.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? AppColors.statusCompleted : Colors.transparent,
                border: Border.all(
                  color: done ? AppColors.statusCompleted : scheme.outline,
                  width: 2,
                ),
              ),
              child: done ? const Icon(Icons.check, size: 18, color: Colors.white) : null,
            ),
          ),
        ],
      ),
    );
  }
}
