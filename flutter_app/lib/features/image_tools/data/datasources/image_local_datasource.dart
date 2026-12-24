import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

typedef ImageDirectoryProvider = Future<Directory> Function();
typedef ImageSinglePickerFn =
    Future<PlatformFile?> Function(List<String> allowedExtensions);
typedef ImageMultiPickerFn =
    Future<List<PlatformFile>> Function(List<String> allowedExtensions);

/// Lightweight raw file selection result from the platform picker.
@immutable
class PickedImageSource {
  const PickedImageSource({
    required this.path,
    required this.name,
    this.sizeBytes,
  });

  final String path;
  final String name;
  final int? sizeBytes;
}

/// Platform datasource isolating `file_picker` and `path_provider` interactions.
abstract interface class ImageLocalDatasource {
  Future<PickedImageSource?> pickSingle({List<String>? allowedExtensions});

  Future<List<PickedImageSource>> pickMultiple({
    List<String>? allowedExtensions,
  });

  Future<Directory> getTemporaryRoot();

  Future<Directory> getDocumentsRoot();
}

class DefaultImageLocalDatasource implements ImageLocalDatasource {
  DefaultImageLocalDatasource({
    ImageDirectoryProvider? tempDirectoryProvider,
    ImageDirectoryProvider? documentsDirectoryProvider,
    ImageSinglePickerFn? singlePicker,
    ImageMultiPickerFn? multiPicker,
  }) : _tempDirectoryProvider = tempDirectoryProvider ?? getTemporaryDirectory,
       _documentsDirectoryProvider =
           documentsDirectoryProvider ?? getApplicationDocumentsDirectory,
       _singlePicker = singlePicker ?? _defaultSinglePicker,
       _multiPicker = multiPicker ?? _defaultMultiPicker;

  final ImageDirectoryProvider _tempDirectoryProvider;
  final ImageDirectoryProvider _documentsDirectoryProvider;
  final ImageSinglePickerFn _singlePicker;
  final ImageMultiPickerFn _multiPicker;

  static Future<PlatformFile?> _defaultSinglePicker(
    List<String> allowedExtensions,
  ) {
    return FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );
  }

  static Future<List<PlatformFile>> _defaultMultiPicker(
    List<String> allowedExtensions,
  ) {
    return FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );
  }

  List<String> _resolveExtensions(List<String>? allowedExtensions) {
    if (allowedExtensions != null && allowedExtensions.isNotEmpty) {
      return allowedExtensions
          .map((e) => e.trim().toLowerCase())
          .where((e) => e.isNotEmpty)
          .toList(growable: false);
    }
    return ImageFormat.supportedInputExtensions;
  }

  int? _safeLengthSync(PlatformFile file) {
    try {
      return file.lengthSync();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<PickedImageSource?> pickSingle({
    List<String>? allowedExtensions,
  }) async {
    final file = await _singlePicker(_resolveExtensions(allowedExtensions));
    final path = file?.path?.trim();
    if (file == null || path == null || path.isEmpty) return null;
    return PickedImageSource(
      path: path,
      name: file.name,
      sizeBytes: _safeLengthSync(file),
    );
  }

  @override
  Future<List<PickedImageSource>> pickMultiple({
    List<String>? allowedExtensions,
  }) async {
    final files = await _multiPicker(_resolveExtensions(allowedExtensions));
    final picked = <PickedImageSource>[];
    for (final file in files) {
      final path = file.path?.trim();
      if (path == null || path.isEmpty) continue;
      picked.add(
        PickedImageSource(
          path: path,
          name: file.name,
          sizeBytes: _safeLengthSync(file),
        ),
      );
    }
    return List<PickedImageSource>.unmodifiable(picked);
  }

  @override
  Future<Directory> getTemporaryRoot() => _tempDirectoryProvider();

  @override
  Future<Directory> getDocumentsRoot() => _documentsDirectoryProvider();
}
