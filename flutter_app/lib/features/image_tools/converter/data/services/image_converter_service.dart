import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:techhub_app/features/image_tools/converter/domain/models/image_background_color.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_conversion_matrix.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_converter_config.dart';
import 'package:techhub_app/features/image_tools/data/services/image_file_service.dart';
import 'package:techhub_app/features/image_tools/data/services/image_processing_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_dimensions_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_dimension_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_filename_utils.dart';

/// Offline image format conversion service built on Phase 11.1's shared
/// [ImageProcessingService], [ImageFileService], and `Isolate.run`.
///
/// Guarantees:
/// - Does NOT duplicate compression or resizing pipelines.
/// - Builds output filenames as `original_name_converted.ext` (collision-safe).
/// - Explicitly composites alpha onto user-selected background (default white)
///   when converting to JPEG or BMP.
/// - Preserves alpha when converting to PNG or WebP.
/// - Rejects animated GIFs/WebPs explicitly rather than silently flattening frames.
class ImageConverterService {
  const ImageConverterService({
    required ImageProcessingService processingService,
    required ImageFileService fileService,
  }) : _processingService = processingService,
       _fileService = fileService;

  static const String toolSlug = 'image-converter';
  static const String outputSubDirectory = 'converted';

  final ImageProcessingService _processingService;
  final ImageFileService _fileService;

  ImageProcessingException? validateConfig(ImageConverterConfig config) {
    if (!ImageConversionMatrix.supportedOutputFormats.contains(
      config.outputFormat,
    )) {
      return ImageProcessingException.unsupportedFormat(
        '${config.outputFormat.label} output encoding is not supported offline.',
      );
    }
    if (config.quality < ImageConverterConfig.minQuality ||
        config.quality > ImageConverterConfig.maxQuality) {
      return ImageProcessingException.invalidQuality();
    }
    return null;
  }

  /// Starts sequential single or batch format conversion via Phase 11.1's engine.
  ImageBatchOperationHandle startConversion({
    required List<ImageFileModel> files,
    required ImageConverterConfig config,
    String? operationId,
    ImageValidationConfig? validationConfig,
  }) {
    final configs = files
        .map((file) => config.toProcessingConfig(inputPath: file.filePath))
        .toList(growable: false);

    final effectiveValidation =
        (validationConfig ?? const ImageValidationConfig()).copyWith(
          allowAnimated: false,
        );

    return _processingService.startBatchOperation(
      files: files,
      configs: configs,
      operationId: operationId,
      validationConfig: effectiveValidation,
      processor: _convertSingleItem,
    );
  }

  Future<ImageProcessingResult> _convertSingleItem(
    ImageFileModel file,
    ImageProcessingConfig config,
    ImageCancellationToken token,
  ) async {
    final sw = Stopwatch()..start();

    try {
      if (!config.outputFormat.canEncode) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.unsupportedFormat(
            '${config.outputFormat.label} output encoding is not supported offline.',
          ),
          duration: sw.elapsed,
        );
      }

