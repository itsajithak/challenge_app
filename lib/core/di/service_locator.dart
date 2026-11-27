import 'package:get_it/get_it.dart';

import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../features/calendar/presentation/cubit/calendar_cubit.dart';
import '../../features/daily_plan/data/datasources/daily_task_local_data_source.dart';
import '../../features/daily_plan/data/repositories/daily_task_repository_impl.dart';
import '../../features/daily_plan/domain/repositories/daily_task_repository.dart';
import '../../features/daily_plan/presentation/cubit/daily_plan_cubit.dart';
import '../../features/measurements/data/datasources/measurement_local_data_source.dart';
import '../../features/measurements/data/repositories/measurement_repository_impl.dart';
import '../../features/measurements/domain/repositories/measurement_repository.dart';
import '../../features/measurements/presentation/cubit/measurement_cubit.dart';
import '../../features/meals/data/datasources/meal_local_data_source.dart';
import '../../features/meals/data/repositories/meal_repository_impl.dart';
import '../../features/meals/domain/repositories/meal_repository.dart';
import '../../features/meals/presentation/cubit/meal_cubit.dart';
import '../../features/meals/presentation/cubit/meal_detail_cubit.dart';
import '../../features/meals/presentation/cubit/weekly_ingredients_cubit.dart';
import '../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../features/progress/presentation/cubit/progress_cubit.dart';
import '../../features/reminders/data/datasources/reminder_local_data_source.dart';
import '../../features/reminders/data/repositories/reminder_repository_impl.dart';
import '../../features/reminders/domain/repositories/reminder_repository.dart';
import '../../features/reminders/presentation/cubit/reminder_cubit.dart';
import '../../features/settings/data/export_service.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../features/water/data/datasources/water_local_data_source.dart';
import '../../features/water/data/repositories/water_repository_impl.dart';
import '../../features/water/domain/repositories/water_repository.dart';
import '../../features/water/presentation/cubit/water_cubit.dart';
import '../../features/weight/data/datasources/weight_local_data_source.dart';
import '../../features/weight/data/repositories/weight_repository_impl.dart';
import '../../features/weight/domain/repositories/weight_repository.dart';
import '../../features/weight/presentation/cubit/weight_cubit.dart';
import '../../features/workouts/data/datasources/workout_local_data_source.dart';
import '../../features/workouts/data/repositories/workout_repository_impl.dart';
import '../../features/workouts/domain/repositories/workout_repository.dart';
import '../../features/workouts/presentation/cubit/workout_cubit.dart';
import '../database/app_database.dart';
import '../database/daos/completion_dao.dart';
import '../database/daos/day_dao.dart';
import '../database/daos/settings_dao.dart';
import '../database/daos/user_dao.dart';
import '../database/seed/seed_service.dart';
import '../notifications/notification_service.dart';
import '../repositories/plan_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/user_repository.dart';

final GetIt sl = GetIt.instance;

