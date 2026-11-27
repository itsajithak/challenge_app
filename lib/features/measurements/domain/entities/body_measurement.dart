import 'package:equatable/equatable.dart';

class BodyMeasurement extends Equatable {
  const BodyMeasurement({
    required this.id,
    this.waist,
    this.chest,
    this.hip,
    this.neck,
    this.arm,
    this.thigh,
    required this.loggedAt,
    this.dayId,
  });

  final int id;
  final double? waist;
  final double? chest;
  final double? hip;
  final double? neck;
  final double? arm;
  final double? thigh;
  final String loggedAt;
  final int? dayId;

  @override
  List<Object?> get props => [
    id,
    waist,
    chest,
    hip,
    neck,
    arm,
    thigh,
    loggedAt,
    dayId,
  ];
}
