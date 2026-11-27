import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repositories/plan_repository.dart';
import '../../../../core/repositories/user_repository.dart';
import '../../domain/repositories/water_repository.dart';
import 'water_state.dart';

class WaterCubit extends Cubit<WaterState> {
  WaterCubit({
    required WaterRepository waterRepository,
    required UserRepository userRepository,
    required PlanRepository planRepository,
  }) : _waterRepository = waterRepository,
       _userRepository = userRepository,
       _planRepository = planRepository,
       super(const WaterInitial());

  final WaterRepository _waterRepository;
  final UserRepository _userRepository;
  final PlanRepository _planRepository;

  int? _dayId;

  Future<void> load() async {
    emit(const WaterLoading());
    try {
      final day = await _planRepository.getToday();
      if (day == null) {
        emit(const WaterError('Your plan hasn\'t started yet.'));
        return;
      }
      _dayId = day.id;
      await _refresh();
    } catch (e) {
      emit(WaterError(e.toString()));
    }
  }

  Future<void> addWater(int amountMl) async {
    final dayId = _dayId;
    if (dayId == null || amountMl <= 0) return;
    await _waterRepository.addEntry(dayId: dayId, amountMl: amountMl);
    await _refresh();
  }

  Future<void> deleteEntry(int entryId) async {
    await _waterRepository.deleteEntry(entryId);
    await _refresh();
  }

  Future<void> _refresh() async {
    final dayId = _dayId;
    if (dayId == null) return;
    try {
      final user = await _userRepository.getUser();
      final entries = await _waterRepository.getEntriesForDay(dayId);
      final total = entries.fold<int>(0, (sum, e) => sum + e.amountMl);
      emit(
        WaterLoaded(
          entries: entries.reversed.toList(),
          totalMl: total,
          targetMl: user?.waterTargetMl ?? 3000,
        ),
      );
    } catch (e) {
      emit(WaterError(e.toString()));
    }
  }
}
