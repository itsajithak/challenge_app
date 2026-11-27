import '../../domain/entities/weight_entry.dart';
import '../../domain/repositories/weight_repository.dart';
import '../datasources/weight_local_data_source.dart';

class WeightRepositoryImpl implements WeightRepository {
  WeightRepositoryImpl(this._dataSource);

  final WeightLocalDataSource _dataSource;

  @override
  Future<void> addEntry({
    required double weight,
    int? dayId,
    String? loggedAt,
  }) => _dataSource.addEntry(weight: weight, dayId: dayId, loggedAt: loggedAt);

  @override
  Future<void> deleteEntry(int id) => _dataSource.deleteEntry(id);

  @override
  Future<List<WeightEntry>> getAll() => _dataSource.getAll();

  @override
  Future<WeightEntry?> getLatest() => _dataSource.getLatest();

  @override
  Future<WeightEntry?> getForDay(int dayId) => _dataSource.getForDay(dayId);
}
