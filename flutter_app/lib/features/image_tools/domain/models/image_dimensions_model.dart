import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_orientation.dart';

/// Immutable image dimension descriptor with aspect ratio and orientation.
@immutable
class ImageDimensionsModel {
  const ImageDimensionsModel({
    required this.width,
    required this.height,
    required this.aspectRatio,
    required this.orientation,
  });

  factory ImageDimensionsModel.fromSize({
    required int width,
    required int height,
  }) {
    final safeW = width < 0 ? 0 : width;
    final safeH = height < 0 ? 0 : height;
    final ratio = safeH > 0 ? safeW / safeH : 0.0;
    return ImageDimensionsModel(
      width: safeW,
      height: safeH,
      aspectRatio: ratio,
      orientation: ImageOrientation.fromDimensions(safeW, safeH),
    );
  }

  final int width;
  final int height;
  final double aspectRatio;
  final ImageOrientation orientation;

  int get totalPixels => width * height;

  double get megapixels => totalPixels / 1000000;

  bool get isValid => width > 0 && height > 0;

  String get formatted => '$width × $height px';

  ImageDimensionsModel copyWith({
    int? width,
    int? height,
    double? aspectRatio,
    ImageOrientation? orientation,
  }) {
    final nextW = width ?? this.width;
    final nextH = height ?? this.height;
    return ImageDimensionsModel(
      width: nextW,
      height: nextH,
      aspectRatio: aspectRatio ?? (nextH > 0 ? nextW / nextH : 0.0),
      orientation: orientation ?? ImageOrientation.fromDimensions(nextW, nextH),
    );
  }

  Map<String, dynamic> toJson() => {
    'width': width,
    'height': height,
    'aspect_ratio': aspectRatio,
    'orientation': orientation.name,
  };

  factory ImageDimensionsModel.fromJson(Map<String, dynamic> json) {
    final width = (json['width'] as num?)?.toInt() ?? 0;
    final height = (json['height'] as num?)?.toInt() ?? 0;
    return ImageDimensionsModel(
      width: width,
      height: height,
      aspectRatio:
          (json['aspect_ratio'] as num?)?.toDouble() ??
          (height > 0 ? width / height : 0.0),
      orientation: ImageOrientation.fromName(json['orientation'] as String?),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ImageDimensionsModel &&
            other.width == width &&
            other.height == height &&
            other.aspectRatio == aspectRatio &&
            other.orientation == orientation);
  }

  @override
  int get hashCode => Object.hash(width, height, aspectRatio, orientation);

  @override
  String toString() =>
      'ImageDimensionsModel($width×$height, ratio: ${aspectRatio.toStringAsFixed(2)}, ${orientation.name})';
}