      final sourceFile = File(file.filePath);
      if (!await sourceFile.exists()) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.fileNotFound(file.filePath),
          duration: sw.elapsed,
        );
      }

      final originalSize = await sourceFile.length();
      if (originalSize <= 0) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.emptyFile(file.filePath),
          duration: sw.elapsed,
        );
      }

      if (token.isCancellationRequested) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.cancelled(),
          duration: sw.elapsed,
        );
      }

      final sourceBytes = await sourceFile.readAsBytes();
      final bgPreset = ImageBackgroundColorPreset.fromPackedRgb(
        config.options['bg_rgb'] as int?,
      );
      final stripMetadata =
          (config.options['strip_metadata'] as bool?) ?? false;
      final outExt = config.outputFormat.canonicalExtension;

      final payload = await Isolate.run(
        () => _convertWorker(
          sourceBytes: sourceBytes,
          outputFormatTag: outExt,
          quality: config.quality,
          bgRed: bgPreset.red,
          bgGreen: bgPreset.green,
          bgBlue: bgPreset.blue,
          bgLabel: bgPreset.label,
          stripMetadata: stripMetadata,
        ),
      );

      if (payload == null) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.corruptedImage(
            'Decoder returned null for ${file.fileName}',
          ),
          duration: sw.elapsed,
        );
      }

      if (payload.isAnimated) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.unsupportedAnimatedImage(
            'Animated image detected during decode for ${file.fileName}',
          ),
          duration: sw.elapsed,
        );
      }

      if (token.isCancellationRequested) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.cancelled(),
          duration: sw.elapsed,
        );
      }

      final outDir = await _fileService.getOutputDirectory(
        subDirectory: outputSubDirectory,
      );
      final outPath = await _resolveConvertedOutputPath(
        directory: outDir,
        sourceFileName: file.fileName,
        targetFormat: config.outputFormat,
      );

      final outFile = File(outPath);
      await outFile.writeAsBytes(payload.bytes, flush: true);

      if (!await outFile.exists() || await outFile.length() <= 0) {
        sw.stop();
        return ImageProcessingResult.failure(
          originalFile: file,
          exception: ImageProcessingException.processingFailed(
            'Converted output file could not be written.',
          ),
          duration: sw.elapsed,
        );
      }

      final outputSize = await outFile.length();
      final outStat = await outFile.stat();
      final outFileName = ImageFilenameUtils.extractFileName(outPath);
      final dims = ImageDimensionsModel.fromSize(
        width: payload.width,
        height: payload.height,
      );

      final outputModel = ImageFileModel(
        filePath: outPath,
        fileName: outFileName,
        fileSizeBytes: outputSize,
        extension: outExt,
        format: config.outputFormat,
        metadata: ImageMetadataModel(
          width: payload.width,
          height: payload.height,
          fileSizeBytes: outputSize,
          aspectRatio: ImageDimensionUtils.aspectRatio(
            payload.width,
            payload.height,
          ),
          mimeType: config.outputFormat.mimeType,
          supportsTransparency: config.outputFormat.supportsTransparency,
          hasTransparency: payload.outputHasAlpha,
          frameCount: 1,
          isAnimated: false,
          createdAt: outStat.changed,
          modifiedAt: outStat.modified,
        ),
      );

      sw.stop();
      return ImageProcessingResult.success(
        originalFile: file.copyWith(fileSizeBytes: originalSize),
        outputFile: outputModel,
        originalDimensions: dims,
        outputDimensions: dims,
        duration: sw.elapsed,
        note: payload.notes.isEmpty ? null : payload.notes.join(' '),
      );
    } catch (error, stackTrace) {
      sw.stop();
      return ImageProcessingResult.failure(
        originalFile: file,
        exception: ImageProcessingException.fromError(
          error,
          stackTrace: stackTrace,
        ),
        duration: sw.elapsed,
      );
    }
  }

  /// Generates collision-safe `original_name_converted.ext` paths without
  /// overwriting originals or previously converted files.
  Future<String> _resolveConvertedOutputPath({
    required Directory directory,
    required String sourceFileName,
    required ImageFormat targetFormat,
  }) async {
    final base = ImageFilenameUtils.sanitizeBaseName(sourceFileName);
    final ext = targetFormat.canonicalExtension;
    var candidateName = '${base}_converted.$ext';
    var candidatePath =
        '${directory.path}${Platform.pathSeparator}$candidateName';
    var suffix = 1;
    while (await File(candidatePath).exists()) {
      candidateName = '${base}_converted_$suffix.$ext';
      candidatePath =
          '${directory.path}${Platform.pathSeparator}$candidateName';
      suffix++;
    }
    return candidatePath;
  }
}

class _ConvertWorkerOutput {
  const _ConvertWorkerOutput({
    required this.bytes,
    required this.width,
    required this.height,
    required this.outputHasAlpha,
    required this.notes,
    this.isAnimated = false,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final bool outputHasAlpha;
  final List<String> notes;
  final bool isAnimated;
}

/// Top-level isolate worker normalizing orientation, applying explicit background
/// fill for non-alpha formats, preserving alpha where supported, and encoding.
_ConvertWorkerOutput? _convertWorker({
  required Uint8List sourceBytes,
  required String outputFormatTag,
  required int quality,
  required int bgRed,
  required int bgGreen,
  required int bgBlue,
  required String bgLabel,
  required bool stripMetadata,
}) {
  final raw = img.decodeImage(sourceBytes);
  if (raw == null) return null;

  if (raw.numFrames > 1) {
    return _ConvertWorkerOutput(
      bytes: Uint8List(0),
      width: raw.width,
      height: raw.height,
      outputHasAlpha: raw.hasAlpha,
      notes: const [],
      isAnimated: true,
    );
  }

  final oriented = img.bakeOrientation(raw);
  final inputHasAlpha = oriented.hasAlpha;
  var working = oriented;
  var outputHasAlpha = oriented.hasAlpha;
  final notes = <String>[];

  final targetSupportsAlpha =
      outputFormatTag == 'png' || outputFormatTag == 'webp';

  if (!targetSupportsAlpha && inputHasAlpha) {
    final flattened = img.Image(width: working.width, height: working.height);
    img.fill(flattened, color: img.ColorRgb8(bgRed, bgGreen, bgBlue));
    img.compositeImage(flattened, working);
    working = flattened;
    outputHasAlpha = false;
    notes.add(
      'Transparency was filled with $bgLabel because ${outputFormatTag.toUpperCase()} does not support alpha.',
    );
  }

  if (stripMetadata) {
    working.exif = img.ExifData();
  }

  final Uint8List encoded;
  switch (outputFormatTag) {
    case 'png':
      encoded = Uint8List.fromList(img.encodePng(working, level: 6));
    case 'webp':
      encoded = Uint8List.fromList(
        img.encodeWebP(
          working,
          lossless: false,
          quality: quality,
          method: 4,
          alphaQuality: quality,
        ),
      );
    case 'bmp':
      encoded = Uint8List.fromList(img.encodeBmp(working));
      notes.add(
        'BMP is an uncompressed format and typically produces larger files.',
      );
    default:
      encoded = Uint8List.fromList(img.encodeJpg(working, quality: quality));
  }

  return _ConvertWorkerOutput(
    bytes: encoded,
    width: working.width,
    height: working.height,
    outputHasAlpha: outputHasAlpha,
    notes: notes,
  );
}
