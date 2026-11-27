import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'db_migrations.dart';
import 'tables/app_settings_table.dart';
import 'tables/body_measurements_table.dart';
import 'tables/daily_completion_table.dart';
import 'tables/daily_meals_table.dart';
import 'tables/daily_tasks_table.dart';
import 'tables/daily_workouts_table.dart';
import 'tables/days_table.dart';
import 'tables/meal_ingredients_table.dart';
import 'tables/meals_table.dart';
import 'tables/reminders_table.dart';
import 'tables/users_table.dart';
import 'tables/water_entries_table.dart';
import 'tables/weight_entries_table.dart';
import 'tables/workout_exercises_table.dart';
import 'tables/workouts_table.dart';

/// Owns the single SQLite connection for the whole app. Every DAO reads
/// through [database]; nothing outside this class opens a connection.
class AppDatabase {
  AppDatabase({DatabaseFactory? databaseFactory, String? overridePath})
    : _databaseFactory = databaseFactory,
      _overridePath = overridePath;

  static const int schemaVersion = 1;
  static const String _fileName = '100_days_fat_loss.db';

  final DatabaseFactory? _databaseFactory;
  final String? _overridePath;

  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;
    final opened = await _open();
    _db = opened;
    return opened;
  }

  Future<Database> _open() async {
    final factory = _databaseFactory ?? databaseFactory;
    final path =
        _overridePath ??
        join(await factory.getDatabasesPath(), _fileName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await _createSchema(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          await runMigrations(db, oldVersion, newVersion);
        },
      ),
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute(UsersTable.createTable);
    await db.execute(DaysTable.createTable);
    await db.execute(MealsTable.createTable);
    await db.execute(MealIngredientsTable.createTable);
    await db.execute(DailyMealsTable.createTable);
    await db.execute(WorkoutsTable.createTable);
    await db.execute(WorkoutExercisesTable.createTable);
    await db.execute(DailyWorkoutsTable.createTable);
    await db.execute(WaterEntriesTable.createTable);
    await db.execute(WeightEntriesTable.createTable);
    await db.execute(BodyMeasurementsTable.createTable);
    await db.execute(DailyTasksTable.createTable);
    await db.execute(DailyCompletionTable.createTable);
    await db.execute(RemindersTable.createTable);
    await db.execute(AppSettingsTable.createTable);

    await db.execute(
      'CREATE INDEX idx_daily_meals_day ON ${DailyMealsTable.tableName} (${DailyMealsTable.colDayId})',
    );
    await db.execute(
      'CREATE INDEX idx_daily_workouts_day ON ${DailyWorkoutsTable.tableName} (${DailyWorkoutsTable.colDayId})',
    );
    await db.execute(
      'CREATE INDEX idx_water_entries_day ON ${WaterEntriesTable.tableName} (${WaterEntriesTable.colDayId})',
    );
    await db.execute(
      'CREATE INDEX idx_daily_tasks_day ON ${DailyTasksTable.tableName} (${DailyTasksTable.colDayId})',
    );
    await db.execute(
      'CREATE INDEX idx_meal_ingredients_meal ON ${MealIngredientsTable.tableName} (${MealIngredientsTable.colMealId})',
    );
    await db.execute(
      'CREATE INDEX idx_workout_exercises_workout ON ${WorkoutExercisesTable.tableName} (${WorkoutExercisesTable.colWorkoutId})',
    );
  }

  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }

  /// Wipes only the day-scoped tables (used by Settings > "Reset plan").
  /// Meal/workout templates, reminders, weight and measurement history
  /// are preserved — only the 100-day schedule and its completion state
  /// are cleared, ready for [SeedService] to regenerate.
  Future<void> resetPlanData() async {
    final db = await database;
    await db.transaction((txn) async {
      const dayScopedChildFirst = [
        DailyCompletionTable.tableName,
        DailyTasksTable.tableName,
        WaterEntriesTable.tableName,
        DailyWorkoutsTable.tableName,
        DailyMealsTable.tableName,
        DaysTable.tableName,
      ];
      for (final table in dayScopedChildFirst) {
        await txn.delete(table);
      }
    });
  }

  /// Wipes every row from every table (used by Settings > "Delete all
  /// data"). The database file and schema are kept intact.
  Future<void> deleteAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      const childFirst = [
        DailyCompletionTable.tableName,
        DailyTasksTable.tableName,
        WaterEntriesTable.tableName,
        WeightEntriesTable.tableName,
        BodyMeasurementsTable.tableName,
        DailyWorkoutsTable.tableName,
        WorkoutExercisesTable.tableName,
        WorkoutsTable.tableName,
        DailyMealsTable.tableName,
        MealIngredientsTable.tableName,
        MealsTable.tableName,
        DaysTable.tableName,
        RemindersTable.tableName,
        AppSettingsTable.tableName,
        UsersTable.tableName,
      ];
      for (final table in childFirst) {
        await txn.delete(table);
      }
    });
  }
}
