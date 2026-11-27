import '../constants/app_constants.dart';
import '../entities/daily_completion.dart';

/// Configurable weights for the end-of-day completion calculation.
/// Must sum to 1.0.
class CompletionWeights {
  const CompletionWeights({
    this.meals = AppConstants.defaultMealWeight,
    this.workout = AppConstants.defaultWorkoutWeight,
    this.water = AppConstants.defaultWaterWeight,
    this.calorie = AppConstants.defaultCalorieWeight,
  });

  final double meals;
  final double workout;
  final double water;
  final double calorie;
}

class CompletionResult {
  const CompletionResult({
    required this.mealPercentage,
    required this.workoutPercentage,
    required this.waterPercentage,
    required this.caloriePercentage,
    required this.overallPercentage,
    required this.status,
  });

  final double mealPercentage;
  final double workoutPercentage;
  final double waterPercentage;
  final double caloriePercentage;
  final double overallPercentage;
  final CompletionStatus status;
}

/// Pure, side-effect-free daily completion math. No task is ever marked
/// complete automatically — this only scores whatever was actually
/// recorded for the day.
class CompletionCalculator {
  const CompletionCalculator({this.weights = const CompletionWeights()});

  final CompletionWeights weights;

  CompletionResult calculate({
    required int mealsCompleted,
    required int mealsTotal,
    required bool workoutRequired,
    required bool workoutCompleted,
    required int waterMl,
    required int waterTargetMl,
    required int caloriesConsumed,
    required int calorieTarget,
  }) {
    final mealPct = mealsTotal <= 0
        ? 100.0
        : ((mealsCompleted / mealsTotal) * 100).clamp(0, 100).toDouble();

    final workoutPct = !workoutRequired
        ? 100.0
        : (workoutCompleted ? 100.0 : 0.0);

    final waterPct = waterTargetMl <= 0
        ? 100.0
        : ((waterMl / waterTargetMl) * 100).clamp(0, 100).toDouble();

    final caloriePct = _caloriePercentage(caloriesConsumed, calorieTarget);

    final overall =
        (mealPct * weights.meals) +
        (workoutPct * weights.workout) +
        (waterPct * weights.water) +
        (caloriePct * weights.calorie);

    return CompletionResult(
      mealPercentage: mealPct,
      workoutPercentage: workoutPct,
      waterPercentage: waterPct,
      caloriePercentage: caloriePct,
      overallPercentage: overall.clamp(0, 100).toDouble(),
      status: statusFor(overall),
    );
  }

  double _caloriePercentage(int consumed, int target) {
    if (target <= 0) return 100;
    if (consumed <= 0) return 0;
    final ratio = consumed / target;
    final deviation = (ratio - 1).abs();
    if (deviation <= AppConstants.calorieTargetTolerance) return 100;
    // Linearly decay from 100% at the tolerance edge to 0% at 2x deviation.
    final decay =
        (deviation - AppConstants.calorieTargetTolerance) /
        AppConstants.calorieTargetTolerance;
    return (100 * (1 - decay)).clamp(0, 100).toDouble();
  }

  static CompletionStatus statusFor(double overallPercentage) {
    if (overallPercentage >= AppConstants.completedThreshold) {
      return CompletionStatus.completed;
    }
    if (overallPercentage >= AppConstants.veryGoodThreshold) {
      return CompletionStatus.veryGood;
    }
    if (overallPercentage >= AppConstants.partialThreshold) {
      return CompletionStatus.partial;
    }
    return CompletionStatus.missed;
  }
}
