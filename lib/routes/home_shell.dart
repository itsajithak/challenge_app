import 'package:flutter/material.dart';

import '../features/calendar/presentation/pages/calendar_page.dart';
import '../features/dashboard/presentation/pages/dashboard_page.dart';
import '../features/meals/presentation/pages/meals_page.dart';
import '../features/progress/presentation/pages/progress_page.dart';
import '../features/workouts/presentation/pages/workout_page.dart';

/// Hosts the 5 primary bottom-navigation destinations. Each tab keeps its
/// own state via [IndexedStack] so switching tabs never re-triggers a
/// fresh DB load.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _tabs = [
    DashboardPage(),
    CalendarPage(),
    MealsPage(),
    WorkoutPage(),
    ProgressPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.calendar_today_outlined), selectedIcon: Icon(Icons.calendar_today), label: 'Calendar'),
          NavigationDestination(icon: Icon(Icons.restaurant_outlined), selectedIcon: Icon(Icons.restaurant), label: 'Meals'),
          NavigationDestination(icon: Icon(Icons.fitness_center_outlined), selectedIcon: Icon(Icons.fitness_center), label: 'Workout'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Progress'),
        ],
      ),
    );
  }
}
