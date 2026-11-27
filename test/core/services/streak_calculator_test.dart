import 'package:challenge_app/core/entities/day.dart';
import 'package:challenge_app/core/entities/day_status.dart';
import 'package:challenge_app/core/services/streak_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

Day _day(int number, DayStatus status) => Day(
  id: number,
  dayNumber: number,
  date: '2026-01-${number.toString().padLeft(2, '0')}',
  status: status,
  completionPercentage: status.countsAsCompleted ? 100 : 0,
);

void main() {
  group('StreakCalculator', () {
    const calculator = StreakCalculator();

    test('counts a clean run of completed days as the current streak', () {
      final days = [
        _day(1, DayStatus.completed),
        _day(2, DayStatus.completed),
        _day(3, DayStatus.veryGood),
        _day(4, DayStatus.today),
        _day(5, DayStatus.future),
      ];

      final stats = calculator.calculate(days);

      expect(stats.currentStreak, 3);
      expect(stats.longestStreak, 3);
      expect(stats.completedDays, 3);
      expect(stats.remainingDays, 2);
    });

    test('a missed day resets the current streak but not the longest', () {
      final days = [
        _day(1, DayStatus.completed),
        _day(2, DayStatus.completed),
        _day(3, DayStatus.completed),
        _day(4, DayStatus.missed),
        _day(5, DayStatus.completed),
      ];

      final stats = calculator.calculate(days);

      expect(stats.currentStreak, 1);
      expect(stats.longestStreak, 3);
      expect(stats.missedDays, 1);
      expect(stats.completedDays, 4);
    });

    test('a partial day also breaks the streak', () {
      final days = [
        _day(1, DayStatus.completed),
        _day(2, DayStatus.partial),
        _day(3, DayStatus.completed),
      ];

      final stats = calculator.calculate(days);

      expect(stats.currentStreak, 1);
      expect(stats.longestStreak, 1);
      expect(stats.partialDays, 1);
    });

    test('an all-future plan has a zero streak', () {
      final days = [
        _day(1, DayStatus.today),
        _day(2, DayStatus.future),
        _day(3, DayStatus.future),
      ];

      final stats = calculator.calculate(days);

      expect(stats.currentStreak, 0);
      expect(stats.longestStreak, 0);
      expect(stats.remainingDays, 3);
    });

    test('current streak reflects the most recent evaluated day, not the max', () {
      final days = [
        _day(1, DayStatus.completed),
        _day(2, DayStatus.completed),
        _day(3, DayStatus.completed),
        _day(4, DayStatus.missed),
        _day(5, DayStatus.completed),
        _day(6, DayStatus.completed),
      ];

      final stats = calculator.calculate(days);

      expect(stats.currentStreak, 2);
      expect(stats.longestStreak, 3);
    });
  });
}
