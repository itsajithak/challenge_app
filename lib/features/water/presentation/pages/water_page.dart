import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/progress_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../cubit/water_cubit.dart';
import '../cubit/water_state.dart';

class WaterPage extends StatelessWidget {
  const WaterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WaterCubit>()..load(),
      child: const _WaterView(),
    );
  }
}

class _WaterView extends StatelessWidget {
  const _WaterView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Water Tracker')),
      body: BlocBuilder<WaterCubit, WaterState>(
        builder: (context, state) {
          if (state is WaterInitial || state is WaterLoading) {
            return const LoadingView();
          }
          if (state is WaterError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<WaterCubit>().load(),
            );
          }
          final loaded = state as WaterLoaded;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: CircularStatRing(
                  progress: loaded.targetMl == 0
                      ? 0
                      : loaded.totalMl / loaded.targetMl,
                  centerLabel: '${(loaded.totalMl / 1000).toStringAsFixed(1)} L',
                  centerSubLabel: 'of ${(loaded.targetMl / 1000).toStringAsFixed(1)} L',
                  color: AppColors.waterBlue,
                  size: 180,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: _QuickAddButton(amount: 250)),
                  const SizedBox(width: 10),
                  Expanded(child: _QuickAddButton(amount: 500)),
                  const SizedBox(width: 10),
                  Expanded(child: _QuickAddButton(amount: 750)),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _showCustomAmountDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Custom amount'),
              ),
              const SizedBox(height: 24),
              Text("Today's log", style: AppTextStyles.title),
              const SizedBox(height: 8),
              if (loaded.entries.isEmpty)
                const EmptyStateView(
                  title: 'No water logged yet',
                  subtitle: 'Use the buttons above to log your first glass.',
                  icon: Icons.water_drop_outlined,
                )
              else
                AppCard(
                  child: Column(
                    children: loaded.entries
                        .map(
                          (entry) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat.jm().format(DateTime.parse(entry.loggedAt)),
                                  style: AppTextStyles.body,
                                ),
                                Row(
                                  children: [
                                    Text('${entry.amountMl} ml', style: AppTextStyles.bodyStrong),
                                    IconButton(
                                      icon: const Icon(Icons.close, size: 18),
                                      onPressed: () => context
                                          .read<WaterCubit>()
                                          .deleteEntry(entry.id),
                                    ),
                                  ],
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

  void _showCustomAmountDialog(BuildContext context) {
    final controller = TextEditingController();
    final cubit = context.read<WaterCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add water'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Amount (ml)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amount = int.tryParse(controller.text.trim());
              if (amount != null && amount > 0) {
                cubit.addWater(amount);
              }
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _QuickAddButton extends StatelessWidget {
  const _QuickAddButton({required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () => context.read<WaterCubit>().addWater(amount),
      child: Text('+$amount ml'),
    );
  }
}
