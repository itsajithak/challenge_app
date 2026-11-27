import '../database/daos/settings_dao.dart';
import '../database/tables/app_settings_table.dart';
import '../services/completion_calculator.dart';

/// Wraps generic app settings: onboarding flag, EOD bookkeeping and the
/// configurable completion weights.
class SettingsRepository {
  SettingsRepository(this._settingsDao);

  final SettingsDao _settingsDao;

  Future<bool> isOnboardingComplete() async {
    final value = await _settingsDao.getValue(
      AppSettingKeys.onboardingComplete,
    );
    return value == 'true';
  }

  Future<void> setOnboardingComplete() =>
      _settingsDao.setValue(AppSettingKeys.onboardingComplete, 'true');

  Future<String?> getLastEvaluatedDate() =>
      _settingsDao.getValue(AppSettingKeys.lastEvaluatedDate);

  Future<void> setLastEvaluatedDate(String date) =>
      _settingsDao.setValue(AppSettingKeys.lastEvaluatedDate, date);

  Future<CompletionWeights> getCompletionWeights() async {
    final all = await _settingsDao.getAll();
    double parse(String key, double fallback) {
      final raw = all[key];
      if (raw == null) return fallback;
      return double.tryParse(raw) ?? fallback;
    }

    return CompletionWeights(
      meals: parse(AppSettingKeys.weightMeals, const CompletionWeights().meals),
      workout: parse(
        AppSettingKeys.weightWorkout,
        const CompletionWeights().workout,
      ),
      water: parse(AppSettingKeys.weightWater, const CompletionWeights().water),
      calorie: parse(
        AppSettingKeys.weightCalorie,
        const CompletionWeights().calorie,
      ),
    );
  }

  Future<void> setCompletionWeights(CompletionWeights weights) async {
    await _settingsDao.setValue(
      AppSettingKeys.weightMeals,
      weights.meals.toString(),
    );
    await _settingsDao.setValue(
      AppSettingKeys.weightWorkout,
      weights.workout.toString(),
    );
    await _settingsDao.setValue(
      AppSettingKeys.weightWater,
      weights.water.toString(),
    );
    await _settingsDao.setValue(
      AppSettingKeys.weightCalorie,
      weights.calorie.toString(),
    );
  }
}
