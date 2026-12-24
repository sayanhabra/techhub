import 'package:techhub_app/features/image_tools/domain/models/image_dimensions_model.dart';

/// Aspect ratio, validation, and target-dimension calculation helpers.
abstract final class ImageDimensionUtils {
  /// Computes raw width / height ratio (`0` when height <= 0).
  static double aspectRatio(int width, int height) {
    if (width <= 0 || height <= 0) return 0;
    return width / height;
  }

  /// Returns a simplified human-readable ratio string such as `16:9` or `4:3`.
  static String formatAspectRatio(int width, int height) {
    if (width <= 0 || height <= 0) return '—';
    final divisor = _gcd(width, height);
    final rw = width ~/ divisor;
    final rh = height ~/ divisor;
    if (rw > 99 || rh > 99) {
      return '${(width / height).toStringAsFixed(2)}:1';
    }
    return '$rw:$rh';
  }

  static int _gcd(int a, int b) {
    var x = a.abs();
    var y = b.abs();
    while (y != 0) {
      final t = x % y;
      x = y;
      y = t;
    }
    return x == 0 ? 1 : x;
  }

  /// Validates pixel dimensions against configurable upper/lower bounds.
  static bool areValidDimensions({
    required int width,
    required int height,
    int minDimensionPx = 1,
    int maxWidthPx = 12000,
    int maxHeightPx = 12000,
    int maxTotalPixels = 50000000,
  }) {
    if (width < minDimensionPx || height < minDimensionPx) return false;
    if (width > maxWidthPx || height > maxHeightPx) return false;
    return (width * height) <= maxTotalPixels;
  }

  /// Computes target dimensions given optional [targetWidth]/[targetHeight]
  /// while optionally preserving the original aspect ratio.
  static ImageDimensionsModel calculateTargetDimensions({
    required int originalWidth,
    required int originalHeight,
    int? targetWidth,
    int? targetHeight,
    bool maintainAspectRatio = true,
    int minDimensionPx = 1,
    int maxDimensionPx = 12000,
  }) {
    if (originalWidth <= 0 || originalHeight <= 0) {
      return ImageDimensionsModel.fromSize(width: 0, height: 0);
    }

    int clampDim(int value) => value.clamp(minDimensionPx, maxDimensionPx);

    if (targetWidth == null && targetHeight == null) {
      return ImageDimensionsModel.fromSize(
        width: originalWidth,
        height: originalHeight,
      );
    }

    if (!maintainAspectRatio) {
      return ImageDimensionsModel.fromSize(
        width: clampDim(targetWidth ?? originalWidth),
        height: clampDim(targetHeight ?? originalHeight),
      );
    }

    final ratio = originalWidth / originalHeight;
    if (targetWidth != null && targetHeight != null) {
      final scaleW = targetWidth / originalWidth;
      final scaleH = targetHeight / originalHeight;
      final scale = scaleW < scaleH ? scaleW : scaleH;
      return ImageDimensionsModel.fromSize(
        width: clampDim((originalWidth * scale).round()),
        height: clampDim((originalHeight * scale).round()),
      );
    }
    if (targetWidth != null) {
      final safeW = clampDim(targetWidth);
      return ImageDimensionsModel.fromSize(
        width: safeW,
        height: clampDim((safeW / ratio).round()),
      );
    }
    final safeH = clampDim(targetHeight!);
    return ImageDimensionsModel.fromSize(
      width: clampDim((safeH * ratio).round()),
      height: safeH,
    );
  }

  /// Scales dimensions uniformly by [percentage] (`1..400`).
  static ImageDimensionsModel scaleByPercentage({
    required int originalWidth,
    required int originalHeight,
    required double percentage,
    int minDimensionPx = 1,
    int maxDimensionPx = 12000,
  }) {
    if (originalWidth <= 0 || originalHeight <= 0 || percentage <= 0) {
      return ImageDimensionsModel.fromSize(width: 0, height: 0);
    }
    final factor = percentage / 100;
    return ImageDimensionsModel.fromSize(
      width: (originalWidth * factor).round().clamp(
        minDimensionPx,
        maxDimensionPx,
      ),
      height: (originalHeight * factor).round().clamp(
        minDimensionPx,
        maxDimensionPx,
      ),
    );
  }
}
