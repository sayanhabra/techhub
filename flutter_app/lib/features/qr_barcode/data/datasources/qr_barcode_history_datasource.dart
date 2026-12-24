import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/features/qr_barcode/data/datasources/qr_scan_history_datasource.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_barcode_history_item.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/scan_result_entity.dart';

/// Persistence contract for unified generated & scanned QR/Barcode history.
abstract interface class QrBarcodeHistoryDatasource {
  Future<List<QrBarcodeHistoryItem>> readAll();

  Future<void> save(QrBarcodeHistoryItem item);

  Future<void> toggleFavorite(String id);

  Future<void> deleteById(String id);

  Future<void> clearAll();
}

/// Reuses `sharedPreferencesProvider` with zero Drift schema changes and zero
/// image retention. Also imports legacy scan-only records seamlessly.
class SharedPrefsQrBarcodeHistoryDatasource
    implements QrBarcodeHistoryDatasource {
  const SharedPrefsQrBarcodeHistoryDatasource(this._prefs);

  static const String storageKey = 'techhub_qr_barcode_history_v1';
  static const int maxRecords = 250;

  final SharedPreferences _prefs;

  @override
  Future<List<QrBarcodeHistoryItem>> readAll() async {
    final items = <QrBarcodeHistoryItem>[];
    final seenIds = <String>{};

    final raw = _prefs.getString(storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final entry in decoded.whereType<Map>()) {
            final item = QrBarcodeHistoryItem.fromJson(
              Map<String, dynamic>.from(entry),
            );
            if (item.id.isNotEmpty && seenIds.add(item.id)) {
              items.add(item);
            }
          }
        }
      } catch (_) {
        // Guard against corrupt local preferences payload.
      }
    }

    // Merge legacy Phase 12.1 scan-only records if present.
    final legacyRaw = _prefs.getString(
      SharedPrefsQrScanHistoryDatasource.storageKey,
    );
    if (legacyRaw != null && legacyRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(legacyRaw);
        if (decoded is List) {
          for (final entry in decoded.whereType<Map>()) {
            final scan = ScanResultEntity.fromJson(
              Map<String, dynamic>.from(entry),
            );
            if (scan.id.isEmpty || !seenIds.add(scan.id)) continue;
            final fmtLower = scan.detectedFormat.toLowerCase();
            final isBarcode =
                fmtLower.contains('ean') ||
                fmtLower.contains('upc') ||
                fmtLower.contains('code') ||
                fmtLower.contains('itf') ||
                fmtLower.contains('codabar');
            items.add(
              QrBarcodeHistoryItem(
                id: scan.id,
                itemKind: QrBarcodeHistoryKind.scanned,
                isBarcode: isBarcode,
                contentType: scan.detectedContentType,
                content: scan.rawValue,
                detectedFormatLabel: scan.detectedFormat,
                createdAt: scan.scannedAt,
                isFavorite: scan.isFavorite,
              ),
            );
          }
        }
      } catch (_) {
        // Ignore unreadable legacy payloads safely.
      }
    }

    return List<QrBarcodeHistoryItem>.unmodifiable(items);
  }

  @override
  Future<void> save(QrBarcodeHistoryItem item) async {
    final current = await readAll();
    final next = <QrBarcodeHistoryItem>[
      item,
      ...current.where((e) => e.id != item.id),
    ].take(maxRecords).toList(growable: false);
    await _persist(next);
  }

  @override
  Future<void> toggleFavorite(String id) async {
    final current = await readAll();
    final next = current
        .map((e) => e.id == id ? e.copyWith(isFavorite: !e.isFavorite) : e)
        .toList(growable: false);
    await _persist(next);
  }

  @override
  Future<void> deleteById(String id) async {
    final current = await readAll();
    final next = current.where((e) => e.id != id).toList(growable: false);
    await _persist(next);
    // Also remove from legacy scan store if present so deleted items never reappear.
    await SharedPrefsQrScanHistoryDatasource(_prefs).deleteById(id);
  }

  @override
  Future<void> clearAll() async {
    await _prefs.remove(storageKey);
    await _prefs.remove(SharedPrefsQrScanHistoryDatasource.storageKey);
  }

  Future<void> _persist(List<QrBarcodeHistoryItem> items) {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    return _prefs.setString(storageKey, encoded);
  }
}
