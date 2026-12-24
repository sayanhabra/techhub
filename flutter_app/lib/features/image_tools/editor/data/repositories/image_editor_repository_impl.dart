import 'dart:typed_data';

import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/editor/data/services/image_editor_service.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_edit_config.dart';
import 'package:techhub_app/features/image_tools/editor/domain/repositories/image_editor_repository.dart';

class ImageEditorRepositoryImpl implements ImageEditorRepository {
  const ImageEditorRepositoryImpl({required ImageEditorService service})
    : _service = service;

  final ImageEditorService _service;

  @override
  Future<Uint8List> preparePreviewBase(String filePath, {int maxEdgePx = 720}) {
    return _service.preparePreviewBase(filePath, maxEdgePx: maxEdgePx);
  }

  @override
  Future<Uint8List?> renderPreview({
    required Uint8List previewBaseBytes,
    required ImageEditConfig config,
  }) {
    return _service.renderPreview(
      previewBaseBytes: previewBaseBytes,
      config: config,
    );
  }

  @override
  Future<ImageProcessingResult> exportEditedImage({
    required ImageFileModel originalFile,
    required ImageEditConfig config,
  }) {
    return _service.exportEditedImage(
      originalFile: originalFile,
      config: config,
    );
  }
}
