import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/repositories/settings_repository.dart';
import 'splash_state.dart';

/// Drives the splash screen. Unlike other cubits, this one wires up the
/// dependency graph itself — it runs before anything else in the app has
/// had a chance to call [setupServiceLocator].
class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(const SplashLoading());

  static const _minimumVisibleDuration = Duration(milliseconds: 1400);

  Future<void> bootstrap() async {
    final start = DateTime.now();
    var onboardingComplete = false;
    try {
      await setupServiceLocator();
      await sl<NotificationService>().init();
      onboardingComplete = await sl<SettingsRepository>().isOnboardingComplete();
    } catch (_) {
      // Bootstrap failed for some reason — fall back to onboarding rather
      // than leaving the user stuck on a blank splash screen.
      onboardingComplete = false;
    }

    await _waitOutMinimumDuration(start);
    emit(SplashReady(onboardingComplete: onboardingComplete));
  }

  Future<void> _waitOutMinimumDuration(DateTime start) async {
    final elapsed = DateTime.now().difference(start);
    if (elapsed < _minimumVisibleDuration) {
      await Future.delayed(_minimumVisibleDuration - elapsed);
    }
  }
}
