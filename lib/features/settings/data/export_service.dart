import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/tables/body_measurements_table.dart';
import '../../../core/database/tables/daily_completion_table.dart';
import '../../../core/database/tables/days_table.dart';
import '../../../core/database/tables/users_table.dart';
import '../../../core/database/tables/water_entries_table.dart';
import '../../../core/database/tables/weight_entries_table.dart';

/// Dumps every user-entered table to a single JSON file and hands it to
/// the OS share sheet. Fully offline — the file only ever touches the
/// device's own filesystem until the user chooses where to send it.
class ExportService {
  ExportService(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<File> buildExportFile() async {
    final db = await _appDatabase.database;

    final data = <String, Object?>{
      'exportedAt': DateTime.now().toIso8601String(),
      'users': await db.query(UsersTable.tableName),
      'days': await db.query(DaysTable.tableName),
      'weightEntries': await db.query(WeightEntriesTable.tableName),
      'bodyMeasurements': await db.query(BodyMeasurementsTable.tableName),
      'waterEntries': await db.query(WaterEntriesTable.tableName),
      'dailyCompletion': await db.query(DailyCompletionTable.tableName),
    };

    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/100_days_fat_loss_export_${DateTime.now().millisecondsSinceEpoch}.json',
    );
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
    return file;
  }

  Future<void> exportAndShare() async {
    final file = await buildExportFile();
    await Share.shareXFiles(
      [XFile(file.path)],
      text: '100 Days Fat Loss — data export',
    );
  }
}
