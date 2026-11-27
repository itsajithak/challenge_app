import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/tables/workouts_table.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/entities/user_profile.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../routes/app_router.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SettingsCubit>()..load(),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocConsumer<SettingsCubit, SettingsState>(
        listener: (context, state) {},
        builder: (context, state) {
          if (state is SettingsLoading) return const LoadingView();
          if (state is SettingsError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<SettingsCubit>().load(),
            );
          }
          final loaded = state as SettingsLoaded;
          final user = loaded.user;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SectionHeader(title: 'Profile'),
              AppCard(
                child: Column(
                  children: [
                    _SettingRow(label: 'Name', value: user.name, onTap: () => _editText(context, 'Name', user.name, (v) => context.read<SettingsCubit>().updateProfile(name: v))),
                    const Divider(height: 20),
                    _SettingRow(label: 'Age', value: '${user.age ?? '—'}', onTap: () => _editNumber(context, 'Age', user.age?.toDouble(), (v) => context.read<SettingsCubit>().updateProfile(age: v.round()))),
                    const Divider(height: 20),
                    _SettingRow(label: 'Height (cm)', value: '${user.heightCm ?? '—'}', onTap: () => _editNumber(context, 'Height (cm)', user.heightCm, (v) => context.read<SettingsCubit>().updateProfile(heightCm: v))),
                    const Divider(height: 20),
                    _SettingRow(label: 'Target weight (kg)', value: user.targetWeight?.toStringAsFixed(1) ?? 'Not set', onTap: () => _editNumber(context, 'Target weight (kg)', user.targetWeight, (v) => context.read<SettingsCubit>().updateProfile(targetWeight: v))),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Daily Targets'),
              AppCard(
                child: Column(
                  children: [
                    _SettingRow(label: 'Daily calories', value: '${user.dailyCalorieTarget} kcal', onTap: () => _editNumber(context, 'Daily calorie target', user.dailyCalorieTarget.toDouble(), (v) => context.read<SettingsCubit>().updateProfile(dailyCalorieTarget: v.round()))),
                    const Divider(height: 20),
                    _SettingRow(label: 'Water target', value: '${user.waterTargetMl} ml', onTap: () => _editNumber(context, 'Water target (ml)', user.waterTargetMl.toDouble(), (v) => context.read<SettingsCubit>().updateProfile(waterTargetMl: v.round()))),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Workout'),
              AppCard(
                child: Column(
                  children: [
                    _DropdownRow(
                      label: 'Workout intensity',
                      value: user.workoutIntensity,
                      options: IntensityLevel.selectable,
                      onChanged: (v) => context.read<SettingsCubit>().updateProfile(workoutIntensity: v),
                    ),
                    const Divider(height: 20),
                    _DropdownRow(
                      label: 'Skipping intensity',
                      value: user.skippingIntensity,
                      options: SkippingIntensityValue.all,
                      onChanged: (v) => context.read<SettingsCubit>().updateProfile(skippingIntensity: v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Reminders'),
              AppCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reminder settings'),
                  subtitle: const Text('Times, text, enable/disable'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.reminders),
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Plan'),
              AppCard(
                child: Column(
                  children: [
                    _SettingRow(
                      label: 'Start date',
                      value: DateFormat.yMMMd().format(DateTime.parse(user.startDate)),
                      onTap: null,
                    ),
                    const Divider(height: 20),
                    SecondaryButton(
                      label: 'Reset Plan',
                      icon: Icons.refresh,
                      onPressed: () => _confirmResetPlan(context, user),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Data'),
              AppCard(
                child: Column(
                  children: [
                    SecondaryButton(
                      label: 'Export My Data',
                      icon: Icons.ios_share,
                      onPressed: () async {
                        await context.read<SettingsCubit>().exportData();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Export ready to share')),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    SecondaryButton(
                      label: 'Delete All Data',
                      icon: Icons.delete_outline,
                      onPressed: () => _confirmDeleteAll(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  '100 Days Fat Loss · Fully offline',
                  style: AppTextStyles.caption.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _editText(BuildContext context, String label, String current, ValueChanged<String> onSave) {
    final controller = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Edit $label'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              onSave(controller.text.trim());
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editNumber(BuildContext context, String label, double? current, ValueChanged<double> onSave) {
    final controller = TextEditingController(text: current == null ? '' : current.toString());
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Edit $label'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(controller.text.trim());
              if (value != null) onSave(value);
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmResetPlan(BuildContext context, UserProfile user) {
    final cubit = context.read<SettingsCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Plan?'),
        content: const Text(
          'This restarts your 100-day schedule from today. Your logged '
          'weight and measurement history will be kept, but daily '
          'completion, meals and workouts will be regenerated.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.statusMissed),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              cubit.resetPlan(DateTime.now());
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAll(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete All Data?'),
        content: const Text(
          'This permanently deletes your profile, plan, and every log on '
          'this device. This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.statusMissed),
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await cubit.deleteAllData();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.onboarding,
                  (route) => false,
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body),
          Row(
            children: [
              Text(value, style: AppTextStyles.bodyStrong),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, size: 18),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DropdownRow extends StatelessWidget {
  const _DropdownRow({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.body),
        DropdownButton<String>(
          value: value,
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}
