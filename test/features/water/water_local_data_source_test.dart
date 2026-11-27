import 'package:challenge_app/core/database/daos/day_dao.dart';
import 'package:challenge_app/core/entities/day.dart';
import 'package:challenge_app/core/entities/day_status.dart';
import 'package:challenge_app/features/water/data/datasources/water_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/in_memory_app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('logging water entries accumulates the daily total', () async {
    final db = createInMemoryAppDatabase();
    final dayDao = DayDao(db);
    final waterDataSource = WaterLocalDataSource(db);

    await dayDao.insertAll([
      const Day(
        id: 0,
        dayNumber: 1,
        date: '2026-01-01',
        status: DayStatus.today,
        completionPercentage: 0,
      ),
    ]);
    final day = (await dayDao.getAll()).single;

    expect(await waterDataSource.getTotalForDay(day.id), 0);

    await waterDataSource.addEntry(dayId: day.id, amountMl: 250);
    await waterDataSource.addEntry(dayId: day.id, amountMl: 500);
    await waterDataSource.addEntry(dayId: day.id, amountMl: 750);

    expect(await waterDataSource.getTotalForDay(day.id), 1500);
    expect((await waterDataSource.getEntriesForDay(day.id)).length, 3);

    await db.close();
  });

  test('deleting an entry reduces the daily total', () async {
    final db = createInMemoryAppDatabase();
    final dayDao = DayDao(db);
    final waterDataSource = WaterLocalDataSource(db);

    await dayDao.insertAll([
      const Day(
        id: 0,
        dayNumber: 1,
        date: '2026-01-01',
        status: DayStatus.today,
        completionPercentage: 0,
      ),
    ]);
    final day = (await dayDao.getAll()).single;

    final id = await waterDataSource.addEntry(dayId: day.id, amountMl: 500);
    expect(await waterDataSource.getTotalForDay(day.id), 500);

    await waterDataSource.deleteEntry(id);
    expect(await waterDataSource.getTotalForDay(day.id), 0);

    await db.close();
  });
}
