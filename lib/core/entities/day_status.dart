import '../database/tables/days_table.dart';

/// Lifecycle status of a single day in the 100-day plan.
enum DayStatus { future, today, completed, veryGood, partial, missed }

extension DayStatusX on DayStatus {
  String get value {
    switch (this) {
      case DayStatus.future:
        return DayStatusValue.future;
      case DayStatus.today:
        return DayStatusValue.today;
      case DayStatus.completed:
        return DayStatusValue.completed;
      case DayStatus.veryGood:
        return DayStatusValue.veryGood;
      case DayStatus.partial:
        return DayStatusValue.partial;
      case DayStatus.missed:
        return DayStatusValue.missed;
    }
  }

  bool get isPastOrToday => this != DayStatus.future;

  bool get countsAsCompleted =>
      this == DayStatus.completed || this == DayStatus.veryGood;

  static DayStatus fromValue(String value) {
    switch (value) {
      case DayStatusValue.future:
        return DayStatus.future;
      case DayStatusValue.today:
        return DayStatus.today;
      case DayStatusValue.completed:
        return DayStatus.completed;
      case DayStatusValue.veryGood:
        return DayStatus.veryGood;
      case DayStatusValue.partial:
        return DayStatus.partial;
      case DayStatusValue.missed:
        return DayStatus.missed;
      default:
        return DayStatus.future;
    }
  }
}
