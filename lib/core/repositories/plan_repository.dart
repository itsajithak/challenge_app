import '../../features/meals/domain/repositories/meal_repository.dart';
import '../../features/water/domain/repositories/water_repository.dart';
import '../../features/weight/domain/repositories/weight_repository.dart';
import '../../features/workouts/domain/repositories/workout_repository.dart';
import '../database/daos/completion_dao.dart';
import '../database/daos/day_dao.dart';
import '../entities/day.dart';
import '../entities/day_status.dart';
import '../entities/day_summary.dart';
import '../entities/daily_completion.dart';
import '../entities/user_profile.dart';
import '../services/completion_calculator.dart';
import '../services/streak_calculator.dart';
import '../utils/date_utils.dart';
import 'settings_repository.dart';
import 'user_repository.dart';

/// Cross-feature orchestration for the 100-day plan: the day list, the
/// end-of-day evaluation pass, and streak/day-summary math. Individual
/// meal/workout/water logging still goes through their own feature
/// repositories — this class only reads them to score a day.
class PlanRepository {
  PlanRepository({
    required DayDao dayDao,
    required CompletionDao completionDao,
    required UserRepository userRepository,
    required SettingsRepository settingsRepository,
    required MealRepository mealRepository,
    required WorkoutRepository workoutRepository,
    required WaterRepository waterRepository,
    required WeightRepository weightRepository,
    StreakCalculator streakCalculator = const StreakCalculator(),
  }) : _dayDao = dayDao,
       _completionDao = completionDao,
       _userRepository = userRepository,
       _settingsRepository = settingsRepository,
       _mealRepository = mealRepository,
       _workoutRepository = workoutRepository,
       _waterRepository = waterRepository,
       _weightRepository = weightRepository,
       _streakCalculator = streakCalculator;

  final DayDao _dayDao;
  final CompletionDao _completionDao;
  final UserRepository _userRepository;
  final SettingsRepository _settingsRepository;
  final MealRepository _mealRepository;
  final WorkoutRepository _workoutRepository;
  final WaterRepository _waterRepository;
  final WeightRepository _weightRepository;
  final StreakCalculator _streakCalculator;

  Future<List<Day>> getAllDays() => _dayDao.getAll();

  Future<Day?> getDayByNumber(int dayNumber) => _dayDao.getByDayNumber(dayNumber);

  Future<Day?> getToday() => _dayDao.getByDate(AppDateUtils.todayDateOnly());

  Future<DailyCompletion?> getCompletionForDay(int dayId) =>
      _completionDao.getByDayId(dayId);

  Future<List<DailyCompletion>> getAllCompletions() => _completionDao.getAll();

  Future<StreakStats> getStreakStats() async {
    final days = await _dayDao.getAll();
    return _streakCalculator.calculate(days);
  }

  /// The end-of-day evaluation pass. Call on app start and app resume.
  /// Scores every day strictly before today that hasn't been finalized
  /// yet (handles multi-day gaps too), then promotes today's row from
  /// `future` to `today` if the calendar has just rolled over to it.
  Future<void> refreshAndEvaluate() async {
    final user = await _userRepository.getUser();
    if (user == null) return;

    final days = await _dayDao.getAll();
    final todayStr = AppDateUtils.todayDateOnly();
    final weights = await _settingsRepository.getCompletionWeights();
    final calculator = CompletionCalculator(weights: weights);

    for (final day in days) {
      final isPast = day.date.compareTo(todayStr) < 0;
      final isFinalized = day.status.countsAsCompleted ||
          day.status == DayStatus.partial ||
          day.status == DayStatus.missed;

      if (isPast && !isFinalized) {
        await _evaluateAndPersist(day, user, calculator);
      } else if (day.date == todayStr && day.status == DayStatus.future) {
        await _dayDao.updateStatusAndCompletion(
          dayId: day.id,
          status: DayStatus.today,
          completionPercentage: day.completionPercentage,
        );
      }
    }

    await _settingsRepository.setLastEvaluatedDate(todayStr);
  }

