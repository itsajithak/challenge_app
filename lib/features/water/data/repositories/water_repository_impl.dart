import '../../domain/entities/water_entry.dart';
import '../../domain/repositories/water_repository.dart';
import '../datasources/water_local_data_source.dart';

class WaterRepositoryImpl implements WaterRepository {
  WaterRepositoryImpl(this._dataSource);

  final WaterLocalDataSource _dataSource;

  @override
  Future<void> addEntry({required int dayId, required int amountMl}) =>
      _dataSource.addEntry(dayId: dayId, amountMl: amountMl);

  @override
  Future<void> deleteEntry(int id) => _dataSource.deleteEntry(id);

  @override
  Future<List<WaterEntry>> getEntriesForDay(int dayId) =>
      _dataSource.getEntriesForDay(dayId);

  @override
  Future<int> getTotalForDay(int dayId) => _dataSource.getTotalForDay(dayId);

  @override
  Future<Map<int, int>> getTotalsForDays(List<int> dayIds) =>
      _dataSource.getTotalsForDays(dayIds);
}
