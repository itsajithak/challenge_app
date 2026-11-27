import 'package:sqflite/sqflite.dart';

typedef MigrationStep = Future<void> Function(Database db);

/// Ordered migrations keyed by the schema version they upgrade *to*.
///
/// Add new entries here whenever the schema changes. Never remove or
/// rewrite an existing entry, and never DROP a table or column that may
/// hold user data — only ADD.
final Map<int, MigrationStep> migrations = <int, MigrationStep>{
  // 2: (db) async {
  //   await db.execute('ALTER TABLE users ADD COLUMN notes TEXT');
  // },
};

Future<void> runMigrations(Database db, int oldVersion, int newVersion) async {
  for (var version = oldVersion + 1; version <= newVersion; version++) {
    final step = migrations[version];
    if (step != null) {
      await step(db);
    }
  }
}
