import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/task_card.dart';
import '../../../../routes/app_router.dart';
import '../../domain/entities/plan_item.dart';
import '../cubit/daily_plan_cubit.dart';
import '../cubit/daily_plan_state.dart';

class DailyPlanPage extends StatelessWidget {
  const DailyPlanPage({super.key, this.dayNumber});

  final int? dayNumber;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DailyPlanCubit>()..load(dayNumber: dayNumber),
      child: const _DailyPlanView(),
    );
  }
}

class _DailyPlanView extends StatelessWidget {
  const _DailyPlanView();

  IconData _iconFor(PlanItemType type) {
    switch (type) {
      case PlanItemType.meal:
        return Icons.restaurant;
      case PlanItemType.workout:
        return Icons.fitness_center;
      case PlanItemType.water:
        return Icons.water_drop;
      case PlanItemType.generic:
        return Icons.task_alt;
    }
  }

  String _timeLabel(String scheduledTime) {
    if (!scheduledTime.contains(':')) return scheduledTime;
    final parts = scheduledTime.split(':');
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return scheduledTime;
    return AppDateUtils.formatTimeOfDay(hour, minute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Plan')),
      body: BlocBuilder<DailyPlanCubit, DailyPlanState>(
        builder: (context, state) {
          if (state is DailyPlanLoading) return const LoadingView();
          if (state is DailyPlanError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<DailyPlanCubit>().load(),
            );
          }
          final loaded = state as DailyPlanLoaded;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'DAY ${loaded.day.dayNumber}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text('${loaded.overallPercentage.round()}% complete today'),
              const SizedBox(height: 16),
              ...loaded.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TaskCard(
                    title: item.title,
                    subtitle: item.subtitle,
                    scheduledTime: _timeLabel(item.scheduledTime),
                    completed: item.completed,
                    leadingIcon: _iconFor(item.type),
                    onTap: () => _handleTap(context, item),
                    onToggle: () => _handleToggle(context, item),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleTap(BuildContext context, PlanItem item) {
    switch (item.type) {
      case PlanItemType.meal:
        _navigateAndReload(context, AppRoutes.mealDetail, arguments: item.refId);
        break;
      case PlanItemType.workout:
        _navigateAndReload(context, AppRoutes.workout);
        break;
      case PlanItemType.water:
        _navigateAndReload(context, AppRoutes.water);
        break;
      case PlanItemType.generic:
        _handleToggle(context, item);
        break;
    }
  }

  void _handleToggle(BuildContext context, PlanItem item) {
    final cubit = context.read<DailyPlanCubit>();
    switch (item.type) {
      case PlanItemType.generic:
        cubit.toggleTask(item.refId, !item.completed);
        break;
      case PlanItemType.meal:
        cubit.toggleMeal(item.refId, !item.completed);
        break;
      case PlanItemType.workout:
        cubit.toggleWorkout(item.refId, !item.completed);
        break;
      case PlanItemType.water:
        _navigateAndReload(context, AppRoutes.water);
        break;
    }
  }

  Future<void> _navigateAndReload(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) async {
    final cubit = context.read<DailyPlanCubit>();
    await Navigator.of(context).pushNamed(routeName, arguments: arguments);
    cubit.refresh();
  }
}
