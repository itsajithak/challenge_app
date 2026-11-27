import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/reminder.dart';
import '../cubit/reminder_cubit.dart';
import '../cubit/reminder_state.dart';

class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ReminderCubit>()..load(),
      child: const _RemindersView(),
    );
  }
}

class _RemindersView extends StatelessWidget {
  const _RemindersView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            tooltip: 'Enable notifications',
            onPressed: () async {
              final granted = await context.read<ReminderCubit>().requestPermission();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      granted ? 'Notifications enabled' : 'Notifications not granted',
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<ReminderCubit, ReminderState>(
        builder: (context, state) {
          if (state is ReminderLoading) return const LoadingView();
          if (state is ReminderError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<ReminderCubit>().load(),
            );
          }
          final loaded = state as ReminderLoaded;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: loaded.reminders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _ReminderTile(reminder: loaded.reminders[index]),
          );
        },
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.reminder});

  final Reminder reminder;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reminder.title, style: AppTextStyles.bodyStrong),
                const SizedBox(height: 2),
                Text(reminder.body, style: AppTextStyles.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _pickTime(context),
            child: Text(AppDateUtils.formatTimeOfDay(reminder.hour, reminder.minute)),
          ),
          Switch(
            value: reminder.enabled,
            onChanged: (value) => context.read<ReminderCubit>().setEnabled(reminder, value),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime(BuildContext context) async {
    final cubit = context.read<ReminderCubit>();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: reminder.hour, minute: reminder.minute),
    );
    if (picked != null) {
      cubit.updateTime(reminder, picked.hour, picked.minute);
    }
  }
}
