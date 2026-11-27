import '../../entities/user_profile.dart';
import '../app_database.dart';
import '../tables/users_table.dart';

/// Data access for the single-row `users` table.
class UserDao {
  UserDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<UserProfile?> getUser() async {
    final db = await _appDatabase.database;
    final rows = await db.query(UsersTable.tableName, limit: 1);
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  Future<int> insertUser(UserProfile user) async {
    final db = await _appDatabase.database;
    return db.insert(UsersTable.tableName, _toMap(user));
  }

  Future<void> updateUser(UserProfile user) async {
    final db = await _appDatabase.database;
    await db.update(
      UsersTable.tableName,
      _toMap(user),
      where: '${UsersTable.colId} = ?',
      whereArgs: [user.id],
    );
  }

  Map<String, Object?> _toMap(UserProfile user) => {
    UsersTable.colName: user.name,
    UsersTable.colGender: user.gender,
    UsersTable.colAge: user.age,
    UsersTable.colHeightCm: user.heightCm,
    UsersTable.colStartingWeight: user.startingWeight,
    UsersTable.colTargetWeight: user.targetWeight,
    UsersTable.colDailyCalorieTarget: user.dailyCalorieTarget,
    UsersTable.colWaterTargetMl: user.waterTargetMl,
    UsersTable.colWorkoutIntensity: user.workoutIntensity,
    UsersTable.colSkippingIntensity: user.skippingIntensity,
    UsersTable.colStartDate: user.startDate,
    UsersTable.colCreatedAt: user.createdAt,
  };

  UserProfile _fromMap(Map<String, Object?> map) => UserProfile(
    id: map[UsersTable.colId] as int,
    name: map[UsersTable.colName] as String,
    gender: map[UsersTable.colGender] as String?,
    age: map[UsersTable.colAge] as int?,
    heightCm: (map[UsersTable.colHeightCm] as num?)?.toDouble(),
    startingWeight: (map[UsersTable.colStartingWeight] as num).toDouble(),
    targetWeight: (map[UsersTable.colTargetWeight] as num?)?.toDouble(),
    dailyCalorieTarget: map[UsersTable.colDailyCalorieTarget] as int,
    waterTargetMl: map[UsersTable.colWaterTargetMl] as int,
    workoutIntensity: map[UsersTable.colWorkoutIntensity] as String,
    skippingIntensity: map[UsersTable.colSkippingIntensity] as String,
    startDate: map[UsersTable.colStartDate] as String,
    createdAt: map[UsersTable.colCreatedAt] as String,
  );
}
