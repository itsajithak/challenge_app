import '../entities/weight_entry.dart';

abstract class WeightRepository {
  Future<void> addEntry({required double weight, int? dayId, String? loggedAt});

  Future<void> deleteEntry(int id);

  Future<List<WeightEntry>> getAll();

  Future<WeightEntry?> getLatest();

  Future<WeightEntry?> getForDay(int dayId);
}
