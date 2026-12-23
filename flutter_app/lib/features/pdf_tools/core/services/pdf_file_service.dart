import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_operation_type.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_file_utils.dart';

typedef PdfDirectoryProvider = Future<Directory> Function();
typedef PdfPickerFn = Future<List<PlatformFile>> Function();

/// Represents a user-selected local PDF file reference without reading bytes into memory.
@immutable
class PickedPdfFile {
  const PickedPdfFile({required this.path, required this.name, this.sizeBytes});

  final String path;
  final String name;
  final int? sizeBytes;
}

/// Manages platform-safe PDF picking, scoped temp/output directories, unique naming, and cleanup.
abstract interface class PdfFileService {
  Future<List<PickedPdfFile>> pickPdfFiles({bool allowMultiple = false});

  Future<bool> fileExists(String filePath);

  Future<int> getFileSizeBytes(String filePath);

  Future<Directory> getWorkingTempDirectory();

  Future<Directory> getOutputDirectory();

  Future<String> createUniqueOutputPath({
    required String sourceName,
    required PdfOperationType operation,
    String extension = 'pdf',
    bool temporary = false,
  });

  Future<void> deleteFileIfExists(String filePath);

  Future<void> deleteFiles(Iterable<String> filePaths);

  Future<void> clearWorkingTempCache();
}

class DefaultPdfFileService implements PdfFileService {
  DefaultPdfFileService({
    PdfDirectoryProvider? tempDirectoryProvider,
    PdfDirectoryProvider? appSupportDirectoryProvider,
    PdfPickerFn? multiFilePicker,
    Future<PlatformFile?> Function()? singleFilePicker,
  }) : _tempDirectoryProvider = tempDirectoryProvider ?? getTemporaryDirectory,
       _appSupportDirectoryProvider =
           appSupportDirectoryProvider ?? getApplicationDocumentsDirectory,
       _multiFilePicker = multiFilePicker ?? _defaultMultiPicker,
       _singleFilePicker = singleFilePicker ?? _defaultSinglePicker;

  static const String _tempSubdir = 'techhub_pdf_temp';
  static const String _outputSubdir = 'techhub_pdf_outputs';

  final PdfDirectoryProvider _tempDirectoryProvider;
  final PdfDirectoryProvider _appSupportDirectoryProvider;
  final PdfPickerFn _multiFilePicker;
  final Future<PlatformFile?> Function() _singleFilePicker;

  static Future<List<PlatformFile>> _defaultMultiPicker() {
    return FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
  }

  static Future<PlatformFile?> _defaultSinglePicker() {
    return FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
  }

  @override
  Future<List<PickedPdfFile>> pickPdfFiles({bool allowMultiple = false}) async {
    try {
      if (allowMultiple) {
        final files = await _multiFilePicker();
        return files
            .where((f) => f.path != null && f.path!.trim().isNotEmpty)
            .map(
              (f) => PickedPdfFile(
                path: f.path!,
                name: f.name,
                sizeBytes: f.lengthSync(),
              ),
            )
            .toList(growable: false);
      }

      final single = await _singleFilePicker();
      if (single == null ||
          single.path == null ||
          single.path!.trim().isEmpty) {
        return const [];
      }
      return [
        PickedPdfFile(
          path: single.path!,
          name: single.name,
          sizeBytes: single.lengthSync(),
        ),
      ];
    } catch (error, stackTrace) {
      throw PdfProcessingException.fromError(error, stackTrace: stackTrace);
    }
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
      throw PdfProcessingException.fileNotFound('Missing file: $filePath');
    }
    try {
      return await file.length();
    } catch (error, stackTrace) {
      throw PdfProcessingException.fromError(error, stackTrace: stackTrace);
    }
  }

  @override
  Future<Directory> getWorkingTempDirectory() async {
    final root = await _tempDirectoryProvider();
    final dir = Directory('${root.path}${Platform.pathSeparator}$_tempSubdir');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<Directory> getOutputDirectory() async {
    final root = await _appSupportDirectoryProvider();
    final dir = Directory(
      '${root.path}${Platform.pathSeparator}$_outputSubdir',
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<String> createUniqueOutputPath({
    required String sourceName,
    required PdfOperationType operation,
    String extension = 'pdf',
    bool temporary = false,
  }) async {
    final dir = temporary
        ? await getWorkingTempDirectory()
        : await getOutputDirectory();
    final name = PdfFileUtils.buildUniqueOutputFileName(
      sourceName: sourceName,
      operation: operation,
      extension: extension,
    );
    return '${dir.path}${Platform.pathSeparator}$name';
  }

  @override
  Future<void> deleteFileIfExists(String filePath) async {
    if (filePath.trim().isEmpty) return;
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup of temp artifacts only.
    }
  }

  @override
  Future<void> deleteFiles(Iterable<String> filePaths) async {
    for (final path in filePaths) {
      await deleteFileIfExists(path);
    }
  }

  @override
  Future<void> clearWorkingTempCache() async {
    try {
      final tempDir = await getWorkingTempDirectory();
      if (await tempDir.exists()) {
        await for (final entity in tempDir.list(followLinks: false)) {
          try {
            await entity.delete(recursive: true);
          } catch (_) {}
        }
      }
    } catch (_) {
      // Ignore cache cleanup errors gracefully.
    }
  }
}
