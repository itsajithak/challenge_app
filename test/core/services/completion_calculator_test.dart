import 'package:challenge_app/core/entities/daily_completion.dart';
import 'package:challenge_app/core/services/completion_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CompletionCalculator', () {
    const calculator = CompletionCalculator();

    test('scores a fully completed day as COMPLETED', () {
      final result = calculator.calculate(
        mealsCompleted: 4,
        mealsTotal: 4,
        workoutRequired: true,
        workoutCompleted: true,
        waterMl: 3000,
        waterTargetMl: 3000,
        caloriesConsumed: 2500,
        calorieTarget: 2500,
      );

      expect(result.overallPercentage, 100);
      expect(result.status, CompletionStatus.completed);
    });

    test('a day with nothing logged is MISSED', () {
      final result = calculator.calculate(
        mealsCompleted: 0,
        mealsTotal: 4,
        workoutRequired: true,
        workoutCompleted: false,
        waterMl: 0,
        waterTargetMl: 3000,
        caloriesConsumed: 0,
        calorieTarget: 2500,
      );

      expect(result.overallPercentage, 0);
      expect(result.status, CompletionStatus.missed);
    });

    test('partial completion lands in the PARTIAL band', () {
      final result = calculator.calculate(
        mealsCompleted: 3,
        mealsTotal: 4,
        workoutRequired: true,
        workoutCompleted: false,
        waterMl: 3000,
        waterTargetMl: 3000,
        caloriesConsumed: 2500,
        calorieTarget: 2500,
      );

      // meals: 75% * 0.40 = 30, workout: 0, water: 100% * 0.20 = 20,
      // calories: on target * 0.10 = 10 -> overall 60.
      expect(result.overallPercentage, closeTo(60, 0.01));
      expect(result.status, CompletionStatus.partial);
    });

    test('a day with no meals scheduled treats meal completion as 100%', () {
      final result = calculator.calculate(
        mealsCompleted: 0,
        mealsTotal: 0,
        workoutRequired: true,
        workoutCompleted: true,
        waterMl: 3000,
        waterTargetMl: 3000,
        caloriesConsumed: 2500,
        calorieTarget: 2500,
      );

      expect(result.mealPercentage, 100);
    });

    test('water percentage never exceeds 100% even when over target', () {
      final result = calculator.calculate(
        mealsCompleted: 4,
        mealsTotal: 4,
        workoutRequired: true,
        workoutCompleted: true,
        waterMl: 6000,
        waterTargetMl: 3000,
        caloriesConsumed: 2500,
        calorieTarget: 2500,
      );

      expect(result.waterPercentage, 100);
    });

    test('calories exactly on target score 100% on the calorie axis', () {
      final result = calculator.calculate(
        mealsCompleted: 4,
        mealsTotal: 4,
        workoutRequired: true,
        workoutCompleted: true,
        waterMl: 3000,
        waterTargetMl: 3000,
        caloriesConsumed: 2500,
        calorieTarget: 2500,
      );

      expect(result.caloriePercentage, 100);
    });

    test('80-99% overall lands in VERY GOOD band', () {
      final result = calculator.calculate(
        mealsCompleted: 4,
        mealsTotal: 4,
        workoutRequired: true,
        workoutCompleted: true,
        waterMl: 2000,
        waterTargetMl: 3000,
        caloriesConsumed: 2500,
        calorieTarget: 2500,
      );

      // meals 40 + workout 30 + water (66.6%*20=13.3) + calorie 10 = ~93.3
      expect(result.status, CompletionStatus.veryGood);
    });

    test('custom weights change the overall score', () {
      const weighted = CompletionCalculator(
        weights: CompletionWeights(meals: 1, workout: 0, water: 0, calorie: 0),
      );
      final result = weighted.calculate(
        mealsCompleted: 2,
        mealsTotal: 4,
        workoutRequired: true,
        workoutCompleted: false,
        waterMl: 0,
        waterTargetMl: 3000,
        caloriesConsumed: 0,
        calorieTarget: 2500,
      );

      expect(result.overallPercentage, 50);
    });
  });
}
