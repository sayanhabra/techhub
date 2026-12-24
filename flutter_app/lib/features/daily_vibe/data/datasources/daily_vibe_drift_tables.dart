import 'package:drift/drift.dart';

/// Prepared Drift v6 table definitions for DailyVibe offline storage.
///
/// NOTE: These tables are NOT yet attached to `AppDatabase` (`schemaVersion => 5`)
/// because `app_database.g.dart` requires running `build_runner`, which is
/// intentionally skipped during Phase 13.1. Attach all 5 tables in
/// `app_database.dart` (`schemaVersion => 6`) and regenerate before switching
/// `dailyVibeLocalDatasourceProvider` from SharedPreferences to Drift.

@TableIndex(
  name: 'idx_dv_cached_quotes_lang_cat',
  columns: {#language, #categorySlug, #publishedAt},
)
class DailyVibeCachedQuotes extends Table {
  TextColumn get id => text()();
  TextColumn get quoteText => text()();
  TextColumn get language => text()();
  TextColumn get categorySlug => text()();
  TextColumn get categoryName => text()();
  TextColumn get tone => text()();
  TextColumn get authorName => text().nullable()();
  TextColumn get sourceType => text().withDefault(const Constant('seed'))();
  TextColumn get publicationStatus =>
      text().withDefault(const Constant('published'))();
  DateTimeColumn get publishedAt => dateTime().nullable()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class DailyVibeFavorites extends Table {
  TextColumn get quoteId => text()();
  TextColumn get quoteJson => text()();
  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {quoteId};
}

@TableIndex(name: 'idx_dv_recent_viewed_at', columns: {#viewedAt})
class DailyVibeRecentQuotes extends Table {
  TextColumn get quoteId => text()();
  TextColumn get quoteJson => text()();
  DateTimeColumn get viewedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {quoteId};
}

class DailyVibeDesignDrafts extends Table {
  TextColumn get id => text()();
  TextColumn get quoteId => text().nullable()();
  TextColumn get designJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class DailyVibePreferencesTable extends Table {
  TextColumn get scopeKey => text().withDefault(const Constant('local'))();
  TextColumn get preferredLanguage =>
      text().withDefault(const Constant('en'))();
  TextColumn get selectedCategoriesJson =>
      text().withDefault(const Constant('[]'))();
  BoolColumn get dailyNotificationEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get notificationHour => integer().withDefault(const Constant(8))();
  IntColumn get notificationMinute =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {scopeKey};
}
