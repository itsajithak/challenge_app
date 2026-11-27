import '../entities/day.dart';
import '../entities/day_status.dart';

class StreakStats {
  const StreakStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.completedDays,
    required this.partialDays,
    required this.missedDays,
    required this.remainingDays,
  });

  final int currentStreak;
  final int longestStreak;
  final int completedDays;
  final int partialDays;
  final int missedDays;
  final int remainingDays;
}

/// Pure streak/consistency math over an ordered (by day number) list of
/// [Day]. A day counts toward a streak only when it is `completed` or
/// `veryGood` — `partial` and `missed` both break it.
class StreakCalculator {
  const StreakCalculator();

  StreakStats calculate(List<Day> daysOrderedByNumber) {
    var longest = 0;
    var running = 0;
    var completed = 0;
    var partial = 0;
    var missed = 0;
    var remaining = 0;
    var current = 0;

    for (final day in daysOrderedByNumber) {
      switch (day.status) {
        case DayStatus.completed:
        case DayStatus.veryGood:
          completed++;
          running++;
          current = running;
          longest = running > longest ? running : longest;
          break;
        case DayStatus.partial:
          partial++;
          running = 0;
          current = 0;
          break;
        case DayStatus.missed:
          missed++;
          running = 0;
          current = 0;
          break;
        case DayStatus.today:
        case DayStatus.future:
          remaining++;
          // An in-progress or future day never breaks/extends the streak.
          break;
      }
    }

    return StreakStats(
      currentStreak: current,
      longestStreak: longest,
      completedDays: completed,
      partialDays: partial,
      missedDays: missed,
      remainingDays: remaining,
    );
  }
}
