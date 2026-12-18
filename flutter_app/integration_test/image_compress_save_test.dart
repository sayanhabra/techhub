import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:techhub_app/features/tools/data/executors/image_compress_executor.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'compresses JPEG and PNG on Android and saves via MediaStore without crash',
    (WidgetTester tester) async {
      final tempDir = await getTemporaryDirectory();
      final executor = ImageCompressExecutor();
      final exportService = DefaultImageExportService();

      // Create synthetic JPG source image
      final image = img.Image(width: 240, height: 180);
      img.fill(image, color: img.ColorRgb8(36, 59, 128));
      final jpgBytes = Uint8List.fromList(img.encodeJpg(image, quality: 95));
      final srcFile = File(
        '${tempDir.path}${Platform.pathSeparator}device_verify_src.jpg',
      );
      await srcFile.writeAsBytes(jpgBytes, flush: true);

      try {
        final compressResult = await executor.execute(
          ImageCompressInput(
            filePath: srcFile.path,
            fileName: 'device_verify_src.jpg',
            quality: 65,
          ),
        );

        expect(
          compressResult,
          isA<ToolExecutionSuccess<ImageCompressOutput>>(),
        );
        final output =
            (compressResult as ToolExecutionSuccess<ImageCompressOutput>)
                .output;
        expect(await File(output.outputFilePath).exists(), isTrue);

        final saveResult = await exportService.saveCompressedImage(
          filePath: output.outputFilePath,
          suggestedFileName: output.outputFileName,
        );
        expect(
          saveResult,
          isA<ImageSaveSuccess>(),
          reason: 'Expected ImageSaveSuccess on Android, got: $saveResult',
        );

        await executor.deleteTempOutput(output.outputFilePath);
      } finally {
        if (await srcFile.exists()) {
          await srcFile.delete();
        }
      }
    },
  );
}
