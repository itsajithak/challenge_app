import '../../domain/entities/body_measurement.dart';
import '../../domain/repositories/measurement_repository.dart';
import '../datasources/measurement_local_data_source.dart';

class MeasurementRepositoryImpl implements MeasurementRepository {
  MeasurementRepositoryImpl(this._dataSource);

  final MeasurementLocalDataSource _dataSource;

  @override
  Future<void> addEntry({
    double? waist,
    double? chest,
    double? hip,
    double? neck,
    double? arm,
    double? thigh,
    int? dayId,
  }) => _dataSource.addEntry(
    waist: waist,
    chest: chest,
    hip: hip,
    neck: neck,
    arm: arm,
    thigh: thigh,
    dayId: dayId,
  );

  @override
  Future<void> deleteEntry(int id) => _dataSource.deleteEntry(id);

  @override
  Future<List<BodyMeasurement>> getAll() => _dataSource.getAll();
}
