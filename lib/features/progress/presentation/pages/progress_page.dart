import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/progress_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../weight/domain/entities/weight_entry.dart';
import '../cubit/progress_cubit.dart';
import '../cubit/progress_state.dart';
import '../widgets/mini_bar_chart.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProgressCubit>()..load(),
      child: const _ProgressView(),
    );
  }
}

class _ProgressView extends StatelessWidget {
  const _ProgressView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: BlocBuilder<ProgressCubit, ProgressState>(
        builder: (context, state) {
          if (state is ProgressLoading) return const LoadingView();
          if (state is ProgressError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<ProgressCubit>().load(),
            );
          }
          final data = (state as ProgressLoaded).data;
          return RefreshIndicator(
            onRefresh: () => context.read<ProgressCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('100-Day Progress', style: AppTextStyles.headline),
                const SizedBox(height: 4),
                Text(
                  'Day ${data.currentDayNumber} / ${data.totalDays}',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Weight', style: AppTextStyles.caption),
                          Text(
                            '${data.startingWeight.toStringAsFixed(1)} → ${data.currentWeight.toStringAsFixed(1)} kg',
                            style: AppTextStyles.bodyStrong,
                          ),
                        ],
                      ),
                      Text(
                        '${data.weightChange <= 0 ? '' : '+'}${data.weightChange.toStringAsFixed(1)} kg',
                        style: AppTextStyles.statNumber.copyWith(
                          color: data.weightChange <= 0
                              ? AppColors.statusCompleted
                              : AppColors.statusPartial,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.7,
                  children: [
                    StatTile(value: '${data.completedDays}', label: 'Completed days', color: AppColors.statusCompleted),
                    StatTile(value: '${data.partialDays}', label: 'Partial days', color: AppColors.statusPartial),
                    StatTile(value: '${data.missedDays}', label: 'Missed days', color: AppColors.statusMissed),
                    StatTile(value: '${data.currentStreak}', label: 'Current streak', color: AppColors.primaryGreen),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        value: '${data.waterAdherencePct.round()}%',
                        label: 'Water adherence',
                        color: AppColors.waterBlue,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(
                        value: '${data.workoutAdherencePct.round()}%',
                        label: 'Workout adherence',
                        color: AppColors.accentBlue,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatTile(
                        value: '${data.mealAdherencePct.round()}%',
                        label: 'Meal adherence',
                        color: AppColors.caloriesOrange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Weight Chart'),
                AppCard(
                  child: SizedBox(
                    height: 180,
                    child: data.weightEntries.length >= 2
                        ? _WeightMiniChart(entries: data.weightEntries)
                        : const Center(child: Text('Log weight at least twice to see a trend')),
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Completion Chart'),
                AppCard(
                  child: SizedBox(
                    height: 180,
                    child: MiniBarChart(
                      points: data.completionSeries,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Water Chart'),
                AppCard(
                  child: SizedBox(
                    height: 180,
                    child: MiniBarChart(points: data.waterSeries, color: AppColors.waterBlue),
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Workout Consistency'),
                AppCard(
                  child: SizedBox(
                    height: 180,
                    child: MiniBarChart(
                      points: data.workoutSeries,
                      color: AppColors.accentBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Progress reflects what you\'ve actually logged over these '
                  '${AppConstants.planDurationDays} days — not a guaranteed outcome.',
                  style: AppTextStyles.caption.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WeightMiniChart extends StatelessWidget {
  const _WeightMiniChart({required this.entries});

  final List<WeightEntry> entries;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[
      for (var i = 0; i < entries.length; i++)
        FlSpot(i.toDouble(), entries[i].weight),
    ];
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 34)),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppColors.primaryGreen,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: true, color: AppColors.primaryGreen.withValues(alpha: 0.12)),
          ),
        ],
      ),
    );
  }
}