  /// Live, non-persisted completion for a day that's still in progress
  /// (typically "today") — used by the Dashboard's progress ring.
  Future<CompletionResult> computeLiveCompletion(int dayId) async {
    final user = await _userRepository.getUser();
    final weights = await _settingsRepository.getCompletionWeights();
    return _gather(dayId, user!, CompletionCalculator(weights: weights));
  }

  Future<DaySummary> getDaySummary(Day day) async {
    final user = await _userRepository.getUser();
    final (completed, total) = await _mealRepository.completionCounts(day.id);
    final workoutCompleted = await _workoutRepository.isCompleted(day.id);
    final waterMl = await _waterRepository.getTotalForDay(day.id);
    final calories = await _mealRepository.consumedCalories(day.id);
    final weightEntry = await _weightRepository.getForDay(day.id);

    // A finalized day's percentage comes from its stored evaluation; an
    // in-progress "today" has no evaluation yet, so compute it live —
    // matching what the Dashboard's progress ring shows.
    final persisted = await _completionDao.getByDayId(day.id);
    double overall;
    if (persisted != null) {
      overall = persisted.overallPercentage;
    } else if (user != null) {
      final weights = await _settingsRepository.getCompletionWeights();
      overall = (await _gather(
        day.id,
        user,
        CompletionCalculator(weights: weights),
      )).overallPercentage;
    } else {
      overall = day.completionPercentage;
    }

    return DaySummary(
      day: day,
      mealsCompleted: completed,
      mealsTotal: total,
      workoutCompleted: workoutCompleted,
      waterMl: waterMl,
      waterTargetMl: user?.waterTargetMl ?? 0,
      caloriesConsumed: calories,
      calorieTarget: user?.dailyCalorieTarget ?? 0,
      overallPercentage: overall,
      weight: weightEntry?.weight,
    );
  }

  Future<CompletionResult> _gather(
    int dayId,
    UserProfile user,
    CompletionCalculator calculator,
  ) async {
    final (completed, total) = await _mealRepository.completionCounts(dayId);
    final workoutCompleted = await _workoutRepository.isCompleted(dayId);
    final waterMl = await _waterRepository.getTotalForDay(dayId);
    final consumedCalories = await _mealRepository.consumedCalories(dayId);

    return calculator.calculate(
      mealsCompleted: completed,
      mealsTotal: total,
      workoutRequired: true,
      workoutCompleted: workoutCompleted,
      waterMl: waterMl,
      waterTargetMl: user.waterTargetMl,
      caloriesConsumed: consumedCalories,
      calorieTarget: user.dailyCalorieTarget,
    );
  }

  Future<void> _evaluateAndPersist(
    Day day,
    UserProfile user,
    CompletionCalculator calculator,
  ) async {
    final result = await _gather(day.id, user, calculator);

    await _completionDao.upsert(
      dayId: day.id,
      mealPercentage: result.mealPercentage,
      workoutPercentage: result.workoutPercentage,
      waterPercentage: result.waterPercentage,
      caloriePercentage: result.caloriePercentage,
      overallPercentage: result.overallPercentage,
      status: result.status,
      completedAt: DateTime.now().toIso8601String(),
    );

    await _dayDao.updateStatusAndCompletion(
      dayId: day.id,
      status: _toDayStatus(result.status),
      completionPercentage: result.overallPercentage,
    );
  }

  DayStatus _toDayStatus(CompletionStatus status) {
    switch (status) {
      case CompletionStatus.completed:
        return DayStatus.completed;
      case CompletionStatus.veryGood:
        return DayStatus.veryGood;
      case CompletionStatus.partial:
        return DayStatus.partial;
      case CompletionStatus.missed:
        return DayStatus.missed;
    }
  }
}
