import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/seed/seed_service.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/repositories/settings_repository.dart';
import '../../../../core/repositories/user_repository.dart';
import '../../../../core/services/completion_calculator.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../reminders/domain/repositories/reminder_repository.dart';
import '../../data/export_service.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required UserRepository userRepository,
    required SettingsRepository settingsRepository,
    required AppDatabase appDatabase,
    required ExportService exportService,
    required SeedService seedService,
    required NotificationService notificationService,
    required ReminderRepository reminderRepository,
  }) : _userRepository = userRepository,
       _settingsRepository = settingsRepository,
       _appDatabase = appDatabase,
       _exportService = exportService,
       _seedService = seedService,
       _notificationService = notificationService,
       _reminderRepository = reminderRepository,
       super(const SettingsLoading());

  final UserRepository _userRepository;
  final SettingsRepository _settingsRepository;
  final AppDatabase _appDatabase;
  final ExportService _exportService;
  final SeedService _seedService;
  final NotificationService _notificationService;
  final ReminderRepository _reminderRepository;

  Future<void> load() async {
    emit(const SettingsLoading());
    try {
      final user = await _userRepository.getUser();
      if (user == null) {
        emit(const SettingsError('No profile found.'));
        return;
      }
      final weights = await _settingsRepository.getCompletionWeights();
      emit(SettingsLoaded(user: user, weights: weights));
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }

  Future<void> updateProfile({
    String? name,
    int? age,
    String? gender,
    double? heightCm,
    int? dailyCalorieTarget,
    int? waterTargetMl,
    double? targetWeight,
    String? workoutIntensity,
    String? skippingIntensity,
  }) async {
    final state = this.state;
    if (state is! SettingsLoaded) return;
    final updated = state.user.copyWith(
      name: name,
      age: age,
      gender: gender,
      heightCm: heightCm,
      dailyCalorieTarget: dailyCalorieTarget,
      waterTargetMl: waterTargetMl,
      targetWeight: targetWeight,
      workoutIntensity: workoutIntensity,
      skippingIntensity: skippingIntensity,
    );
    await _userRepository.updateUser(updated);
    await load();
  }

  Future<void> updateWeights(CompletionWeights weights) async {
    await _settingsRepository.setCompletionWeights(weights);
    await load();
  }

  Future<String> exportData() async {
    final file = await _exportService.buildExportFile();
    await _exportService.exportAndShare();
    return file.path;
  }

  Future<void> deleteAllData() async {
    await _notificationService.cancelAll();
    await _appDatabase.deleteAllData();
  }

  Future<void> resetPlan(DateTime newStartDate) async {
    final state = this.state;
    if (state is! SettingsLoaded) return;
    final updatedUser = state.user.copyWith(
      startDate: AppDateUtils.toDateOnly(newStartDate),
    );
    await _userRepository.updateUser(updatedUser);
    await _appDatabase.resetPlanData();
    await _seedService.generateFullPlan(updatedUser);
    await _reminderRepository.rescheduleAll();
    await load();
  }
}
