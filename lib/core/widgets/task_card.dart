import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';

/// A single checkable row used across Daily Plan, Meals and Workout —
/// "✓ Completed" or "○ Pending" per the spec's task cards.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.scheduledTime,
    required this.completed,
    this.onTap,
    this.onToggle,
    this.leadingIcon,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final String scheduledTime;
  final bool completed;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  final IconData? leadingIcon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          if (leadingIcon != null) ...[
            CircleAvatar(
              radius: 20,
              backgroundColor: scheme.primary.withValues(alpha: 0.1),
              child: Icon(leadingIcon, color: scheme.primary, size: 20),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyStrong,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle == null ? scheduledTime : '$scheduledTime · $subtitle',
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (trailing != null)
            trailing!
          else
            GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: completed
                      ? AppColors.statusCompleted
                      : Colors.transparent,
                  border: Border.all(
                    color: completed ? AppColors.statusCompleted : scheme.outline,
                    width: 2,
                  ),
                ),
                child: completed
                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}
