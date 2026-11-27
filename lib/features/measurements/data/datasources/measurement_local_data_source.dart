import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/body_measurements_table.dart';
import '../../domain/entities/body_measurement.dart';

class MeasurementLocalDataSource {
  MeasurementLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<int> addEntry({
    double? waist,
    double? chest,
    double? hip,
    double? neck,
    double? arm,
    double? thigh,
    int? dayId,
  }) async {
    final db = await _appDatabase.database;
    return db.insert(BodyMeasurementsTable.tableName, {
      BodyMeasurementsTable.colWaist: waist,
      BodyMeasurementsTable.colChest: chest,
      BodyMeasurementsTable.colHip: hip,
      BodyMeasurementsTable.colNeck: neck,
      BodyMeasurementsTable.colArm: arm,
      BodyMeasurementsTable.colThigh: thigh,
      BodyMeasurementsTable.colLoggedAt: DateTime.now().toIso8601String(),
      BodyMeasurementsTable.colDayId: dayId,
    });
  }

  Future<void> deleteEntry(int id) async {
    final db = await _appDatabase.database;
    await db.delete(
      BodyMeasurementsTable.tableName,
      where: '${BodyMeasurementsTable.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<BodyMeasurement>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      BodyMeasurementsTable.tableName,
      orderBy: '${BodyMeasurementsTable.colLoggedAt} ASC',
    );
    return rows.map(_fromMap).toList();
  }

  BodyMeasurement _fromMap(Map<String, Object?> map) => BodyMeasurement(
    id: map[BodyMeasurementsTable.colId] as int,
    waist: (map[BodyMeasurementsTable.colWaist] as num?)?.toDouble(),
    chest: (map[BodyMeasurementsTable.colChest] as num?)?.toDouble(),
    hip: (map[BodyMeasurementsTable.colHip] as num?)?.toDouble(),
    neck: (map[BodyMeasurementsTable.colNeck] as num?)?.toDouble(),
    arm: (map[BodyMeasurementsTable.colArm] as num?)?.toDouble(),
    thigh: (map[BodyMeasurementsTable.colThigh] as num?)?.toDouble(),
    loggedAt: map[BodyMeasurementsTable.colLoggedAt] as String,
    dayId: map[BodyMeasurementsTable.colDayId] as int?,
  );
}
