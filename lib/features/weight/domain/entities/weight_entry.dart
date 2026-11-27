import 'package:equatable/equatable.dart';

class WeightEntry extends Equatable {
  const WeightEntry({
    required this.id,
    required this.weight,
    required this.loggedAt,
    this.dayId,
  });

  final int id;
  final double weight;
  final String loggedAt;
  final int? dayId;

  @override
  List<Object?> get props => [id, weight, loggedAt, dayId];
}
