import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../app_database.dart';
import '../tables/app_settings_table.dart';

/// Data access for the generic `app_settings` key/value table.
class SettingsDao {
  SettingsDao(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<String?> getValue(String key) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppSettingsTable.tableName,
      where: '${AppSettingsTable.colKey} = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    debugPrint('the row value is ----- ${rows.first}');
    return rows.first[AppSettingsTable.colValue] as String?;
  }

  Future<Map<String, String>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query(AppSettingsTable.tableName);
    return {
      for (final row in rows)
        row[AppSettingsTable.colKey] as String:
            row[AppSettingsTable.colValue] as String,
    };
  }

  Future<void> setValue(String key, String value) async {
    final db = await _appDatabase.database;
    await db.insert(AppSettingsTable.tableName, {
      AppSettingsTable.colKey: key,
      AppSettingsTable.colValue: value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
