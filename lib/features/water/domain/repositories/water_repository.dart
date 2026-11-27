import '../entities/water_entry.dart';

abstract class WaterRepository {
  Future<void> addEntry({required int dayId, required int amountMl});

  Future<void> deleteEntry(int id);

  Future<List<WaterEntry>> getEntriesForDay(int dayId);

  Future<int> getTotalForDay(int dayId);

  Future<Map<int, int>> getTotalsForDays(List<int> dayIds);
}
