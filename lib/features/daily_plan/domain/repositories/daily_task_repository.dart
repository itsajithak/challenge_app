import '../entities/daily_task.dart';

abstract class DailyTaskRepository {
  Future<List<DailyTask>> getForDay(int dayId);

  Future<void> setCompleted(int taskId, bool completed);
}
