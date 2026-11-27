import '../database/tables/workouts_table.dart';

/// Resolves which intensity level a given plan day should use.
///
/// Days 1–14: beginner. Days 15–30: ramping beginner→intermediate.
/// Days 31–60: intermediate. Days 61–80: ramping intermediate→advanced.
/// Days 81–100: advanced. A user who picked a fixed level (rather than
/// "progressive") always gets that level instead.
class WorkoutIntensityResolver {
  const WorkoutIntensityResolver();

  String intensityForDay(int dayNumber, String userWorkoutIntensity) {
    if (userWorkoutIntensity != IntensityLevel.progressive) {
      return userWorkoutIntensity;
    }
    if (dayNumber <= 14) return IntensityLevel.beginner;
    if (dayNumber <= 30) {
      return dayNumber.isEven
          ? IntensityLevel.intermediate
          : IntensityLevel.beginner;
    }
    if (dayNumber <= 60) return IntensityLevel.intermediate;
    if (dayNumber <= 80) {
      return dayNumber.isEven
          ? IntensityLevel.advanced
          : IntensityLevel.intermediate;
    }
    return IntensityLevel.advanced;
  }
}
