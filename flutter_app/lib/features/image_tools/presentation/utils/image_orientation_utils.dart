import 'dart:typed_data';

import 'package:techhub_app/features/image_tools/domain/enums/image_orientation.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_dimensions_model.dart';

/// Pure-Dart EXIF orientation parsing and visual dimension helpers.
abstract final class ImageOrientationUtils {
  /// Returns visual dimensions after applying an optional EXIF orientation tag.
  static ImageDimensionsModel applyExifOrientation({
    required int width,
    required int height,
    int? exifOrientation,
  }) {
    final parsed = ExifOrientation.fromValue(exifOrientation);
    if (parsed != null && parsed.swapsDimensions) {
      return ImageDimensionsModel.fromSize(width: height, height: width);
    }
    return ImageDimensionsModel.fromSize(width: width, height: height);
  }

  /// Human-readable description for an EXIF orientation tag (`1..8`).
  static String describeExifOrientation(int? exifOrientation) {
    final parsed = ExifOrientation.fromValue(exifOrientation);
    return parsed?.description ?? 'Unknown';
  }

  /// Lightweight pure-Dart parser reading the JPEG APP1 EXIF Orientation tag (`0x0112`).
  ///
  /// Returns `null` when the file is not JPEG or contains no readable orientation tag.
  static int? readJpegExifOrientation(Uint8List bytes) {
    if (bytes.length < 12) return null;
    if (bytes[0] != 0xFF || bytes[1] != 0xD8) return null;

    var offset = 2;
    while (offset + 4 < bytes.length) {
      if (bytes[offset] != 0xFF) break;
      final marker = bytes[offset + 1];
      // Start of Scan or End of Image — EXIF always precedes image data.
      if (marker == 0xDA || marker == 0xD9) break;
      // Standalone markers without length field.
      if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
        offset += 2;
        continue;
      }

      final segmentLength = (bytes[offset + 2] << 8) | bytes[offset + 3];
      if (segmentLength < 2 || offset + 2 + segmentLength > bytes.length) {
        break;
      }

      // APP1 Exif\0\0 header
      if (marker == 0xE1 &&
          segmentLength >= 14 &&
          bytes[offset + 4] == 0x45 && // E
          bytes[offset + 5] == 0x78 && // x
          bytes[offset + 6] == 0x69 && // i
          bytes[offset + 7] == 0x66 && // f
          bytes[offset + 8] == 0x00 &&
          bytes[offset + 9] == 0x00) {
        final tiffStart = offset + 10;
        final tiffEnd = offset + 2 + segmentLength;
        return _parseTiffOrientation(bytes, tiffStart, tiffEnd);
      }

      offset += 2 + segmentLength;
    }
    return null;
  }

  static int? _parseTiffOrientation(Uint8List bytes, int start, int end) {
    if (start + 8 > end) return null;

    final isLittleEndian = bytes[start] == 0x49 && bytes[start + 1] == 0x49;
    final isBigEndian = bytes[start] == 0x4D && bytes[start + 1] == 0x4D;
    if (!isLittleEndian && !isBigEndian) return null;

    int readU16(int pos) {
      if (isLittleEndian) {
        return bytes[pos] | (bytes[pos + 1] << 8);
      }
      return (bytes[pos] << 8) | bytes[pos + 1];
    }

    int readU32(int pos) {
      if (isLittleEndian) {
        return bytes[pos] |
            (bytes[pos + 1] << 8) |
            (bytes[pos + 2] << 16) |
            (bytes[pos + 3] << 24);
      }
      return (bytes[pos] << 24) |
          (bytes[pos + 1] << 16) |
          (bytes[pos + 2] << 8) |
          bytes[pos + 3];
    }

    final magic = readU16(start + 2);
    if (magic != 42) return null;

    final ifdOffset = readU32(start + 4);
    final ifdPos = start + ifdOffset;
    if (ifdPos + 2 > end) return null;

    final entryCount = readU16(ifdPos);
    var entryPos = ifdPos + 2;
    for (var i = 0; i < entryCount; i++) {
      if (entryPos + 12 > end) break;
      final tag = readU16(entryPos);
      if (tag == 0x0112) {
        final value = readU16(entryPos + 8);
        return (value >= 1 && value <= 8) ? value : null;
      }
      entryPos += 12;
    }
    return null;
  }
}
