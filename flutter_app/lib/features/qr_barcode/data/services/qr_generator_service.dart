import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_customization_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_barcode_error_code.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_customization_enums.dart';

/// Offline QR raster rendering contract and implementation backed by
/// `package:qr_flutter` (PNG) and `package:image` (JPEG compositing).
abstract interface class QrGeneratorService {
  Future<Uint8List> renderToPngBytes({
    required String payload,
    QrCustomizationEntity customization = const QrCustomizationEntity(),
  });

  Future<Uint8List> renderToBytes({
    required String payload,
    QrCustomizationEntity customization = const QrCustomizationEntity(),
  });
}

class DefaultQrGeneratorService implements QrGeneratorService {
  const DefaultQrGeneratorService();

  @override
  Future<Uint8List> renderToBytes({
    required String payload,
    QrCustomizationEntity customization = const QrCustomizationEntity(),
  }) async {
    if (customization.exportFormat == QrExportFormat.jpeg) {
      // Render PNG with alpha composited onto a solid background, then encode JPEG in isolate.
      final solidConfig = customization.copyWith(
        transparentBackground: false,
        exportFormat: QrExportFormat.png,
      );
      final pngBytes = await renderToPngBytes(
        payload: payload,
        customization: solidConfig,
      );
      final argb = customization.backgroundColor.toARGB32();
      final bgR = (argb >> 16) & 0xFF;
      final bgG = (argb >> 8) & 0xFF;
      final bgB = argb & 0xFF;
      return Isolate.run(
        () => _convertPngToJpeg(pngBytes, bgR, bgG, bgB, 95),
      );
    }

    return renderToPngBytes(payload: payload, customization: customization);
  }

  @override
  Future<Uint8List> renderToPngBytes({
    required String payload,
    QrCustomizationEntity customization = const QrCustomizationEntity(),
  }) async {
    final trimmed = payload.trim();
    if (trimmed.isEmpty) {
      throw const QrBarcodeException(
        code: QrBarcodeErrorCode.emptyInput,
        userMessage: 'QR payload cannot be empty.',
      );
    }

    try {
      final dim = customization.outputDimensionPx.toDouble();
      final pad = customization.marginPx.toDouble().clamp(0.0, dim * 0.22);
      final innerSize = (dim - pad * 2).clamp(48.0, dim);

      ui.Image? logoImage;
      final logoPath = customization.logoPath?.trim();
      final logoRatio = customization.logoSizeRatio.clamp(
        QrCustomizationEntity.minLogoSizeRatio,
        QrCustomizationEntity.maxLogoSizeRatio,
      );
      if (logoPath != null && logoPath.isNotEmpty) {
        final logoFile = File(logoPath);
        if (await logoFile.exists()) {
          final logoBytes = await logoFile.readAsBytes();
          final codec = await ui.instantiateImageCodec(
            logoBytes,
            targetWidth: (innerSize * logoRatio * 1.4).round().clamp(24, 512),
          );
          final frame = await codec.getNextFrame();
          logoImage = frame.image;
        }
      }

      final painter = QrPainter(
        data: trimmed,
        version: QrVersions.auto,
        errorCorrectionLevel:
            customization.effectiveErrorCorrection.qrFlutterLevel,
        gapless: true,
        eyeStyle: QrEyeStyle(
          eyeShape: customization.eyeShape.shape,
          color: customization.effectiveEyeColor,
        ),
        dataModuleStyle: QrDataModuleStyle(
          dataModuleShape: customization.patternStyle.shape,
          color: customization.foregroundColor,
        ),
      );

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, dim, dim));
      final useTransparent = customization.transparentBackground;

      if (!useTransparent) {
        canvas.drawRect(
          Rect.fromLTWH(0, 0, dim, dim),
          Paint()..color = customization.backgroundColor,
        );
      }

      canvas.save();
      canvas.translate(pad, pad);
      painter.paint(canvas, Size(innerSize, innerSize));
      canvas.restore();

      if (logoImage != null) {
        final logoTarget = innerSize * logoRatio;
        final bgPad = customization.logoBackgroundPadding
            ? logoTarget * 0.16
            : 0.0;
        final center = Offset(dim / 2, dim / 2);

        if (customization.logoBackgroundPadding) {
          final bgRect = Rect.fromCenter(
            center: center,
            width: logoTarget + bgPad * 2,
            height: logoTarget + bgPad * 2,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(bgRect, Radius.circular(bgPad * 0.8 + 4)),
            Paint()
              ..color = useTransparent
                  ? const Color(0xFFFFFFFF)
                  : customization.backgroundColor,
          );
        }

        final srcRect = Rect.fromLTWH(
          0,
          0,
          logoImage.width.toDouble(),
          logoImage.height.toDouble(),
        );
        final dstRect = Rect.fromCenter(
          center: center,
          width: logoTarget,
          height: logoTarget,
        );
        canvas.drawImageRect(
          logoImage,
          srcRect,
          dstRect,
          Paint()..filterQuality = FilterQuality.medium,
        );
        logoImage.dispose();
      }

      final picture = recorder.endRecording();
      final image = await picture.toImage(dim.round(), dim.round());
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) {
        throw const QrBarcodeException(
          code: QrBarcodeErrorCode.exportFailed,
          userMessage: 'Unable to encode QR code image.',
        );
      }
      return byteData.buffer.asUint8List();
    } catch (error) {
      if (error is QrBarcodeException) rethrow;
      throw QrBarcodeException(
        code: QrBarcodeErrorCode.exportFailed,
        userMessage: 'Unable to render QR code image.',
        technicalDetail: error.toString(),
      );
    }
  }
}

Uint8List _convertPngToJpeg(
  Uint8List pngBytes,
  int bgR,
  int bgG,
  int bgB,
  int quality,
) {
  final decoded = img.decodePng(pngBytes);
  if (decoded == null) {
    throw const QrBarcodeException(
      code: QrBarcodeErrorCode.exportFailed,
      userMessage: 'Unable to decode rendered QR code for JPEG export.',
    );
  }
  final flattened = img.Image(width: decoded.width, height: decoded.height);
  img.fill(flattened, color: img.ColorRgb8(bgR, bgG, bgB));
  img.compositeImage(flattened, decoded);
  return Uint8List.fromList(img.encodeJpg(flattened, quality: quality));
}
