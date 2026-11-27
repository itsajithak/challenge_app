import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/body_measurement.dart';
import '../cubit/measurement_cubit.dart';
import '../cubit/measurement_state.dart';

class MeasurementsPage extends StatelessWidget {
  const MeasurementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MeasurementCubit>()..load(),
      child: const _MeasurementsView(),
    );
  }
}

class _MeasurementsView extends StatelessWidget {
  const _MeasurementsView();

  static const _fields = ['Waist', 'Chest', 'Hip', 'Neck', 'Arm', 'Thigh'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Body Measurements')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<MeasurementCubit, MeasurementState>(
        builder: (context, state) {
          if (state is MeasurementLoading) return const LoadingView();
          if (state is MeasurementError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<MeasurementCubit>().load(),
            );
          }
          final loaded = state as MeasurementLoaded;
          if (loaded.entries.isEmpty) {
            return const EmptyStateView(
              title: 'No measurements yet',
              subtitle: 'Tap + to log your first waist, chest or hip measurement.',
              icon: Icons.straighten,
            );
          }
          final latest = loaded.entries.last;
          final first = loaded.entries.first;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              for (final field in _fields)
                _MeasurementRow(
                  label: field,
                  first: _valueFor(first, field),
                  latest: _valueFor(latest, field),
                ),
              const SizedBox(height: 16),
              Text('History', style: AppTextStyles.title),
              const SizedBox(height: 8),
              AppCard(
                child: Column(
                  children: loaded.entries.reversed
                      .map(
                        (entry) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat.yMMMd().format(DateTime.parse(entry.loggedAt)),
                                style: AppTextStyles.caption,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _fields
                                    .map((f) => '$f: ${_valueFor(entry, f)?.toStringAsFixed(1) ?? '—'}')
                                    .join('   '),
                                style: AppTextStyles.body,
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  double? _valueFor(BodyMeasurement m, String field) {
    switch (field) {
      case 'Waist':
        return m.waist;
      case 'Chest':
        return m.chest;
      case 'Hip':
        return m.hip;
      case 'Neck':
        return m.neck;
      case 'Arm':
        return m.arm;
      case 'Thigh':
        return m.thigh;
    }
    return null;
  }

  void _showAddDialog(BuildContext context) {
    final controllers = {for (final f in _fields) f: TextEditingController()};
    final cubit = context.read<MeasurementCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log measurements (in)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _fields
                .map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      controller: controllers[f],
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: f),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              cubit.addEntry(
                waist: double.tryParse(controllers['Waist']!.text),
                chest: double.tryParse(controllers['Chest']!.text),
                hip: double.tryParse(controllers['Hip']!.text),
                neck: double.tryParse(controllers['Neck']!.text),
                arm: double.tryParse(controllers['Arm']!.text),
                thigh: double.tryParse(controllers['Thigh']!.text),
              );
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _MeasurementRow extends StatelessWidget {
  const _MeasurementRow({required this.label, this.first, this.latest});

  final String label;
  final double? first;
  final double? latest;

  @override
  Widget build(BuildContext context) {
    if (latest == null) return const SizedBox.shrink();
    final change = (first != null) ? latest! - first! : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTextStyles.bodyStrong),
            Text(
              change == null || change == 0
                  ? '${latest!.toStringAsFixed(1)} in'
                  : '${latest!.toStringAsFixed(1)} in (${change > 0 ? '+' : ''}${change.toStringAsFixed(1)})',
              style: AppTextStyles.body,
            ),
          ],
        ),
      ),
    );
  }
}
