import 'package:challenge_app/core/database/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A fresh, isolated in-memory [AppDatabase] for tests. Each call opens a
/// brand new SQLite database (no file on disk), so tests never interfere
/// with each other or with a real device database.
AppDatabase createInMemoryAppDatabase() {
  sqfliteFfiInit();
  return AppDatabase(
    databaseFactory: databaseFactoryFfi,
    overridePath: inMemoryDatabasePath,
  );
}
