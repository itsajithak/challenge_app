import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// The big celebratory "DAY X COMPLETED!" card shown on the Dashboard
/// once every required task for the day is done.
class CompletionBanner extends StatelessWidget {
  const CompletionBanner({
    super.key,
    required this.dayNumber,
    required this.message,
    this.veryGoodOnly = false,
  });

  final int dayNumber;
  final String message;
  final bool veryGoodOnly;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryGreen, AppColors.darkGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        children: [
          const Text('🎉', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 10),
          Text(
            veryGoodOnly
                ? 'DAY $dayNumber — VERY GOOD!'
                : 'DAY $dayNumber COMPLETED!',
            textAlign: TextAlign.center,
            style: AppTextStyles.headline.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }
}
