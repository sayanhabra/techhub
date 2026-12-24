import 'dart:io';

import 'package:techhub_app/features/image_tools/data/datasources/image_local_datasource.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_filename_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_format_detector.dart';

/// Shared file management service for all image tools.
///
/// Never overwrites or deletes the user's original image files.
abstract interface class ImageFileService {
  Future<ImageFileModel?> pickSingleImage({List<String>? allowedExtensions});

  Future<List<ImageFileModel>> pickMultipleImages({
    List<String>? allowedExtensions,
  });

  Future<Directory> getWorkingTempDirectory({String? subDirectory});

  Future<Directory> getOutputDirectory({String? subDirectory});

  Future<String> createUniqueOutputPath({
    required String sourceFileName,
    required String operationTag,
    required ImageFormat outputFormat,
    String? customDirectory,
    bool temporary = false,
  });

  Future<bool> fileExists(String filePath);

  Future<int> getFileSizeBytes(String filePath);

  Future<File> copyFileSafely({
    required String sourcePath,
    required String destinationPath,
  });

  Future<void> deleteManagedFile(String filePath);

  Future<void> deleteManagedFiles(Iterable<String> filePaths);

  Future<void> clearWorkingTempCache();
}

class DefaultImageFileService implements ImageFileService {
  DefaultImageFileService({required ImageLocalDatasource datasource})
    : _datasource = datasource;

  static const String _tempSubdir = 'techhub_image_temp';
  static const String _outputSubdir = 'techhub_image_outputs';

  final ImageLocalDatasource _datasource;

  @override
  Future<ImageFileModel?> pickSingleImage({
    List<String>? allowedExtensions,
  }) async {
    try {
      final picked = await _datasource.pickSingle(
        allowedExtensions: allowedExtensions,
      );
      if (picked == null) return null;
      return _toImageFileModel(picked);
    } catch (error, stackTrace) {
      throw ImageProcessingException.fromError(error, stackTrace: stackTrace);
    }
  }

  @override
  Future<List<ImageFileModel>> pickMultipleImages({
    List<String>? allowedExtensions,
  }) async {
    try {
      final pickedList = await _datasource.pickMultiple(
        allowedExtensions: allowedExtensions,
      );
      final models = <ImageFileModel>[];
      final seenPaths = <String>{};
      for (final picked in pickedList) {
        if (!seenPaths.add(picked.path)) continue;
        models.add(await _toImageFileModel(picked));
      }
      return List<ImageFileModel>.unmodifiable(models);
    } catch (error, stackTrace) {
      throw ImageProcessingException.fromError(error, stackTrace: stackTrace);
    }
  }

  @override
  Future<Directory> getWorkingTempDirectory({String? subDirectory}) async {
    final root = await _datasource.getTemporaryRoot();
    final safeSub = subDirectory == null || subDirectory.trim().isEmpty
        ? _tempSubdir
        : '$_tempSubdir${Platform.pathSeparator}${ImageFilenameUtils.sanitizeBaseName(subDirectory, fallback: 'work')}';
    final dir = Directory('${root.path}${Platform.pathSeparator}$safeSub');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<Directory> getOutputDirectory({String? subDirectory}) async {
    final root = await _datasource.getDocumentsRoot();
    final safeSub = subDirectory == null || subDirectory.trim().isEmpty
        ? _outputSubdir
        : '$_outputSubdir${Platform.pathSeparator}${ImageFilenameUtils.sanitizeBaseName(subDirectory, fallback: 'out')}';
    final dir = Directory('${root.path}${Platform.pathSeparator}$safeSub');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<String> createUniqueOutputPath({
    required String sourceFileName,
    required String operationTag,
    required ImageFormat outputFormat,
    String? customDirectory,
    bool temporary = false,
  }) async {
    final Directory targetDir;
    if (customDirectory != null && customDirectory.trim().isNotEmpty) {
      targetDir = Directory(customDirectory.trim());
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }
    } else {
      targetDir = temporary
          ? await getWorkingTempDirectory()
          : await getOutputDirectory();
    }

    final initialName = ImageFilenameUtils.buildUniqueOutputFileName(
      sourceFileName: sourceFileName,
      operationTag: operationTag,
      outputFormat: outputFormat,
    );
    var candidatePath =
        '${targetDir.path}${Platform.pathSeparator}$initialName';
    if (!await File(candidatePath).exists()) {
      return candidatePath;
    }

    final dot = initialName.lastIndexOf('.');
    final base = dot > 0 ? initialName.substring(0, dot) : initialName;
    final ext = dot > 0 ? initialName.substring(dot) : '';
    var suffix = 1;
    while (await File(candidatePath).exists()) {
      candidatePath =
          '${targetDir.path}${Platform.pathSeparator}${base}_$suffix$ext';
      suffix++;
    }
    return candidatePath;
  }

  @override
  Future<bool> fileExists(String filePath) async {
    if (filePath.trim().isEmpty) return false;
    return File(filePath).exists();
  }

  @override
  Future<int> getFileSizeBytes(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw ImageProcessingException.fileNotFound('Missing file: $filePath');
    }
    try {
      return await file.length();
    } catch (error, stackTrace) {
      throw ImageProcessingException.fromError(error, stackTrace: stackTrace);
    }
  }

