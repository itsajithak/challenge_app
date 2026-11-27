import 'package:equatable/equatable.dart';

import '../../domain/entities/water_entry.dart';

abstract class WaterState extends Equatable {
  const WaterState();

  @override
  List<Object?> get props => [];
}

class WaterInitial extends WaterState {
  const WaterInitial();
}

class WaterLoading extends WaterState {
  const WaterLoading();
}

class WaterLoaded extends WaterState {
  const WaterLoaded({
    required this.entries,
    required this.totalMl,
    required this.targetMl,
  });

  final List<WaterEntry> entries;
  final int totalMl;
  final int targetMl;

  @override
  List<Object?> get props => [entries, totalMl, targetMl];
}

class WaterError extends WaterState {
  const WaterError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
