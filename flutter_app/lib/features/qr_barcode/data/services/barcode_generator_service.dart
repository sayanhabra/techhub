import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:barcode/barcode.dart' as bc;
import 'package:flutter/painting.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/barcode_content_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/barcode_format.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_barcode_error_code.dart';

/// Styling and output options for rendering 1D barcodes offline.
class BarcodeRenderOptions {
  const BarcodeRenderOptions({
    this.widthPx = 640,
    this.heightPx = 260,
    this.foregroundColor = const Color(0xFF000000),
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.drawText = true,
    this.marginPx = 24,
  });

  static const int minWidthPx = 240;
  static const int maxWidthPx = 2048;
  static const int minHeightPx = 100;
  static const int maxHeightPx = 1024;

  final int widthPx;
  final int heightPx;
  final Color foregroundColor;
  final Color backgroundColor;
  final bool drawText;
  final int marginPx;

  BarcodeRenderOptions copyWith({
    int? widthPx,
    int? heightPx,
    Color? foregroundColor,
    Color? backgroundColor,
    bool? drawText,
    int? marginPx,
  }) {
    return BarcodeRenderOptions(
      widthPx: (widthPx ?? this.widthPx).clamp(minWidthPx, maxWidthPx),
      heightPx: (heightPx ?? this.heightPx).clamp(minHeightPx, maxHeightPx),
      foregroundColor: foregroundColor ?? this.foregroundColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      drawText: drawText ?? this.drawText,
      marginPx: (marginPx ?? this.marginPx).clamp(0, 64),
    );
  }
}

/// Contract for rendering 1D barcode graphics offline (SVG & PNG).
abstract interface class BarcodeGeneratorService {
  bool get isRendererAvailable;

  Future<String> renderToSvg(
    BarcodeContentEntity content, {
    BarcodeRenderOptions options = const BarcodeRenderOptions(),
  });

  Future<Uint8List> renderToPngBytes(
    BarcodeContentEntity content, {
    int widthPx = 640,
    int heightPx = 240,
    BarcodeRenderOptions? options,
  });
}

/// Real offline 1D barcode renderer backed by `package:barcode` (`^2.2.9`).
class DefaultBarcodeGeneratorService implements BarcodeGeneratorService {
  const DefaultBarcodeGeneratorService();

  @override
  bool get isRendererAvailable => true;

  static bc.Barcode mapFormat(BarcodeFormatType format) {
    return switch (format) {
      BarcodeFormatType.code128 => bc.Barcode.code128(),
      BarcodeFormatType.code39 => bc.Barcode.code39(),
      BarcodeFormatType.ean13 => bc.Barcode.ean13(),
      BarcodeFormatType.ean8 => bc.Barcode.ean8(),
      BarcodeFormatType.upcA => bc.Barcode.upcA(),
      BarcodeFormatType.upcE => bc.Barcode.upcE(),
      BarcodeFormatType.itf => bc.Barcode.itf(),
      BarcodeFormatType.codabar => bc.Barcode.codabar(),
    };
  }

  @override
  Future<String> renderToSvg(
    BarcodeContentEntity content, {
    BarcodeRenderOptions options = const BarcodeRenderOptions(),
  }) async {
    try {
      final symbology = mapFormat(content.format);
      final rgb = options.foregroundColor.toARGB32() & 0x00FFFFFF;
      final fontH = (options.heightPx * 0.14).clamp(12.0, 32.0);
      return symbology.toSvg(
        content.value,
        width: options.widthPx.toDouble(),
        height: options.heightPx.toDouble(),
        drawText: options.drawText,
        fontHeight: fontH,
        textPadding: options.drawText ? 6 : 0,
        color: rgb,
      );
    } catch (error) {
      throw QrBarcodeException(
        code: QrBarcodeErrorCode.invalidBarcodeValue,
        userMessage: 'Unable to render ${content.format.label} barcode.',
        technicalDetail: error.toString(),
      );
    }
  }

