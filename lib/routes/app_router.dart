import 'package:flutter/material.dart';

import '../features/meals/presentation/pages/meal_detail_page.dart';
import '../features/meals/presentation/pages/weekly_ingredients_page.dart';
import '../features/measurements/presentation/pages/measurements_page.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../features/reminders/presentation/pages/reminders_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import '../features/daily_plan/presentation/pages/daily_plan_page.dart';
import '../features/splash/presentation/pages/splash_page.dart';
import '../features/water/presentation/pages/water_page.dart';
import '../features/weight/presentation/pages/weight_page.dart';
import '../features/workouts/presentation/pages/workout_page.dart';
import 'home_shell.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String dailyPlan = '/daily-plan';
  static const String mealDetail = '/meal-detail';
  static const String weeklyIngredients = '/weekly-ingredients';
  static const String workout = '/workout';
  static const String water = '/water';
  static const String weight = '/weight';
  static const String measurements = '/measurements';
  static const String reminders = '/reminders';
  static const String settings = '/settings';
}

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _page(const SplashPage());
      case AppRoutes.onboarding:
        return _page(const OnboardingPage());
      case AppRoutes.home:
        return _page(const HomeShell());
      case AppRoutes.dailyPlan:
        final dayNumber = settings.arguments as int?;
        return _page(DailyPlanPage(dayNumber: dayNumber));
      case AppRoutes.mealDetail:
        final dailyMealId = settings.arguments as int;
        return _page(MealDetailPage(dailyMealId: dailyMealId));
      case AppRoutes.weeklyIngredients:
        return _page(const WeeklyIngredientsPage());
      case AppRoutes.workout:
        return _page(const WorkoutPage());
      case AppRoutes.water:
        return _page(const WaterPage());
      case AppRoutes.weight:
        return _page(const WeightPage());
      case AppRoutes.measurements:
        return _page(const MeasurementsPage());
      case AppRoutes.reminders:
        return _page(const RemindersPage());
      case AppRoutes.settings:
        return _page(const SettingsPage());
      default:
        return _page(const OnboardingPage());
    }
  }

  static MaterialPageRoute<dynamic> _page(Widget child) {
    return MaterialPageRoute(builder: (_) => child);
  }
}
