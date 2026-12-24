import 'dart:typed_data';

import 'package:techhub_app/features/qr_barcode/data/datasources/qr_scan_history_datasource.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_validator_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_content_encoder_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_export_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_generator_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_payload_classifier.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/barcode_content_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_content_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_customization_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/scan_result_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/barcode_format.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_barcode_error_code.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';
import 'package:techhub_app/features/qr_barcode/domain/repositories/qr_barcode_repository.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';

/// Concrete implementation of [QrBarcodeRepository] coordinating all shared services.
class QrBarcodeRepositoryImpl implements QrBarcodeRepository {
  const QrBarcodeRepositoryImpl({
    required QrContentEncoderService encoderService,
    required BarcodeValidatorService barcodeValidator,
    required QrGeneratorService qrGenerator,
    required QrExportService exportService,
    required QrScanHistoryDatasource scanHistoryDatasource,
  }) : _encoderService = encoderService,
       _barcodeValidator = barcodeValidator,
       _qrGenerator = qrGenerator,
       _exportService = exportService,
       _scanHistoryDatasource = scanHistoryDatasource;

  final QrContentEncoderService _encoderService;
  final BarcodeValidatorService _barcodeValidator;
  final QrGeneratorService _qrGenerator;
  final QrExportService _exportService;
  final QrScanHistoryDatasource _scanHistoryDatasource;

  @override
  QrBarcodeException? validateQrRequest(QrEncodeRequest request) {
    return _encoderService.validate(request);
  }

  @override
  Future<QrContentEntity> encodeQrContent(QrEncodeRequest request) {
    return _encoderService.encode(request);
  }

  @override
  QrBarcodeException? validateBarcodeValue({
    required BarcodeFormatType format,
    required String value,
  }) {
    return _barcodeValidator.validate(format: format, value: value);
  }

  @override
  BarcodeContentEntity buildBarcodeEntity({
    required BarcodeFormatType format,
    required String value,
    String? title,
  }) {
    return _barcodeValidator.buildEntity(
      format: format,
      value: value,
      title: title,
    );
  }

  @override
  Future<Uint8List> renderQrPngBytes({
    required String payload,
    QrCustomizationEntity customization = const QrCustomizationEntity(),
  }) {
    return _qrGenerator.renderToPngBytes(
      payload: payload,
      customization: customization,
    );
  }

  @override
  Future<Uint8List> renderQrBytes({
    required String payload,
    QrCustomizationEntity customization = const QrCustomizationEntity(),
  }) {
    return _qrGenerator.renderToBytes(
      payload: payload,
      customization: customization,
    );
  }

  @override
  Future<ImageSaveResult> saveQrToGallery({
    required Uint8List pngBytes,
    required String suggestedFileName,
  }) {
    return _exportService.savePngToGallery(
      pngBytes: pngBytes,
      suggestedFileName: suggestedFileName,
    );
  }

  @override
  Future<ImageSaveResult> saveQrFileToGallery({
    required Uint8List bytes,
    required String suggestedFileName,
    required String extension,
  }) {
    return _exportService.saveImageToGallery(
      bytes: bytes,
      suggestedFileName: suggestedFileName,
      extension: extension,
    );
  }

  @override
  Future<ImageShareResult> shareQrImage({
    required Uint8List pngBytes,
    required String suggestedFileName,
    String? text,
  }) {
    return _exportService.sharePng(
      pngBytes: pngBytes,
      suggestedFileName: suggestedFileName,
      text: text,
    );
  }

  @override
  Future<ImageShareResult> shareQrFile({
    required Uint8List bytes,
    required String suggestedFileName,
    required String extension,
    String? text,
  }) {
    return _exportService.shareImage(
      bytes: bytes,
      suggestedFileName: suggestedFileName,
      extension: extension,
      text: text,
    );
  }

  @override
  QrContentType classifyScannedPayload(String rawValue) {
    return QrPayloadClassifier.classify(rawValue);
  }

  @override
  Future<List<ScanResultEntity>> getScanHistory() {
    return _scanHistoryDatasource.readAll();
  }

  @override
  Future<void> saveScanResult(ScanResultEntity result) {
    return _scanHistoryDatasource.save(result);
  }

  @override
  Future<void> toggleScanFavorite(String scanId) {
    return _scanHistoryDatasource.toggleFavorite(scanId);
  }

  @override
  Future<void> deleteScanResult(String scanId) {
    return _scanHistoryDatasource.deleteById(scanId);
  }

  @override
  Future<void> clearScanHistory() {
    return _scanHistoryDatasource.clearAll();
  }
}
