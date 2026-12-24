import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/qr_barcode/data/datasources/qr_scan_history_datasource.dart';
import 'package:techhub_app/features/qr_barcode/data/repositories/qr_barcode_repository_impl.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_generator_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_validator_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_barcode_scanner_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_content_encoder_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_export_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_generator_service.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/scan_result_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/repositories/qr_barcode_repository.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';

// ---------------------------------------------------------------------------
// Core QR & Barcode service DI providers
// ---------------------------------------------------------------------------

final qrContentEncoderServiceProvider = Provider<QrContentEncoderService>((
  ref,
) {
  return QrContentEncoderService(
    upiExecutor: ref.watch(upiQrExecutorProvider),
    wifiExecutor: ref.watch(wifiQrExecutorProvider),
  );
});

final barcodeValidatorServiceProvider = Provider<BarcodeValidatorService>((
  ref,
) {
  return const BarcodeValidatorService();
});

final qrGeneratorServiceProvider = Provider<QrGeneratorService>((ref) {
  return const DefaultQrGeneratorService();
});

final barcodeGeneratorServiceProvider = Provider<BarcodeGeneratorService>((
  ref,
) {
  return const DefaultBarcodeGeneratorService();
});

final qrBarcodeScannerServiceProvider = Provider<QrBarcodeScannerService>((
  ref,
) {
  final service = const UnavailableQrBarcodeScannerService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

final qrExportServiceProvider = Provider<QrExportService>((ref) {
  return QrExportService(
    imageExportService: ref.watch(imageExportServiceProvider),
  );
});

final qrScanHistoryDatasourceProvider = Provider<QrScanHistoryDatasource>((
  ref,
) {
  return SharedPrefsQrScanHistoryDatasource(
    ref.watch(sharedPreferencesProvider),
  );
});

final qrBarcodeRepositoryProvider = Provider<QrBarcodeRepository>((ref) {
  return QrBarcodeRepositoryImpl(
    encoderService: ref.watch(qrContentEncoderServiceProvider),
    barcodeValidator: ref.watch(barcodeValidatorServiceProvider),
    qrGenerator: ref.watch(qrGeneratorServiceProvider),
    exportService: ref.watch(qrExportServiceProvider),
    scanHistoryDatasource: ref.watch(qrScanHistoryDatasourceProvider),
  );
});

// ---------------------------------------------------------------------------
// Scan history reactive state controller
// ---------------------------------------------------------------------------

class QrScanHistoryController
    extends AsyncNotifier<List<ScanResultEntity>> {
  @override
  Future<List<ScanResultEntity>> build() {
    return ref.watch(qrBarcodeRepositoryProvider).getScanHistory();
  }

  Future<void> addScanResult(ScanResultEntity result) async {
    await ref.read(qrBarcodeRepositoryProvider).saveScanResult(result);
    if (ref.mounted) {
      state = AsyncData(
        await ref.read(qrBarcodeRepositoryProvider).getScanHistory(),
      );
    }
  }

  Future<void> toggleFavorite(String scanId) async {
    await ref.read(qrBarcodeRepositoryProvider).toggleScanFavorite(scanId);
    if (ref.mounted) {
      state = AsyncData(
        await ref.read(qrBarcodeRepositoryProvider).getScanHistory(),
      );
    }
  }

  Future<void> deleteById(String scanId) async {
    await ref.read(qrBarcodeRepositoryProvider).deleteScanResult(scanId);
    if (ref.mounted) {
      state = AsyncData(
        await ref.read(qrBarcodeRepositoryProvider).getScanHistory(),
      );
    }
  }

  Future<void> clearAll() async {
    await ref.read(qrBarcodeRepositoryProvider).clearScanHistory();
    if (ref.mounted) {
      state = const AsyncData([]);
    }
  }
}

final qrScanHistoryControllerProvider =
    AsyncNotifierProvider<QrScanHistoryController, List<ScanResultEntity>>(
      QrScanHistoryController.new,
    );
