import 'package:challenge_app/core/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppDateUtils', () {
    test('toDateOnly formats without time and zero-pads', () {
      expect(AppDateUtils.toDateOnly(DateTime(2026, 3, 5)), '2026-03-05');
    });

    test('fromDateOnly parses back to the same calendar date', () {
      final date = AppDateUtils.fromDateOnly('2026-03-05');
      expect(date.year, 2026);
      expect(date.month, 3);
      expect(date.day, 5);
    });

    test('addDays advances the calendar date, including across months', () {
      final result = AppDateUtils.addDays(DateTime(2026, 1, 30), 5);
      expect(AppDateUtils.toDateOnly(result), '2026-02-04');
    });

    test('daysBetween counts whole days regardless of time-of-day', () {
      final from = DateTime(2026, 1, 1, 23, 0);
      final to = DateTime(2026, 1, 3, 1, 0);
      expect(AppDateUtils.daysBetween(from, to), 2);
    });

    test('formatHourMinute and parseHourMinute round-trip', () {
      final formatted = AppDateUtils.formatHourMinute(7, 5);
      expect(formatted, '07:05');
      final (hour, minute) = AppDateUtils.parseHourMinute(formatted);
      expect(hour, 7);
      expect(minute, 5);
    });

    test('formatTimeOfDay uses 12-hour AM/PM format', () {
      expect(AppDateUtils.formatTimeOfDay(0, 0), '12:00 AM');
      expect(AppDateUtils.formatTimeOfDay(13, 30), '01:30 PM');
      expect(AppDateUtils.formatTimeOfDay(23, 59), '11:59 PM');
    });
  });
}
