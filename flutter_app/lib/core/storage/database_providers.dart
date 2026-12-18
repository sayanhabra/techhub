import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import 'package:techhub_app/core/storage/legacy_data_migrator.dart';

part 'database_providers.g.dart';

/// Opens the primary local Drift database, using an in-memory SQLite instance
/// under `flutter test` unless explicitly overridden with a file-backed DB.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final isFlutterTest =
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
  final db = isFlutterTest
      ? AppDatabase.inMemory()
      : AppDatabase(driftDatabase(name: 'techhub_local'));

  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
LegacyDataMigrator legacyDataMigrator(Ref ref) {
  return LegacyDataMigrator(
    db: ref.watch(appDatabaseProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  );
}
