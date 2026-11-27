import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/state_views.dart';
import '../cubit/meal_detail_cubit.dart';
import '../cubit/meal_detail_state.dart';

class MealDetailPage extends StatelessWidget {
  const MealDetailPage({super.key, required this.dailyMealId});

  final int dailyMealId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MealDetailCubit>()..load(dailyMealId),
      child: const _MealDetailView(),
    );
  }
}

class _MealDetailView extends StatelessWidget {
  const _MealDetailView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meal Details')),
      body: BlocBuilder<MealDetailCubit, MealDetailState>(
        builder: (context, state) {
          if (state is MealDetailLoading) return const LoadingView();
          if (state is MealDetailError) {
            return ErrorView(message: state.message);
          }
          final loaded = state as MealDetailLoaded;
          final meal = loaded.meal;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(meal.mealName, style: AppTextStyles.headline),
              if (meal.description != null) ...[
                const SizedBox(height: 6),
                Text(
                  meal.description!,
                  style: AppTextStyles.body.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Estimated calories', style: AppTextStyles.subtitle),
                        Text(
                          '${meal.effectiveCalories} kcal',
                          style: AppTextStyles.bodyStrong.copyWith(
                            color: AppColors.caloriesOrange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Calories are estimates. Adjust servings below to fit your '
                      'meal.',
                      style: AppTextStyles.caption.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('Servings: ${meal.servingMultiplier.toStringAsFixed(2)}x'),
                    Slider(
                      value: meal.servingMultiplier.clamp(0.25, 3.0),
                      min: 0.25,
                      max: 3.0,
                      divisions: 11,
                      label: '${meal.servingMultiplier.toStringAsFixed(2)}x',
                      onChanged: (value) => context
                          .read<MealDetailCubit>()
                          .updateServing(servingMultiplier: value),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Protein ${(meal.protein * meal.servingMultiplier).toStringAsFixed(0)}g · '
                          'Carbs ${(meal.carbs * meal.servingMultiplier).toStringAsFixed(0)}g · '
                          'Fat ${(meal.fat * meal.servingMultiplier).toStringAsFixed(0)}g',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('Ingredients', style: AppTextStyles.title),
              const SizedBox(height: 8),
              AppCard(
                child: Column(
                  children: loaded.ingredients
                      .map(
                        (ingredient) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(ingredient.name, style: AppTextStyles.body),
                              Text(
                                '${_formatQuantity(ingredient.quantity)} ${ingredient.unit}',
                                style: AppTextStyles.bodyStrong,
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: meal.completed ? '✓ Completed' : 'Mark as Completed',
                icon: meal.completed ? Icons.check_circle : Icons.check,
                onPressed: () => context.read<MealDetailCubit>().toggleCompleted(),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatQuantity(double quantity) {
    if (quantity == quantity.roundToDouble()) return quantity.toStringAsFixed(0);
    return quantity.toStringAsFixed(1);
  }
}
