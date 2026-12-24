import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/scan_result_entity.dart';

/// Local persistence contract for QR & barcode scan history.
abstract interface class QrScanHistoryDatasource {
  Future<List<ScanResultEntity>> readAll();

  Future<void> save(ScanResultEntity result);

  Future<void> toggleFavorite(String scanId);

  Future<void> deleteById(String scanId);

  Future<void> clearAll();
}

/// Real [SharedPreferences]-backed local JSON store for scan history.
///
/// Reuses the existing `sharedPreferencesProvider` so no Drift schema bump
/// or `build_runner` regeneration is needed during Phase 12.1.
class SharedPrefsQrScanHistoryDatasource implements QrScanHistoryDatasource {
  const SharedPrefsQrScanHistoryDatasource(this._prefs);

  static const String storageKey = 'techhub_qr_scan_history_v1';
  static const int maxRecords = 200;

  final SharedPreferences _prefs;

  @override
  Future<List<ScanResultEntity>> readAll() async {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => ScanResultEntity.fromJson(Map<String, dynamic>.from(e)))
          .where((e) => e.id.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> save(ScanResultEntity result) async {
    final current = await readAll();
    final next = <ScanResultEntity>[
      result,
      ...current.where((e) => e.id != result.id),
    ].take(maxRecords).toList(growable: false);
    await _persist(next);
  }

  @override
  Future<void> toggleFavorite(String scanId) async {
    final current = await readAll();
    final next = current
        .map((e) => e.id == scanId ? e.copyWith(isFavorite: !e.isFavorite) : e)
        .toList(growable: false);
    await _persist(next);
  }

  @override
  Future<void> deleteById(String scanId) async {
    final current = await readAll();
    final next = current.where((e) => e.id != scanId).toList(growable: false);
    await _persist(next);
  }

  @override
  Future<void> clearAll() async {
    await _prefs.remove(storageKey);
  }

  Future<void> _persist(List<ScanResultEntity> entries) {
    final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
    return _prefs.setString(storageKey, encoded);
  }
}
