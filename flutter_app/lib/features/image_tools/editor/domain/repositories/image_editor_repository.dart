import 'dart:typed_data';

import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_edit_config.dart';

/// Repository abstraction separating preview preparation, non-destructive
/// preview rendering, and full-resolution final export.
abstract interface class ImageEditorRepository {
  /// Decodes, normalizes EXIF orientation, and returns a downsampled PNG/JPEG
  /// preview buffer so slider interactions never decode the full original image.
  Future<Uint8List> preparePreviewBase(String filePath, {int maxEdgePx = 720});

  /// Renders [config] onto [previewBaseBytes] inside a background isolate.
  Future<Uint8List?> renderPreview({
    required Uint8List previewBaseBytes,
    required ImageEditConfig config,
  });

  /// Applies [config] to the original full-resolution source image and writes
  /// a unique output file inside app-managed storage.
  Future<ImageProcessingResult> exportEditedImage({
    required ImageFileModel originalFile,
    required ImageEditConfig config,
  });
}
