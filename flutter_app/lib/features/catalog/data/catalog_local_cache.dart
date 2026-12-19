import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';

/// Immutable snapshot of a real [CatalogBootstrap] previously fetched from the backend.
@immutable
class CachedCatalogBootstrap {
  const CachedCatalogBootstrap({
    required this.bootstrap,
    required this.cachedAt,
  });

  final CatalogBootstrap bootstrap;
  final DateTime cachedAt;
}

/// Lightweight persistence cache for real backend catalog bootstrap responses.
///
/// Only stores real server responses (`CatalogBootstrapDto`) so offline or
/// cold-starting launches can show previously fetched tools while refreshing.
/// Never synthesizes or returns fake catalog entries.
class CatalogLocalCache {
  CatalogLocalCache(this._prefs);

  static const String storageKey = 'techhub_catalog_bootstrap_cache_v1';

  final SharedPreferences _prefs;

  CachedCatalogBootstrap? readBootstrap() {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final payload = decoded['bootstrap'];
      if (payload is! Map<String, dynamic>) {
        return null;
      }
      final cachedAtRaw = decoded['cached_at'] as String?;
      final cachedAt =
          DateTime.tryParse(cachedAtRaw ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final dto = CatalogBootstrapDto.fromJson(payload);
      return CachedCatalogBootstrap(
        bootstrap: CatalogBootstrap.fromDto(dto),
        cachedAt: cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBootstrap(CatalogBootstrapDto dto) async {
    final envelope = <String, dynamic>{
      'cached_at': DateTime.now().toUtc().toIso8601String(),
      'bootstrap': dto.toJson(),
    };
    await _prefs.setString(storageKey, jsonEncode(envelope));
  }

  Future<void> clear() => _prefs.remove(storageKey);
}

/// Safe optional provider for [CatalogLocalCache]; returns `null` when
/// [sharedPreferencesProvider] is not initialized/overridden in unit tests.
final catalogLocalCacheProvider = Provider<CatalogLocalCache?>((ref) {
  try {
    final prefs = ref.watch(sharedPreferencesProvider);
    return CatalogLocalCache(prefs);
  } catch (_) {
    return null;
  }
});