  @override
  Future<Uint8List> renderToPngBytes(
    BarcodeContentEntity content, {
    int widthPx = 640,
    int heightPx = 240,
    BarcodeRenderOptions? options,
  }) async {
    final opts =
        options ?? BarcodeRenderOptions(widthPx: widthPx, heightPx: heightPx);
    try {
      final symbology = mapFormat(content.format);
      final totalW = opts.widthPx.toDouble();
      final totalH = opts.heightPx.toDouble();
      final pad = opts.marginPx.toDouble().clamp(0.0, totalW * 0.15);
      final innerW = (totalW - pad * 2).clamp(64.0, totalW);
      final innerH = (totalH - pad * 2).clamp(48.0, totalH);
      final fontH = (innerH * 0.16).clamp(12.0, 36.0);

      final elements = symbology.make(
        content.value,
        width: innerW,
        height: innerH,
        drawText: opts.drawText,
        fontHeight: fontH,
        textPadding: opts.drawText ? 6 : 0,
      );

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, totalW, totalH));

      // Solid background fill
      canvas.drawRect(
        Rect.fromLTWH(0, 0, totalW, totalH),
        Paint()..color = opts.backgroundColor,
      );

      final barPaint = Paint()..color = opts.foregroundColor;

      canvas.save();
      canvas.translate(pad, pad);
      for (final elem in elements) {
        if (elem is bc.BarcodeBar && elem.black) {
          canvas.drawRect(
            Rect.fromLTWH(elem.left, elem.top, elem.width, elem.height),
            barPaint,
          );
        } else if (elem is bc.BarcodeText && opts.drawText) {
          final align = switch (elem.align) {
            bc.BarcodeTextAlign.left => TextAlign.left,
            bc.BarcodeTextAlign.right => TextAlign.right,
            bc.BarcodeTextAlign.center => TextAlign.center,
          };
          final painter =
              TextPainter(
                text: TextSpan(
                  text: elem.text,
                  style: TextStyle(
                    color: opts.foregroundColor,
                    fontSize: (elem.height * 0.85).clamp(10.0, 34.0),
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                textAlign: align,
                textDirection: TextDirection.ltr,
              )..layout(
                minWidth: elem.width,
                maxWidth: elem.width.clamp(1.0, innerW),
              );
          painter.paint(canvas, Offset(elem.left, elem.top));
          painter.dispose();
        }
      }
      canvas.restore();

      final picture = recorder.endRecording();
      final image = await picture.toImage(totalW.round(), totalH.round());
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) {
        throw const QrBarcodeException(
          code: QrBarcodeErrorCode.exportFailed,
          userMessage: 'Unable to encode barcode image.',
        );
      }
      return byteData.buffer.asUint8List();
    } catch (error) {
      if (error is QrBarcodeException) rethrow;
      throw QrBarcodeException(
        code: QrBarcodeErrorCode.exportFailed,
        userMessage: 'Unable to render ${content.format.label} barcode image.',
        technicalDetail: error.toString(),
      );
    }
  }
}

/// Retained fallback implementation if a caller explicitly disables rendering.
class PendingBarcodeGeneratorService implements BarcodeGeneratorService {
  const PendingBarcodeGeneratorService();

  static const String _message = 'Barcode rendering is disabled.';

  @override
  bool get isRendererAvailable => false;

  @override
  Future<String> renderToSvg(
    BarcodeContentEntity content, {
    BarcodeRenderOptions options = const BarcodeRenderOptions(),
  }) async {
    throw const QrBarcodeException(
      code: QrBarcodeErrorCode.barcodeRendererUnavailable,
      userMessage: _message,
    );
  }

  @override
  Future<Uint8List> renderToPngBytes(
    BarcodeContentEntity content, {
    int widthPx = 640,
    int heightPx = 240,
    BarcodeRenderOptions? options,
  }) async {
    throw const QrBarcodeException(
      code: QrBarcodeErrorCode.barcodeRendererUnavailable,
      userMessage: _message,
    );
  }
}
