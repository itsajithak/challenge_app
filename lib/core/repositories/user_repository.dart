import '../database/daos/user_dao.dart';
import '../entities/user_profile.dart';

/// Wraps the single-row `users` profile. Used by onboarding, settings,
/// dashboard and progress.
class UserRepository {
  UserRepository(this._userDao);

  final UserDao _userDao;

  Future<UserProfile?> getUser() => _userDao.getUser();

  Future<UserProfile> createUser({
    required String name,
    String? gender,
    int? age,
    double? heightCm,
    required double startingWeight,
    double? targetWeight,
    required int dailyCalorieTarget,
    required int waterTargetMl,
    required String workoutIntensity,
    required String skippingIntensity,
    required String startDate,
  }) async {
    final now = DateTime.now().toIso8601String();
    final draft = UserProfile(
      id: 0,
      name: name,
      gender: gender,
      age: age,
      heightCm: heightCm,
      startingWeight: startingWeight,
      targetWeight: targetWeight,
      dailyCalorieTarget: dailyCalorieTarget,
      waterTargetMl: waterTargetMl,
      workoutIntensity: workoutIntensity,
      skippingIntensity: skippingIntensity,
      startDate: startDate,
      createdAt: now,
    );
    final id = await _userDao.insertUser(draft);
    return UserProfile(
      id: id,
      name: draft.name,
      gender: draft.gender,
      age: draft.age,
      heightCm: draft.heightCm,
      startingWeight: draft.startingWeight,
      targetWeight: draft.targetWeight,
      dailyCalorieTarget: draft.dailyCalorieTarget,
      waterTargetMl: draft.waterTargetMl,
      workoutIntensity: draft.workoutIntensity,
      skippingIntensity: draft.skippingIntensity,
      startDate: draft.startDate,
      createdAt: draft.createdAt,
    );
  }

  Future<void> updateUser(UserProfile user) => _userDao.updateUser(user);
}
