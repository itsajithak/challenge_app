import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/repositories/plan_repository.dart';
import '../../../../core/repositories/user_repository.dart';
import '../../../meals/domain/repositories/meal_repository.dart';
import '../../../reminders/domain/entities/reminder.dart';
import '../../../reminders/domain/repositories/reminder_repository.dart';
import '../../../water/domain/repositories/water_repository.dart';
import '../../../weight/domain/repositories/weight_repository.dart';
import '../../../workouts/domain/repositories/workout_repository.dart';
import '../../domain/entities/dashboard_data.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    required PlanRepository planRepository,
    required UserRepository userRepository,
    required MealRepository mealRepository,
    required WorkoutRepository workoutRepository,
    required WaterRepository waterRepository,
    required WeightRepository weightRepository,
    required ReminderRepository reminderRepository,
  }) : _planRepository = planRepository,
       _userRepository = userRepository,
       _mealRepository = mealRepository,
       _workoutRepository = workoutRepository,
       _waterRepository = waterRepository,
       _weightRepository = weightRepository,
       _reminderRepository = reminderRepository,
       super(const DashboardLoading());

  final PlanRepository _planRepository;
  final UserRepository _userRepository;
  final MealRepository _mealRepository;
  final WorkoutRepository _workoutRepository;
  final WaterRepository _waterRepository;
  final WeightRepository _weightRepository;
  final ReminderRepository _reminderRepository;

  int? _lastDayId;
  bool _celebratedForCurrentDay = false;

  Future<void> load() async {
    emit(const DashboardLoading());
    try {
      final user = await _userRepository.getUser();
      if (user == null) {
        emit(const DashboardError('No profile found yet.'));
        return;
      }

      await _planRepository.refreshAndEvaluate();
      final day = await _planRepository.getToday();
      if (day == null) {
        emit(const DashboardError('Your plan hasn\'t started yet.'));
        return;
      }

      final streak = await _planRepository.getStreakStats();
      final meals = await _mealRepository.getDailyMeals(day.id);
      final workout = await _workoutRepository.getDailyWorkout(day.id);
      final waterTotal = await _waterRepository.getTotalForDay(day.id);
      final weightEntry = await _weightRepository.getLatest();
      final consumedCalories = await _mealRepository.consumedCalories(day.id);
      final live = await _planRepository.computeLiveCompletion(day.id);
      final reminders = await _reminderRepository.getAll();

      final data = DashboardData(
        userName: user.name,
        day: day,
        streak: streak,
        startingWeight: user.startingWeight,
        currentWeight: weightEntry?.weight,
        calorieTarget: user.dailyCalorieTarget,
        caloriesConsumed: consumedCalories,
        waterTargetMl: user.waterTargetMl,
        waterConsumedMl: waterTotal,
        meals: meals,
        workout: workout,
        overallPercentage: live.overallPercentage,
        isDayDone: live.overallPercentage >= AppConstants.completedThreshold,
        nextReminder: _findNextReminder(reminders),
      );

      if (_lastDayId != day.id) {
        _lastDayId = day.id;
        _celebratedForCurrentDay = false;
      }

      if (data.isDayDone && !_celebratedForCurrentDay) {
        _celebratedForCurrentDay = true;
        emit(DashboardDayJustCompleted(data));
      } else {
        emit(DashboardLoaded(data));
      }
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  Reminder? _findNextReminder(List<Reminder> reminders) {
    final enabled = reminders.where((r) => r.enabled).toList();
    if (enabled.isEmpty) return null;

    final now = DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;

    Reminder? best;
    var bestDelta = 24 * 60 + 1;
    for (final reminder in enabled) {
      final reminderMinutes = reminder.hour * 60 + reminder.minute;
      final delta = (reminderMinutes - nowMinutes) % (24 * 60);
      final normalizedDelta = delta < 0 ? delta + 24 * 60 : delta;
      if (normalizedDelta < bestDelta) {
        bestDelta = normalizedDelta;
        best = reminder;
      }
    }
    return best;
  }
}
