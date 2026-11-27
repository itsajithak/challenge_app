import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/buttons.dart';

Future<void> showExerciseTimerSheet(
  BuildContext context, {
  required String exerciseName,
  required int durationSeconds,
}) {
  return showModalBottomSheet(
    context: context,
    isDismissible: true,
    builder: (_) => _ExerciseTimerSheet(
      exerciseName: exerciseName,
      durationSeconds: durationSeconds,
    ),
  );
}

class _ExerciseTimerSheet extends StatefulWidget {
  const _ExerciseTimerSheet({
    required this.exerciseName,
    required this.durationSeconds,
  });

  final String exerciseName;
  final int durationSeconds;

  @override
  State<_ExerciseTimerSheet> createState() => _ExerciseTimerSheetState();
}

class _ExerciseTimerSheetState extends State<_ExerciseTimerSheet> {
  late int _remaining = widget.durationSeconds;
  Timer? _timer;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= 1) {
        timer.cancel();
        setState(() {
          _remaining = 0;
          _running = false;
        });
        return;
      }
      setState(() => _remaining -= 1);
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remaining = widget.durationSeconds;
      _running = false;
    });
  }

  String get _label {
    final minutes = _remaining ~/ 60;
    final seconds = _remaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.exerciseName, style: AppTextStyles.title),
            const SizedBox(height: 20),
            Text(
              _label,
              style: AppTextStyles.displayLarge.copyWith(
                fontSize: 56,
                color: _remaining == 0
                    ? AppColors.statusCompleted
                    : AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Reset',
                    icon: Icons.refresh,
                    onPressed: _reset,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: _running ? 'Pause' : (_remaining == 0 ? 'Done' : 'Start'),
                    icon: _running ? Icons.pause : Icons.play_arrow,
                    onPressed: _remaining == 0 ? () => Navigator.of(context).pop() : _toggle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
