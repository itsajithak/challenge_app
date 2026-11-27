import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/completion_banner.dart';
import '../../../../core/widgets/confetti_overlay.dart';
import '../../../../core/widgets/progress_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/task_card.dart';
import '../../../../routes/app_router.dart';
import '../../../meals/domain/entities/meal_type.dart';
import '../../domain/entities/dashboard_data.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DashboardCubit>()..load(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView>
    with WidgetsBindingObserver {
  bool _showConfetti = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<DashboardCubit>().load();
    }
  }

  Future<void> _navigateAndReload(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) async {
    await Navigator.of(context).pushNamed(routeName, arguments: arguments);
    if (context.mounted) {
      context.read<DashboardCubit>().load();
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<DashboardCubit, DashboardState>(
          listener: (context, state) {
            if (state is DashboardDayJustCompleted) {
              setState(() => _showConfetti = true);
              Future.delayed(const Duration(seconds: 3), () {
                if (mounted) setState(() => _showConfetti = false);
              });
            }
          },
          builder: (context, state) {
            if (state is DashboardLoading) return const LoadingView();
            if (state is DashboardError) {
              return ErrorView(
                message: state.message,
                onRetry: () => context.read<DashboardCubit>().load(),
              );
            }

            final data = state is DashboardLoaded
                ? state.data
                : (state as DashboardDayJustCompleted).data;

            return Stack(
              children: [
                RefreshIndicator(
                  onRefresh: () => context.read<DashboardCubit>().load(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      _Header(greeting: _greeting(), data: data),
                      const SizedBox(height: 20),
                      _DaySummaryCard(data: data),
                      const SizedBox(height: 16),
                      if (data.isDayDone) ...[
                        CompletionBanner(
                          dayNumber: data.day.dayNumber,
                          message:
                              'Excellent work! Keep your streak alive 🔥 '
                              '${data.streak.currentStreak} day streak.',
                        ),
                        const SizedBox(height: 16),
                      ],
                      const SectionHeader(title: "Today's Plan"),
                      ...data.meals.map(
                        (meal) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TaskCard(
                            title: meal.mealName,
                            subtitle: meal.mealType.label,
                            scheduledTime: AppDateUtils.formatTimeOfDay(
                              int.parse(meal.scheduledTime.split(':')[0]),
                              int.parse(meal.scheduledTime.split(':')[1]),
                            ),
                            completed: meal.completed,
                            leadingIcon: Icons.restaurant,
                            onTap: () => _navigateAndReload(
                              context,
                              AppRoutes.mealDetail,
                              arguments: meal.dailyMealId,
                            ),
                          ),
                        ),
                      ),
                      if (data.workout != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TaskCard(
                            title: data.workout!.workoutName,
                            subtitle: '${data.workout!.durationMinutes} min',
                            scheduledTime: '6:00 PM',
                            completed: data.workout!.completed,
                            leadingIcon: Icons.fitness_center,
                            onTap: () =>
                                _navigateAndReload(context, AppRoutes.workout),
                          ),
                        ),
                      TaskCard(
                        title: 'Water',
                        subtitle:
                            '${(data.waterConsumedMl / 1000).toStringAsFixed(1)} / '
                            '${(data.waterTargetMl / 1000).toStringAsFixed(1)} L',
                        scheduledTime: 'Throughout the day',
                        completed: data.waterConsumedMl >= data.waterTargetMl,
                        leadingIcon: Icons.water_drop,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _navigateAndReload(context, AppRoutes.water),
                      ),
                      const SizedBox(height: 16),
                      if (data.nextReminder != null) _NextReminderCard(data: data),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => _navigateAndReload(
                          context,
                          AppRoutes.dailyPlan,
                          arguments: data.day.dayNumber,
                        ),
                        icon: const Icon(Icons.checklist),
                        label: Text(
                          data.isDayDone
                              ? "View Today's Plan"
                              : "Complete Today's Plan",
                        ),
                      ),
                    ],
                  ),
                ),
                if (_showConfetti) const Positioned.fill(child: ConfettiOverlay()),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.greeting, required this.data});

  final String greeting;
  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$greeting 👋', style: AppTextStyles.body),
              const SizedBox(height: 2),
              Text(
                'Ready for Day ${data.day.dayNumber}?',
                style: AppTextStyles.headline,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () async {
            await Navigator.of(context).pushNamed(AppRoutes.settings);
            if (context.mounted) context.read<DashboardCubit>().load();
          },
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    );
  }
}

class _DaySummaryCard extends StatelessWidget {
  const _DaySummaryCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final change = data.weightChange;
    final changeLabel = data.currentWeight == null
        ? 'Log your weight to track change'
        : '${change <= 0 ? '' : '+'}${change.toStringAsFixed(1)} kg';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkGreen, AppColors.deepGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DAY ${data.day.dayNumber} / ${AppConstants.planDurationDays}',
                style: AppTextStyles.title.copyWith(color: Colors.white),
              ),
              Row(
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 4),
                  Text(
                    '${data.streak.currentStreak} DAY STREAK',
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              CircularStatRing(
                progress: data.overallPercentage / 100,
                centerLabel: '${data.overallPercentage.round()}%',
                centerSubLabel: 'Today',
                color: Colors.white,
                size: 92,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    await Navigator.of(context).pushNamed(AppRoutes.weight);
                    if (context.mounted) {
                      context.read<DashboardCubit>().load();
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Weight',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right,
                            size: 14,
                            color: Colors.white70,
                          ),
                        ],
                      ),
                      Text(
                        '${data.startingWeight.toStringAsFixed(1)} kg → '
                        '${(data.currentWeight ?? data.startingWeight).toStringAsFixed(1)} kg',
                        style: AppTextStyles.bodyStrong.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        changeLabel,
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Calories: ${data.caloriesConsumed} / ${data.calorieTarget} kcal',
                        style: AppTextStyles.caption.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NextReminderCard extends StatelessWidget {
  const _NextReminderCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final reminder = data.nextReminder!;
    final hour12 = reminder.hour % 12 == 0 ? 12 : reminder.hour % 12;
    final period = reminder.hour >= 12 ? 'PM' : 'AM';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.accentBlue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_active_outlined, color: AppColors.accentBlue),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Next: ${reminder.title} at $hour12:${reminder.minute.toString().padLeft(2, '0')} $period',
              style: AppTextStyles.bodyStrong,
            ),
          ),
        ],
      ),
    );
  }
}
