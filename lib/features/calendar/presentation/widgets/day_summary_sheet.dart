import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/entities/day.dart';
import '../../../../core/entities/day_status.dart';
import '../../../../core/entities/day_summary.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/state_views.dart';
import '../cubit/calendar_cubit.dart';

void showDaySummarySheet(BuildContext context, Day day) {
  final cubit = context.read<CalendarCubit>();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _DaySummarySheet(day: day, cubit: cubit),
  );
}

class _DaySummarySheet extends StatelessWidget {
  const _DaySummarySheet({required this.day, required this.cubit});

  final Day day;
  final CalendarCubit cubit;

  Color _statusColor(DayStatus status) {
    switch (status) {
      case DayStatus.completed:
      case DayStatus.veryGood:
        return AppColors.statusCompleted;
      case DayStatus.partial:
        return AppColors.statusPartial;
      case DayStatus.missed:
        return AppColors.statusMissed;
      case DayStatus.today:
        return AppColors.statusToday;
      case DayStatus.future:
        return AppColors.statusFuture;
    }
  }

  String _statusLabel(DayStatus status) {
    switch (status) {
      case DayStatus.completed:
        return 'COMPLETED';
      case DayStatus.veryGood:
        return 'VERY GOOD';
      case DayStatus.partial:
        return 'PARTIAL';
      case DayStatus.missed:
        return 'MISSED';
      case DayStatus.today:
        return 'IN PROGRESS';
      case DayStatus.future:
        return 'UPCOMING';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FutureBuilder<DaySummary>(
          future: cubit.loadSummary(day),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox(height: 200, child: LoadingView());
            }
            final summary = snapshot.data!;
            final color = _statusColor(day.status);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('DAY ${day.dayNumber} SUMMARY', style: AppTextStyles.title),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _statusLabel(day.status),
                        style: AppTextStyles.caption.copyWith(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _row('Meals', '${summary.mealsCompleted}/${summary.mealsTotal} ${summary.mealsCompleted == summary.mealsTotal && summary.mealsTotal > 0 ? '✓' : ''}'),
                _row('Workout', summary.workoutCompleted ? '✓' : '○'),
                _row(
                  'Water',
                  '${(summary.waterMl / 1000).toStringAsFixed(1)}/${(summary.waterTargetMl / 1000).toStringAsFixed(1)} L',
                ),
                _row('Calories', '${summary.caloriesConsumed} kcal'),
                if (summary.weight != null) _row('Weight', '${summary.weight!.toStringAsFixed(1)} kg'),
                const SizedBox(height: 12),
                Text('Completion', style: AppTextStyles.caption),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (summary.overallPercentage / 100).clamp(0, 1),
                    minHeight: 12,
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
                const SizedBox(height: 6),
                Text('${summary.overallPercentage.round()}%', style: AppTextStyles.bodyStrong),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body),
          Text(value, style: AppTextStyles.bodyStrong),
        ],
      ),
    );
  }
}
