import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repositories/plan_repository.dart';
import '../../../../core/repositories/user_repository.dart';
import '../../../weight/domain/repositories/weight_repository.dart';
import '../../domain/entities/progress_data.dart';
import 'progress_state.dart';

/// Meal/workout/water adherence come straight from the [DailyCompletion]
/// rows [PlanRepository] already computed at end-of-day, so this cubit
/// doesn't need the meal/workout/water repositories directly.
class ProgressCubit extends Cubit<ProgressState> {
  ProgressCubit({
    required PlanRepository planRepository,
    required WeightRepository weightRepository,
    required UserRepository userRepository,
  }) : _planRepository = planRepository,
       _weightRepository = weightRepository,
       _userRepository = userRepository,
       super(const ProgressLoading());

  final PlanRepository _planRepository;
  final WeightRepository _weightRepository;
  final UserRepository _userRepository;

  Future<void> load() async {
    emit(const ProgressLoading());
    try {
      final user = await _userRepository.getUser();
      final days = await _planRepository.getAllDays();
      final completions = await _planRepository.getAllCompletions();
      final streak = await _planRepository.getStreakStats();
      final weightEntries = await _weightRepository.getAll();

      final dayNumberById = {for (final d in days) d.id: d.dayNumber};
      final completionSeries = completions
          .map(
            (c) => DayMetricPoint(
              dayNumber: dayNumberById[c.dayId] ?? 0,
              value: c.overallPercentage,
            ),
          )
          .toList()
        ..sort((a, b) => a.dayNumber.compareTo(b.dayNumber));

      final waterSeries = completions
          .map(
            (c) => DayMetricPoint(
              dayNumber: dayNumberById[c.dayId] ?? 0,
              value: c.waterPercentage,
            ),
          )
          .toList()
        ..sort((a, b) => a.dayNumber.compareTo(b.dayNumber));

      final workoutSeries = completions
          .map(
            (c) => DayMetricPoint(
              dayNumber: dayNumberById[c.dayId] ?? 0,
              value: c.workoutPercentage,
            ),
          )
          .toList()
        ..sort((a, b) => a.dayNumber.compareTo(b.dayNumber));

      double average(Iterable<double> values) {
        if (values.isEmpty) return 0;
        return values.reduce((a, b) => a + b) / values.length;
      }

      final todayStr = DateTime.now().toIso8601String().substring(0, 10);
      final currentDayNumber = days.isEmpty
          ? 0
          : days.firstWhere((d) => d.date == todayStr, orElse: () => days.last).dayNumber;

      final data = ProgressData(
        currentDayNumber: currentDayNumber,
        totalDays: days.length,
        startingWeight: user?.startingWeight ?? 0,
        currentWeight: weightEntries.isEmpty
            ? (user?.startingWeight ?? 0)
            : weightEntries.last.weight,
        completedDays: streak.completedDays,
        partialDays: streak.partialDays,
        missedDays: streak.missedDays,
        currentStreak: streak.currentStreak,
        longestStreak: streak.longestStreak,
        mealAdherencePct: average(completions.map((c) => c.mealPercentage)),
        workoutAdherencePct: average(completions.map((c) => c.workoutPercentage)),
        waterAdherencePct: average(completions.map((c) => c.waterPercentage)),
        weightEntries: weightEntries,
        completionSeries: completionSeries,
        waterSeries: waterSeries,
        workoutSeries: workoutSeries,
      );

      emit(ProgressLoaded(data));
    } catch (e) {
      emit(ProgressError(e.toString()));
    }
  }
}
