/// Schema for the `app_settings` table — generic key/value app settings.
class AppSettingsTable {
  AppSettingsTable._();

  static const String tableName = 'app_settings';

  static const String colId = 'id';
  static const String colKey = 'key';
  static const String colValue = 'value';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colKey TEXT NOT NULL UNIQUE,
      $colValue TEXT NOT NULL
    )
  ''';
}

/// Well-known keys stored in [AppSettingsTable.tableName].
class AppSettingKeys {
  AppSettingKeys._();

  static const String onboardingComplete = 'onboarding_complete';
  static const String weightMeals = 'weight_meals';
  static const String weightWorkout = 'weight_workout';
  static const String weightWater = 'weight_water';
  static const String weightCalorie = 'weight_calorie';
  static const String lastEvaluatedDate = 'last_evaluated_date';
  static const String skippingIntensity = 'skipping_intensity';
  static const String themeMode = 'theme_mode';
}