/// Wires the whole dependency graph: DB → DAOs → repositories → cubits.
/// Call once, before `runApp`.
Future<void> setupServiceLocator() async {
  // Core infrastructure
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());
  sl.registerLazySingleton<NotificationService>(() => NotificationService());

  // Core DAOs
  sl.registerLazySingleton<UserDao>(() => UserDao(sl()));
  sl.registerLazySingleton<DayDao>(() => DayDao(sl()));
  sl.registerLazySingleton<CompletionDao>(() => CompletionDao(sl()));
  sl.registerLazySingleton<SettingsDao>(() => SettingsDao(sl()));

  // Feature DAOs
  sl.registerLazySingleton<MealLocalDataSource>(() => MealLocalDataSource(sl()));
  sl.registerLazySingleton<WorkoutLocalDataSource>(
    () => WorkoutLocalDataSource(sl()),
  );
  sl.registerLazySingleton<WaterLocalDataSource>(() => WaterLocalDataSource(sl()));
  sl.registerLazySingleton<WeightLocalDataSource>(
    () => WeightLocalDataSource(sl()),
  );
  sl.registerLazySingleton<MeasurementLocalDataSource>(
    () => MeasurementLocalDataSource(sl()),
  );
  sl.registerLazySingleton<ReminderLocalDataSource>(
    () => ReminderLocalDataSource(sl()),
  );
  sl.registerLazySingleton<DailyTaskLocalDataSource>(
    () => DailyTaskLocalDataSource(sl()),
  );

  // Core repositories
  sl.registerLazySingleton<UserRepository>(() => UserRepository(sl()));
  sl.registerLazySingleton<SettingsRepository>(() => SettingsRepository(sl()));

  // Feature repositories (behind their domain interfaces)
  sl.registerLazySingleton<MealRepository>(() => MealRepositoryImpl(sl()));
  sl.registerLazySingleton<WorkoutRepository>(() => WorkoutRepositoryImpl(sl()));
  sl.registerLazySingleton<WaterRepository>(() => WaterRepositoryImpl(sl()));
  sl.registerLazySingleton<WeightRepository>(() => WeightRepositoryImpl(sl()));
  sl.registerLazySingleton<MeasurementRepository>(
    () => MeasurementRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<DailyTaskRepository>(
    () => DailyTaskRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<ReminderRepository>(
    () => ReminderRepositoryImpl(sl(), sl()),
  );

  sl.registerLazySingleton<PlanRepository>(
    () => PlanRepository(
      dayDao: sl(),
      completionDao: sl(),
      userRepository: sl(),
      settingsRepository: sl(),
      mealRepository: sl(),
      workoutRepository: sl(),
      waterRepository: sl(),
      weightRepository: sl(),
    ),
  );

  sl.registerLazySingleton<SeedService>(
    () => SeedService(
      appDatabase: sl(),
      mealDataSource: sl(),
      workoutDataSource: sl(),
      reminderDataSource: sl(),
    ),
  );

  sl.registerLazySingleton<ExportService>(() => ExportService(sl()));

  // Cubits — a fresh instance per screen
  sl.registerFactory<OnboardingCubit>(
    () => OnboardingCubit(
      userRepository: sl(),
      settingsRepository: sl(),
      seedService: sl(),
      reminderRepository: sl(),
      notificationService: sl(),
    ),
  );
  sl.registerFactory<DashboardCubit>(
    () => DashboardCubit(
      planRepository: sl(),
      userRepository: sl(),
      mealRepository: sl(),
      workoutRepository: sl(),
      waterRepository: sl(),
      weightRepository: sl(),
      reminderRepository: sl(),
    ),
  );
  sl.registerFactory<CalendarCubit>(() => CalendarCubit(planRepository: sl()));
  sl.registerFactory<DailyPlanCubit>(
    () => DailyPlanCubit(
      planRepository: sl(),
      dailyTaskRepository: sl(),
      mealRepository: sl(),
      workoutRepository: sl(),
      waterRepository: sl(),
      userRepository: sl(),
    ),
  );
  sl.registerFactory<MealCubit>(
    () => MealCubit(mealRepository: sl(), planRepository: sl()),
  );
  sl.registerFactory<MealDetailCubit>(
    () => MealDetailCubit(mealRepository: sl()),
  );
  sl.registerFactory<WeeklyIngredientsCubit>(
    () => WeeklyIngredientsCubit(mealRepository: sl(), planRepository: sl()),
  );
  sl.registerFactory<WorkoutCubit>(
    () => WorkoutCubit(workoutRepository: sl(), planRepository: sl()),
  );
  sl.registerFactory<WaterCubit>(
    () => WaterCubit(
      waterRepository: sl(),
      userRepository: sl(),
      planRepository: sl(),
    ),
  );
  sl.registerFactory<WeightCubit>(
    () => WeightCubit(weightRepository: sl(), userRepository: sl()),
  );
  sl.registerFactory<MeasurementCubit>(
    () => MeasurementCubit(measurementRepository: sl()),
  );
  sl.registerFactory<ProgressCubit>(
    () => ProgressCubit(
      planRepository: sl(),
      weightRepository: sl(),
      userRepository: sl(),
    ),
  );
  sl.registerFactory<ReminderCubit>(
    () => ReminderCubit(reminderRepository: sl(), notificationService: sl()),
  );
  sl.registerFactory<SettingsCubit>(
    () => SettingsCubit(
      userRepository: sl(),
      settingsRepository: sl(),
      appDatabase: sl(),
      exportService: sl(),
      seedService: sl(),
      notificationService: sl(),
      reminderRepository: sl(),
    ),
  );
}
