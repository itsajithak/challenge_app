import 'package:flutter/material.dart';

import '../entities/day_status.dart';
import '../theme/app_colors.dart';

/// One cell in the 100-day calendar grid.
class DayStatusChip extends StatelessWidget {
  const DayStatusChip({
    super.key,
    required this.dayNumber,
    required this.status,
    this.onTap,
  });

  final int dayNumber;
  final DayStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final config = _configFor(status);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: config.background,
          borderRadius: BorderRadius.circular(12),
          border: status == DayStatus.today
              ? Border.all(color: AppColors.statusToday, width: 2)
              : null,
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$dayNumber',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: config.foreground,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              config.symbol,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: config.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }

  _StatusVisual _configFor(DayStatus status) {
    switch (status) {
      case DayStatus.completed:
      case DayStatus.veryGood:
        return _StatusVisual(
          AppColors.statusCompleted.withValues(alpha: 0.16),
          AppColors.statusCompleted,
          '✓',
        );
      case DayStatus.partial:
        return _StatusVisual(
          AppColors.statusPartial.withValues(alpha: 0.18),
          AppColors.statusPartial,
          '◐',
        );
      case DayStatus.missed:
        return _StatusVisual(
          AppColors.statusMissed.withValues(alpha: 0.16),
          AppColors.statusMissed,
          '✕',
        );
      case DayStatus.today:
        return _StatusVisual(
          AppColors.statusToday.withValues(alpha: 0.14),
          AppColors.statusToday,
          '★',
        );
      case DayStatus.future:
        return _StatusVisual(
          AppColors.statusFuture.withValues(alpha: 0.14),
          AppColors.statusFuture,
          '○',
        );
    }
  }
}

class _StatusVisual {
  const _StatusVisual(this.background, this.foreground, this.symbol);

  final Color background;
  final Color foreground;
  final String symbol;
}
