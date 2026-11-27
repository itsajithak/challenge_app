import '../../domain/entities/daily_task.dart';
import '../../domain/repositories/daily_task_repository.dart';
import '../datasources/daily_task_local_data_source.dart';

class DailyTaskRepositoryImpl implements DailyTaskRepository {
  DailyTaskRepositoryImpl(this._dataSource);

  final DailyTaskLocalDataSource _dataSource;

  @override
  Future<List<DailyTask>> getForDay(int dayId) => _dataSource.getForDay(dayId);

  @override
  Future<void> setCompleted(int taskId, bool completed) =>
      _dataSource.setCompleted(taskId, completed);
}
