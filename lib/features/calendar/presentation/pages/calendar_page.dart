import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/entities/day.dart';
import '../../../../core/entities/day_status.dart';
import '../../../../core/services/streak_calculator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/day_status_card.dart';
import '../../../../core/widgets/progress_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../cubit/calendar_cubit.dart';
import '../cubit/calendar_state.dart';
import '../widgets/day_summary_sheet.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CalendarCubit>()..load(),
      child: const _CalendarView(),
    );
  }
}

class _CalendarView extends StatelessWidget {
  const _CalendarView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('100-Day Calendar')),
      body: BlocBuilder<CalendarCubit, CalendarState>(
        builder: (context, state) {
          if (state is CalendarLoading) return const LoadingView();
          if (state is CalendarError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<CalendarCubit>().load(),
            );
          }
          final loaded = state as CalendarLoaded;
          return RefreshIndicator(
            onRefresh: () => context.read<CalendarCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _StreakSummary(stats: loaded.stats),
                const SizedBox(height: 16),
                _Legend(),
                const SizedBox(height: 16),
                ..._weeks(loaded.days).map(
                  (week) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _WeekRow(week: week),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<List<Day>> _weeks(List<Day> days) {
    final weeks = <List<Day>>[];
    for (var i = 0; i < days.length; i += 7) {
      weeks.add(days.sublist(i, i + 7 > days.length ? days.length : i + 7));
    }
    return weeks;
  }
}

class _StreakSummary extends StatelessWidget {
  const _StreakSummary({required this.stats});

  final StreakStats stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatTile(
            value: '${stats.currentStreak}',
            label: 'Current Streak',
            color: AppColors.primaryGreen,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(
            value: '${stats.longestStreak}',
            label: 'Longest Streak',
            color: AppColors.accentBlue,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(
            value: '${stats.completedDays}',
            label: 'Completed',
            color: AppColors.statusCompleted,
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Wrap(
        spacing: 14,
        runSpacing: 8,
        children: const [
          _LegendItem(symbol: '✓', label: 'Completed', color: AppColors.statusCompleted),
          _LegendItem(symbol: '◐', label: 'Partial', color: AppColors.statusPartial),
          _LegendItem(symbol: '✕', label: 'Missed', color: AppColors.statusMissed),
          _LegendItem(symbol: '★', label: 'Today', color: AppColors.statusToday),
          _LegendItem(symbol: '○', label: 'Upcoming', color: AppColors.statusFuture),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.symbol, required this.label, required this.color});

  final String symbol;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(symbol, style: TextStyle(color: color, fontWeight: FontWeight.w800)),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({required this.week});

  final List<Day> week;

  @override
  Widget build(BuildContext context) {
    final weekNumber = ((week.first.dayNumber - 1) ~/ 7) + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Week $weekNumber', style: AppTextStyles.caption),
        const SizedBox(height: 6),
        SizedBox(
          height: 58,
          child: Row(
            children: week
                .map(
                  (day) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: DayStatusChip(
                        dayNumber: day.dayNumber,
                        status: day.status,
                        onTap: day.status == DayStatus.future
                            ? null
                            : () => showDaySummarySheet(context, day),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}
