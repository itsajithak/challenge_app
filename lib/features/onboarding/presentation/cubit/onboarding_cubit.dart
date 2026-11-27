import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/seed/seed_service.dart';
import '../../../../core/database/tables/workouts_table.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/repositories/settings_repository.dart';
import '../../../../core/repositories/user_repository.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../reminders/domain/repositories/reminder_repository.dart';
import 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({
    required UserRepository userRepository,
    required SettingsRepository settingsRepository,
    required SeedService seedService,
    required ReminderRepository reminderRepository,
    required NotificationService notificationService,
  }) : _userRepository = userRepository,
       _settingsRepository = settingsRepository,
       _seedService = seedService,
       _reminderRepository = reminderRepository,
       _notificationService = notificationService,
       super(const OnboardingInitial());

  final UserRepository _userRepository;
  final SettingsRepository _settingsRepository;
  final SeedService _seedService;
  final ReminderRepository _reminderRepository;
  final NotificationService _notificationService;

  Future<void> submit({
    required String name,
    String? gender,
    int? age,
    double? heightCm,
    required double startingWeight,
    double? targetWeight,
    required int dailyCalorieTarget,
    required int waterTargetMl,
    required DateTime startDate,
  }) async {
    emit(const OnboardingSubmitting());
    try {
      final user = await _userRepository.createUser(
        name: name,
        gender: gender,
        age: age,
        heightCm: heightCm,
        startingWeight: startingWeight,
        targetWeight: targetWeight,
        dailyCalorieTarget: dailyCalorieTarget,
        waterTargetMl: waterTargetMl,
        workoutIntensity: IntensityLevel.progressive,
        skippingIntensity: SkippingIntensityValue.normal,
        startDate: AppDateUtils.toDateOnly(startDate),
      );

      await _seedService.generateFullPlan(user);
      await _settingsRepository.setOnboardingComplete();

      // The plan exists and onboarding is marked complete — the user
      // must be let through to their Dashboard now. Notification setup
      // runs after, in the background: on some devices the OS
      // permission dialog can be slow or flaky, and it must never be
      // able to strand the user on this form.
      emit(const OnboardingSuccess());
      unawaited(_setupNotifications());
    } catch (e) {
      emit(OnboardingError(e.toString()));
    }
  }

  Future<void> _setupNotifications() async {
    try {
      await _notificationService.init();
      await _notificationService.requestPermission();
      await _reminderRepository.rescheduleAll();
    } catch (_) {
      // Reminders can still be turned on later from Settings; a failure
      // here is not an onboarding failure.
    }
  }
}
