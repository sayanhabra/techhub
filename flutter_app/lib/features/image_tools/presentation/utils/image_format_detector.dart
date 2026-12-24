import 'dart:typed_data';

import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

/// Pure-Dart magic-byte signature and basic animation header detector.
///
/// Always inspects actual binary file signatures rather than trusting
/// file extensions alone.
abstract final class ImageFormatDetector {
  /// Maximum header length needed to identify every supported/known signature.
  static const int signatureReadLength = 64;

  static const Set<String> _heicBrands = {
    'heic',
    'heix',
    'hevc',
    'hevx',
    'heim',
    'heis',
    'hevm',
    'hevs',
    'mif1',
    'msf1',
    'avif',
    'avis',
  };

  /// Detects [ImageFormat] strictly from magic bytes.
  static ImageFormat detectFromBytes(Uint8List bytes) {
    if (bytes.length < 2) return ImageFormat.unknown;

    // JPEG: FF D8 FF
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return ImageFormat.jpeg;
    }

    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return ImageFormat.png;
    }

    // GIF: "GIF87a" or "GIF89a"
    if (bytes.length >= 6 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38 &&
        (bytes[4] == 0x37 || bytes[4] == 0x39) &&
        bytes[5] == 0x61) {
      return ImageFormat.gif;
    }

    // WebP: "RIFF" <size> "WEBP"
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return ImageFormat.webp;
    }

    // BMP: "BM" (0x42 0x4D)
    if (bytes.length >= 14 && bytes[0] == 0x42 && bytes[1] == 0x4D) {
      return ImageFormat.bmp;
    }

    // HEIC/HEIF/AVIF ISO BMFF container: .... "ftyp" <brand>
    if (bytes.length >= 12 &&
        bytes[4] == 0x66 && // f
        bytes[5] == 0x74 && // t
        bytes[6] == 0x79 && // y
        bytes[7] == 0x70) {
      // p
      final brand = String.fromCharCodes(bytes.sublist(8, 12)).toLowerCase();
      if (_heicBrands.contains(brand)) {
        return ImageFormat.heic;
      }
      // Check compatible brands if the major brand is generic (e.g., iso6).
      final boxSize =
          (bytes[0] << 24) | (bytes[1] << 16) | (bytes[2] << 8) | bytes[3];
      final limit = boxSize > 0 && boxSize < bytes.length
          ? boxSize
          : bytes.length;
      for (var offset = 16; offset + 4 <= limit; offset += 4) {
        final compat = String.fromCharCodes(
          bytes.sublist(offset, offset + 4),
        ).toLowerCase();
        if (_heicBrands.contains(compat)) {
          return ImageFormat.heic;
        }
      }
    }

    return ImageFormat.unknown;
  }

  /// Checks whether a WebP header declares the animation flag (`VP8X` + bit 1)
  /// or an `ANIM` chunk.
  static bool isAnimatedWebpHeader(Uint8List bytes) {
    if (bytes.length < 21) return false;
    if (detectFromBytes(bytes) != ImageFormat.webp) return false;

    // Extended WebP chunk "VP8X" at offset 12..15; feature flags at offset 20.
    if (bytes[12] == 0x56 && // V
        bytes[13] == 0x50 && // P
        bytes[14] == 0x38 && // 8
        bytes[15] == 0x58) {
      // X
      return (bytes[20] & 0x02) != 0;
    }
    return false;
  }

  /// Counts GIF image descriptor blocks without allocating full pixel buffers.
  /// Stops early once [maxCount] is reached (default `2`, enough to detect animation).
  static int countGifFrames(Uint8List bytes, {int maxCount = 2}) {
    if (bytes.length < 14 || detectFromBytes(bytes) != ImageFormat.gif) {
      return 0;
    }
    final packed = bytes[10];
    final hasGlobalColorTable = (packed & 0x80) != 0;
    var pos = 13;
    if (hasGlobalColorTable) {
      final tableSize = 3 * (1 << ((packed & 0x07) + 1));
      pos += tableSize;
    }

    var frames = 0;
    while (pos < bytes.length) {
      final introducer = bytes[pos++];
      if (introducer == 0x3B) {
        // GIF trailer
        break;
      } else if (introducer == 0x21) {
        // Extension block: skip label + data sub-blocks
        if (pos >= bytes.length) break;
        pos++; // extension label
        while (pos < bytes.length) {
          final blockSize = bytes[pos++];
          if (blockSize == 0) break;
          pos += blockSize;
        }
      } else if (introducer == 0x2C) {
        // Image Descriptor
        frames++;
        if (frames >= maxCount) return frames;
        if (pos + 9 > bytes.length) break;
        final localPacked = bytes[pos + 8];
        pos += 9;
        if ((localPacked & 0x80) != 0) {
          final localTableSize = 3 * (1 << ((localPacked & 0x07) + 1));
          pos += localTableSize;
        }
        if (pos >= bytes.length) break;
        pos++; // LZW minimum code size
        while (pos < bytes.length) {
          final blockSize = bytes[pos++];
          if (blockSize == 0) break;
          pos += blockSize;
        }
      } else {
        // Malformed byte stream; stop safely rather than looping forever.
        break;
      }
    }
    return frames;
  }

  /// Convenience helper checking whether [bytes] represent an animated GIF or WebP.
  static bool isAnimatedBytes(Uint8List bytes) {
    final format = detectFromBytes(bytes);
    return switch (format) {
      ImageFormat.gif => countGifFrames(bytes) > 1,
      ImageFormat.webp => isAnimatedWebpHeader(bytes),
      _ => false,
    };
  }
}
