import '../entities/body_measurement.dart';

abstract class MeasurementRepository {
  Future<void> addEntry({
    double? waist,
    double? chest,
    double? hip,
    double? neck,
    double? arm,
    double? thigh,
    int? dayId,
  });

  Future<void> deleteEntry(int id);

  Future<List<BodyMeasurement>> getAll();
}
