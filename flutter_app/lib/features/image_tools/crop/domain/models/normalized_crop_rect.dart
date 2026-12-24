import 'package:flutter/foundation.dart';

/// Normalized crop rectangle (`0.0..1.0`) in the transformed (rotated + flipped)
/// image coordinate space.
@immutable
class NormalizedCropRect {
  const NormalizedCropRect({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  static const NormalizedCropRect full = NormalizedCropRect(
    left: 0,
    top: 0,
    right: 1,
    bottom: 1,
  );

  static const double minSpan = 0.05;

  final double left;
  final double top;
  final double right;
  final double bottom;

  double get width => right - left;
  double get height => bottom - top;

  bool get isValid =>
      left >= 0 &&
      top >= 0 &&
      right <= 1 &&
      bottom <= 1 &&
      right > left &&
      bottom > top &&
      width >= 0.01 &&
      height >= 0.01;

  bool get isFull =>
      left <= 0.001 && top <= 0.001 && right >= 0.999 && bottom >= 0.999;

  /// Computes a centered crop rect matching [targetRatio] (`targetW / targetH`)
  /// inside an image with dimensions `(imageWidth, imageHeight)`.
  factory NormalizedCropRect.centeredForAspectRatio({
    required double imageWidth,
    required double imageHeight,
    required double targetRatio,
  }) {
    if (imageWidth <= 0 || imageHeight <= 0 || targetRatio <= 0) {
      return full;
    }
    final imageRatio = imageWidth / imageHeight;
    if ((imageRatio - targetRatio).abs() < 0.001) {
      return full;
    }
    if (targetRatio > imageRatio) {
      // Wider than image: full width, centered vertical band.
      final normH = (imageRatio / targetRatio).clamp(minSpan, 1.0);
      final top = (1 - normH) / 2;
      return NormalizedCropRect(
        left: 0,
        top: top,
        right: 1,
        bottom: top + normH,
      );
    } else {
      // Taller than image: full height, centered horizontal band.
      final normW = (targetRatio / imageRatio).clamp(minSpan, 1.0);
      final left = (1 - normW) / 2;
      return NormalizedCropRect(
        left: left,
        top: 0,
        right: left + normW,
        bottom: 1,
      );
    }
  }

  /// Translates the rectangle while keeping its size clamped within `[0..1]`.
  NormalizedCropRect translate(double dx, double dy) {
    final w = width;
    final h = height;
    final nextLeft = (left + dx).clamp(0.0, 1.0 - w);
    final nextTop = (top + dy).clamp(0.0, 1.0 - h);
    return NormalizedCropRect(
      left: nextLeft,
      top: nextTop,
      right: nextLeft + w,
      bottom: nextTop + h,
    );
  }

  /// Converts normalized coordinates into bounded pixel crop coordinates.
  ({int x, int y, int width, int height}) toPixelRect({
    required int imageWidth,
    required int imageHeight,
  }) {
    final x = (left * imageWidth).round().clamp(0, imageWidth - 1);
    final y = (top * imageHeight).round().clamp(0, imageHeight - 1);
    final maxW = imageWidth - x;
    final maxH = imageHeight - y;
    final w = (width * imageWidth).round().clamp(1, maxW);
    final h = (height * imageHeight).round().clamp(1, maxH);
    return (x: x, y: y, width: w, height: h);
  }

  NormalizedCropRect copyWith({
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    return NormalizedCropRect(
      left: (left ?? this.left).clamp(0.0, 1.0),
      top: (top ?? this.top).clamp(0.0, 1.0),
      right: (right ?? this.right).clamp(0.0, 1.0),
      bottom: (bottom ?? this.bottom).clamp(0.0, 1.0),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is NormalizedCropRect &&
            other.left == left &&
            other.top == top &&
            other.right == right &&
            other.bottom == bottom);
  }

  @override
  int get hashCode => Object.hash(left, top, right, bottom);
}
