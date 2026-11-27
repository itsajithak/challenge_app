import 'package:equatable/equatable.dart';

import '../../domain/entities/body_measurement.dart';

abstract class MeasurementState extends Equatable {
  const MeasurementState();

  @override
  List<Object?> get props => [];
}

class MeasurementLoading extends MeasurementState {
  const MeasurementLoading();
}

class MeasurementLoaded extends MeasurementState {
  const MeasurementLoaded(this.entries);

  final List<BodyMeasurement> entries;

  @override
  List<Object?> get props => [entries];
}

class MeasurementError extends MeasurementState {
  const MeasurementError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
