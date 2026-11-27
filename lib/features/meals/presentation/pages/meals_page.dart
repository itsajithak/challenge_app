import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/task_card.dart';
import '../../../../routes/app_router.dart';
import '../../domain/entities/daily_meal_view.dart';
import '../../domain/entities/meal_type.dart';
import '../cubit/meal_cubit.dart';
import '../cubit/meal_state.dart';

class MealsPage extends StatelessWidget {
  const MealsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MealCubit>()..loadToday(),
      child: const _MealsView(),
    );
  }
}

class _MealsView extends StatelessWidget {
  const _MealsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt),
            tooltip: 'Weekly ingredients',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.weeklyIngredients),
          ),
        ],
      ),
      body: BlocBuilder<MealCubit, MealState>(
        builder: (context, state) {
          if (state is MealLoading) return const LoadingView();
          if (state is MealError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<MealCubit>().loadToday(),
            );
          }
          final loaded = state as MealLoaded;
          if (loaded.meals.isEmpty) {
            return const EmptyStateView(
              title: 'No meals scheduled',
              subtitle: 'Your plan will populate meals automatically.',
            );
          }
          final totalCalories = loaded.meals.fold<int>(
            0,
            (sum, m) => sum + m.effectiveCalories,
          );
          final consumedCalories = loaded.meals
              .where((m) => m.completed)
              .fold<int>(0, (sum, m) => sum + m.effectiveCalories);

          return RefreshIndicator(
            onRefresh: () => context.read<MealCubit>().loadToday(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('DAY ${loaded.dayNumber}', style: AppTextStyles.title),
                const SizedBox(height: 4),
                Text(
                  '$consumedCalories / $totalCalories kcal planned today',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 16),
                for (final type in MealType.values) ...[
                  if (loaded.meals.any((m) => m.mealType == type)) ...[
                    SectionHeader(title: type.label),
                    ...loaded.meals
                        .where((m) => m.mealType == type)
                        .map((meal) => _MealTile(meal: meal)),
                    const SizedBox(height: 8),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MealTile extends StatelessWidget {
  const _MealTile({required this.meal});

  final DailyMealView meal;

  @override
  Widget build(BuildContext context) {
    final parts = meal.scheduledTime.split(':');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TaskCard(
        title: meal.mealName,
        subtitle: '${meal.effectiveCalories} kcal',
        scheduledTime: AppDateUtils.formatTimeOfDay(
          int.parse(parts[0]),
          int.parse(parts[1]),
        ),
        completed: meal.completed,
        leadingIcon: Icons.restaurant,
        onTap: () async {
          await Navigator.of(context).pushNamed(
            AppRoutes.mealDetail,
            arguments: meal.dailyMealId,
          );
          if (context.mounted) context.read<MealCubit>().loadToday();
        },
        onToggle: () => context
            .read<MealCubit>()
            .toggleCompleted(meal.dailyMealId, !meal.completed),
      ),
    );
  }
}
