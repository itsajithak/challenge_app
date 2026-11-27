import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/entities/day.dart';
import '../../../../core/repositories/plan_repository.dart';
import '../../../../core/repositories/user_repository.dart';
import '../../../meals/domain/entities/meal_type.dart';
import '../../../meals/domain/repositories/meal_repository.dart';
import '../../../water/domain/repositories/water_repository.dart';
import '../../../workouts/domain/repositories/workout_repository.dart';
import '../../domain/entities/plan_item.dart';
import '../../domain/repositories/daily_task_repository.dart';
import 'daily_plan_state.dart';

class DailyPlanCubit extends Cubit<DailyPlanState> {
  DailyPlanCubit({
    required PlanRepository planRepository,
    required DailyTaskRepository dailyTaskRepository,
    required MealRepository mealRepository,
    required WorkoutRepository workoutRepository,
    required WaterRepository waterRepository,
    required UserRepository userRepository,
  }) : _planRepository = planRepository,
       _dailyTaskRepository = dailyTaskRepository,
       _mealRepository = mealRepository,
       _workoutRepository = workoutRepository,
       _waterRepository = waterRepository,
       _userRepository = userRepository,
       super(const DailyPlanLoading());

  final PlanRepository _planRepository;
  final DailyTaskRepository _dailyTaskRepository;
  final MealRepository _mealRepository;
  final WorkoutRepository _workoutRepository;
  final WaterRepository _waterRepository;
  final UserRepository _userRepository;

  Day? _day;

  Future<void> load({int? dayNumber}) async {
    emit(const DailyPlanLoading());
    try {
      final day = dayNumber == null
          ? await _planRepository.getToday()
          : await _planRepository.getDayByNumber(dayNumber);
      if (day == null) {
        emit(const DailyPlanError('Day not found.'));
        return;
      }
      _day = day;
      await _loadItemsForCurrentDay();
    } catch (e) {
      emit(DailyPlanError(e.toString()));
    }
  }

  /// Re-fetches the currently displayed day (whichever one [load] last
  /// resolved) without changing which day is shown.
  Future<void> refresh() => _loadItemsForCurrentDay();

  Future<void> toggleTask(int taskId, bool completed) async {
    await _dailyTaskRepository.setCompleted(taskId, completed);
    await _loadItemsForCurrentDay();
  }

  Future<void> toggleMeal(int dailyMealId, bool completed) async {
    await _mealRepository.setCompleted(dailyMealId, completed);
    await _loadItemsForCurrentDay();
  }

  Future<void> toggleWorkout(int dailyWorkoutId, bool completed) async {
    await _workoutRepository.setCompleted(dailyWorkoutId, completed);
    await _loadItemsForCurrentDay();
  }

  Future<void> _loadItemsForCurrentDay() async {
    final day = _day;
    if (day == null) return;
    try {
      final user = await _userRepository.getUser();
      final tasks = await _dailyTaskRepository.getForDay(day.id);
      final meals = await _mealRepository.getDailyMeals(day.id);
      final workout = await _workoutRepository.getDailyWorkout(day.id);
      final waterMl = await _waterRepository.getTotalForDay(day.id);
      final live = await _planRepository.computeLiveCompletion(day.id);

      final items = <PlanItem>[
        ...tasks.map(
          (task) => PlanItem(
            key: 'task_${task.id}',
            type: PlanItemType.generic,
            refId: task.id,
            title: task.title,
            subtitle: task.description,
            scheduledTime: task.scheduledTime,
            completed: task.completed,
          ),
        ),
        ...meals.map(
          (meal) => PlanItem(
            key: 'meal_${meal.dailyMealId}',
            type: PlanItemType.meal,
            refId: meal.dailyMealId,
            title: meal.mealName,
            subtitle: '${meal.mealType.label} · ${meal.effectiveCalories} kcal',
            scheduledTime: meal.scheduledTime,
            completed: meal.completed,
          ),
        ),
        if (workout != null)
          PlanItem(
            key: 'workout_${workout.dailyWorkoutId}',
            type: PlanItemType.workout,
            refId: workout.dailyWorkoutId,
            title: workout.workoutName,
            subtitle: '${workout.durationMinutes} min · ${workout.completedExerciseCount}/${workout.exercises.length} exercises',
            scheduledTime: '18:00',
            completed: workout.completed,
          ),
      ]..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));

      items.add(
        PlanItem(
          key: 'water',
          type: PlanItemType.water,
          refId: day.id,
          title: 'Water',
          subtitle: '$waterMl / ${user?.waterTargetMl ?? 0} ml',
          scheduledTime: 'Throughout the day',
          completed: waterMl >= (user?.waterTargetMl ?? 1),
        ),
      );

      emit(
        DailyPlanLoaded(
          day: day,
          items: items,
          waterMl: waterMl,
          waterTargetMl: user?.waterTargetMl ?? 0,
          overallPercentage: live.overallPercentage,
        ),
      );
    } catch (e) {
      emit(DailyPlanError(e.toString()));
    }
  }
}
