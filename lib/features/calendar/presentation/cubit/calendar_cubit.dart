import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/entities/day.dart';
import '../../../../core/entities/day_summary.dart';
import '../../../../core/repositories/plan_repository.dart';
import 'calendar_state.dart';

class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit({required PlanRepository planRepository})
    : _planRepository = planRepository,
      super(const CalendarLoading());

  final PlanRepository _planRepository;

  Future<void> load() async {
    emit(const CalendarLoading());
    try {
      await _planRepository.refreshAndEvaluate();
      final days = await _planRepository.getAllDays();
      final stats = await _planRepository.getStreakStats();
      emit(CalendarLoaded(days: days, stats: stats));
    } catch (e) {
      emit(CalendarError(e.toString()));
    }
  }

  Future<DaySummary> loadSummary(Day day) => _planRepository.getDaySummary(day);
}
