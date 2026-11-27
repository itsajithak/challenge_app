import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/measurement_repository.dart';
import 'measurement_state.dart';

class MeasurementCubit extends Cubit<MeasurementState> {
  MeasurementCubit({required MeasurementRepository measurementRepository})
    : _measurementRepository = measurementRepository,
      super(const MeasurementLoading());

  final MeasurementRepository _measurementRepository;

  Future<void> load() async {
    emit(const MeasurementLoading());
    try {
      final entries = await _measurementRepository.getAll();
      emit(MeasurementLoaded(entries));
    } catch (e) {
      emit(MeasurementError(e.toString()));
    }
  }

  Future<void> addEntry({
    double? waist,
    double? chest,
    double? hip,
    double? neck,
    double? arm,
    double? thigh,
  }) async {
    await _measurementRepository.addEntry(
      waist: waist,
      chest: chest,
      hip: hip,
      neck: neck,
      arm: arm,
      thigh: thigh,
    );
    await load();
  }
}
