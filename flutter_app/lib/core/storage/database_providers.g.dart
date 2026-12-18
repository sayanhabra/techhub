// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Opens the primary local Drift database, using an in-memory SQLite instance
/// under `flutter test` unless explicitly overridden with a file-backed DB.

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

/// Opens the primary local Drift database, using an in-memory SQLite instance
/// under `flutter test` unless explicitly overridden with a file-backed DB.

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  /// Opens the primary local Drift database, using an in-memory SQLite instance
  /// under `flutter test` unless explicitly overridden with a file-backed DB.
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'c14f5132adf60fd4a032388be321414e7ec04cd8';

@ProviderFor(legacyDataMigrator)
final legacyDataMigratorProvider = LegacyDataMigratorProvider._();

final class LegacyDataMigratorProvider
    extends
        $FunctionalProvider<
          LegacyDataMigrator,
          LegacyDataMigrator,
          LegacyDataMigrator
        >
    with $Provider<LegacyDataMigrator> {
  LegacyDataMigratorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'legacyDataMigratorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$legacyDataMigratorHash();

  @$internal
  @override
  $ProviderElement<LegacyDataMigrator> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LegacyDataMigrator create(Ref ref) {
    return legacyDataMigrator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LegacyDataMigrator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LegacyDataMigrator>(value),
    );
  }
}

String _$legacyDataMigratorHash() =>
    r'ee4880b04c2c341411776464af673e445a3769ab';