  @override
  Future<File> copyFileSafely({
    required String sourcePath,
    required String destinationPath,
  }) async {
    final src = File(sourcePath);
    if (!await src.exists()) {
      throw ImageProcessingException.fileNotFound(
        'Cannot copy missing file: $sourcePath',
      );
    }
    if (sourcePath == destinationPath) {
      throw ImageProcessingException.processingFailed(
        'Source and destination paths must differ to preserve the original image.',
      );
    }
    try {
      final dst = File(destinationPath);
      if (!await dst.parent.exists()) {
        await dst.parent.create(recursive: true);
      }
      return await src.copy(destinationPath);
    } catch (error, stackTrace) {
      throw ImageProcessingException.fromError(error, stackTrace: stackTrace);
    }
  }

  @override
  Future<void> deleteManagedFile(String filePath) async {
    if (!await _isInsideManagedDirectory(filePath)) {
      // Safety guard: never delete user originals outside app-managed folders.
      return;
    }
    await ImageFilenameUtils.safeDeleteFile(filePath);
  }

  @override
  Future<void> deleteManagedFiles(Iterable<String> filePaths) async {
    for (final path in filePaths) {
      await deleteManagedFile(path);
    }
  }

  @override
  Future<void> clearWorkingTempCache() async {
    final tempDir = await getWorkingTempDirectory();
    await ImageFilenameUtils.safeClearDirectory(tempDir);
  }

  Future<bool> _isInsideManagedDirectory(String filePath) async {
    final trimmed = filePath.trim();
    if (trimmed.isEmpty) return false;
    final normalizedTarget = trimmed.replaceAll('\\', '/');
    final tempRoot = (await _datasource.getTemporaryRoot()).path.replaceAll(
      '\\',
      '/',
    );
    final docsRoot = (await _datasource.getDocumentsRoot()).path.replaceAll(
      '\\',
      '/',
    );
    final tempPrefix = '$tempRoot/$_tempSubdir/';
    final outPrefix = '$docsRoot/$_outputSubdir/';
    return normalizedTarget.startsWith(tempPrefix) ||
        normalizedTarget.startsWith(outPrefix);
  }

  Future<ImageFileModel> _toImageFileModel(PickedImageSource picked) async {
    final name = picked.name.trim().isEmpty
        ? ImageFilenameUtils.extractFileName(picked.path)
        : picked.name.trim();
    final ext = ImageFilenameUtils.normalizeExtension(
      ImageFilenameUtils.extractExtension(name),
    );
    var sizeBytes = picked.sizeBytes ?? 0;
    var detected = ImageFormat.unknown;

    final file = File(picked.path);
    if (await file.exists()) {
      if (sizeBytes <= 0) {
        try {
          sizeBytes = await file.length();
        } catch (_) {}
      }
      RandomAccessFile? raf;
      try {
        raf = await file.open(mode: FileMode.read);
        final readLen =
            sizeBytes > 0 && sizeBytes < ImageFormatDetector.signatureReadLength
            ? sizeBytes
            : ImageFormatDetector.signatureReadLength;
        final header = await raf.read(readLen);
        detected = ImageFormatDetector.detectFromBytes(header);
      } catch (_) {
        detected = ImageFormat.unknown;
      } finally {
        await raf?.close();
      }
    }

    return ImageFileModel(
      filePath: picked.path,
      fileName: name,
      fileSizeBytes: sizeBytes,
      extension: ext,
      format: detected,
    );
  }
}
