import 'package:equatable/equatable.dart';

class WaterEntry extends Equatable {
  const WaterEntry({
    required this.id,
    required this.dayId,
    required this.amountMl,
    required this.loggedAt,
  });

  final int id;
  final int dayId;
  final int amountMl;
  final String loggedAt;

  @override
  List<Object?> get props => [id, dayId, amountMl, loggedAt];
}
