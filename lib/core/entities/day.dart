import 'package:equatable/equatable.dart';

import 'day_status.dart';

/// One day of the 100-day plan.
class Day extends Equatable {
  const Day({
    required this.id,
    required this.dayNumber,
    required this.date,
    required this.status,
    required this.completionPercentage,
  });

  final int id;
  final int dayNumber;

  /// `yyyy-MM-dd`
  final String date;
  final DayStatus status;
  final double completionPercentage;

  Day copyWith({
    int? id,
    int? dayNumber,
    String? date,
    DayStatus? status,
    double? completionPercentage,
  }) {
    return Day(
      id: id ?? this.id,
      dayNumber: dayNumber ?? this.dayNumber,
      date: date ?? this.date,
      status: status ?? this.status,
      completionPercentage: completionPercentage ?? this.completionPercentage,
    );
  }

  @override
  List<Object?> get props => [id, dayNumber, date, status, completionPercentage];
}
