import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/repositories/user_repository.dart';
import '../../domain/repositories/weight_repository.dart';
import 'weight_state.dart';

class WeightCubit extends Cubit<WeightState> {
  WeightCubit({
    required WeightRepository weightRepository,
    required UserRepository userRepository,
  }) : _weightRepository = weightRepository,
       _userRepository = userRepository,
       super(const WeightLoading());

  final WeightRepository _weightRepository;
  final UserRepository _userRepository;

  Future<void> load() async {
    emit(const WeightLoading());
    try {
      final user = await _userRepository.getUser();
      final entries = await _weightRepository.getAll();
      emit(
        WeightLoaded(
          entries: entries,
          startingWeight: user?.startingWeight ?? 0,
          targetWeight: user?.targetWeight,
        ),
      );
    } catch (e) {
      emit(WeightError(e.toString()));
    }
  }

  Future<void> addEntry(double weight) async {
    await _weightRepository.addEntry(weight: weight);
    await load();
  }

  Future<void> deleteEntry(int id) async {
    await _weightRepository.deleteEntry(id);
    await load();
  }
}
