import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/progress_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../routes/app_router.dart';
import '../../domain/entities/weight_entry.dart';
import '../cubit/weight_cubit.dart';
import '../cubit/weight_state.dart';

class WeightPage extends StatelessWidget {
  const WeightPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WeightCubit>()..load(),
      child: const _WeightView(),
    );
  }
}

class _WeightView extends StatelessWidget {
  const _WeightView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weight Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.straighten),
            tooltip: 'Body measurements',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.measurements),
          ),
        ],
      ),
      floatingActionButton: BlocBuilder<WeightCubit, WeightState>(
        builder: (context, state) => FloatingActionButton(
          onPressed: () => _showAddDialog(context),
          child: const Icon(Icons.add),
        ),
      ),
      body: BlocBuilder<WeightCubit, WeightState>(
        builder: (context, state) {
          if (state is WeightLoading) return const LoadingView();
          if (state is WeightError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<WeightCubit>().load(),
            );
          }
          final loaded = state as WeightLoaded;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      value: '${loaded.startingWeight.toStringAsFixed(1)} kg',
                      label: 'Starting weight',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      value: '${loaded.currentWeight.toStringAsFixed(1)} kg',
                      label: 'Current weight',
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      value:
                          '${loaded.totalChange <= 0 ? '' : '+'}${loaded.totalChange.toStringAsFixed(1)} kg',
                      label: 'Change since Day 1',
                      color: loaded.totalChange <= 0
                          ? AppColors.statusCompleted
                          : AppColors.statusPartial,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      value: loaded.averageWeeklyChange == null
                          ? '—'
                          : '${loaded.averageWeeklyChange!.toStringAsFixed(2)} kg',
                      label: 'Avg weekly change',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (loaded.entries.length >= 2)
                AppCard(
                  child: SizedBox(height: 220, child: _WeightChart(entries: loaded.entries)),
                )
              else
                const EmptyStateView(
                  title: 'Not enough data yet',
                  subtitle: 'Log your weight at least twice to see a trend chart.',
                  icon: Icons.show_chart,
                ),
              const SizedBox(height: 20),
              Text('History', style: AppTextStyles.title),
              const SizedBox(height: 8),
              AppCard(
                child: Column(
                  children: loaded.entries.reversed
                      .map(
                        (entry) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormat.yMMMd().format(DateTime.parse(entry.loggedAt)),
                                style: AppTextStyles.body,
                              ),
                              Text('${entry.weight.toStringAsFixed(1)} kg', style: AppTextStyles.bodyStrong),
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

  void _showAddDialog(BuildContext context) {
    final controller = TextEditingController();
    final cubit = context.read<WeightCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log weight'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Weight (kg)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final weight = double.tryParse(controller.text.trim());
              if (weight != null && weight > 0) {
                cubit.addEntry(weight);
              }
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _WeightChart extends StatelessWidget {
  const _WeightChart({required this.entries});

  final List<WeightEntry> entries;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[
      for (var i = 0; i < entries.length; i++)
        FlSpot(i.toDouble(), entries[i].weight),
    ];
    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) - 2;
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) + 2;

    return LineChart(
      LineChartData(
        minY: minY,
        maxY: maxY,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppColors.primaryGreen,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primaryGreen.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}
