import 'package:qr_flutter/qr_flutter.dart';

/// Error correction capacity options backed directly by `package:qr_flutter`.
enum QrErrorCorrectionOption {
  low('L (7%)', QrErrorCorrectLevel.L),
  medium('M (15%)', QrErrorCorrectLevel.M),
  quartile('Q (25%)', QrErrorCorrectLevel.Q),
  high('H (30%)', QrErrorCorrectLevel.H);

  const QrErrorCorrectionOption(this.label, this.qrFlutterLevel);

  final String label;
  final int qrFlutterLevel;

  static QrErrorCorrectionOption fromName(String? raw) {
    if (raw == null) return QrErrorCorrectionOption.medium;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return QrErrorCorrectionOption.medium;
  }
}

/// Data module pattern styles genuinely supported by `QrDataModuleShape`
/// in `package:qr_flutter` (`^4.1.0`).
enum QrPatternStyle {
  square('Square', QrDataModuleShape.square),
  circle('Circle', QrDataModuleShape.circle);

  const QrPatternStyle(this.label, this.shape);

  final String label;
  final QrDataModuleShape shape;

  static QrPatternStyle fromName(String? raw) {
    if (raw == null) return QrPatternStyle.square;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return QrPatternStyle.square;
  }
}

/// Finder eye shapes genuinely supported by `QrEyeShape` in `package:qr_flutter` (`^4.1.0`).
enum QrEyeShapeStyle {
  square('Square', QrEyeShape.square),
  circle('Circle', QrEyeShape.circle);

  const QrEyeShapeStyle(this.label, this.shape);

  final String label;
  final QrEyeShape shape;

  static QrEyeShapeStyle fromName(String? raw) {
    if (raw == null) return QrEyeShapeStyle.square;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return QrEyeShapeStyle.square;
  }
}

/// Export raster formats genuinely supported by TechHub+'s offline QR pipeline.
///
/// SVG export is omitted because `package:qr_flutter` only paints to a Canvas.
enum QrExportFormat {
  png('PNG', 'png', true),
  jpeg('JPEG', 'jpg', false);

  const QrExportFormat(this.label, this.extension, this.supportsTransparency);

  final String label;
  final String extension;
  final bool supportsTransparency;

  static QrExportFormat fromName(String? raw) {
    if (raw == null) return QrExportFormat.png;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return QrExportFormat.png;
  }
}
