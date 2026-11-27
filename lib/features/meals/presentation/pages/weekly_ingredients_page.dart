import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../cubit/weekly_ingredients_cubit.dart';
import '../cubit/weekly_ingredients_state.dart';

class WeeklyIngredientsPage extends StatelessWidget {
  const WeeklyIngredientsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WeeklyIngredientsCubit>()..load(),
      child: const _WeeklyIngredientsView(),
    );
  }
}

class _WeeklyIngredientsView extends StatelessWidget {
  const _WeeklyIngredientsView();

  String _formatQuantity(double quantity) {
    if (quantity == quantity.roundToDouble()) return quantity.toStringAsFixed(0);
    return quantity.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Ingredient List')),
      body: BlocBuilder<WeeklyIngredientsCubit, WeeklyIngredientsState>(
        builder: (context, state) {
          if (state is WeeklyIngredientsLoading) return const LoadingView();
          if (state is WeeklyIngredientsError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<WeeklyIngredientsCubit>().load(),
            );
          }
          final loaded = state as WeeklyIngredientsLoaded;
          if (loaded.ingredients.isEmpty) {
            return const EmptyStateView(
              title: 'No ingredients yet',
              subtitle: 'Ingredients for this week will show up here.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Day ${loaded.weekStartDay} – Day ${loaded.weekEndDay}',
                style: AppTextStyles.title,
              ),
              const SizedBox(height: 4),
              Text(
                'Combined shopping list for this week\'s planned meals.',
                style: AppTextStyles.caption.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  children: loaded.ingredients
                      .map(
                        (ingredient) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  ingredient.name,
                                  style: AppTextStyles.body,
                                ),
                              ),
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
            ],
          );
        },
      ),
    );
  }
}
