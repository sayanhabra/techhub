import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/widgets/vision_result_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/widgets/techhub_skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:techhub_app/features/ai_vision_studio/data/vision_catalog.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/screens/vision_tool_screen.dart';
import 'package:techhub_app/features/image_tools/data/services/image_file_service.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/editor/data/services/image_editor_service.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_adjustment_model.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_edit_config.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

class _Files extends Fake implements ImageFileService {
  _Files(this.dir);
  final Directory dir;
  @override
  Future<Directory> getOutputDirectory({String? subDirectory}) async => dir;
  @override
  Future<String> createUniqueOutputPath({
    required String sourceFileName,
    required String operationTag,
    required ImageFormat outputFormat,
    String? customDirectory,
    bool temporary = false,
  }) async => '${dir.path}/edited.png';
}

void main() {
  for (final lighting in [true, false]) {
    test('Shared editor PNG export, lighting=$lighting', () async {
      final dir = await Directory.systemTemp.createTemp('vision_fixture');
      addTearDown(() => dir.delete(recursive: true));
      final canvas = img.Image(width: 120, height: 80, numChannels: 4);
      img.fill(canvas, color: img.ColorRgba8(70, 110, 150, 255));
      canvas.setPixelRgba(0, 0, 10, 20, 30, 0);
      final file = await File(
        '${dir.path}/source.png',
      ).writeAsBytes(img.encodePng(canvas));
      await ImageEditorService(fileService: _Files(dir)).exportEditedImage(
        originalFile: ImageFileModel(
          filePath: file.path,
          fileName: 'source.png',
          fileSizeBytes: await file.length(),
          extension: 'png',
          format: ImageFormat.png,
        ),
        config: ImageEditConfig(
          outputFormat: ImageFormat.png,
          adjustments: lighting
              ? const ImageAdjustmentModel(brightness: .25)
              : const ImageAdjustmentModel(contrast: .3, saturation: .25),
        ),
      );
      final out = img.decodePng(
        await File('${dir.path}/edited.png').readAsBytes(),
      )!;
      expect([out.width, out.height], [120, 80]);
      expect(out.getPixel(0, 0).a, 0);
      expect(out.getPixel(50, 40).a, 255);
      expect(out.getPixel(50, 40).r, lighting ? greaterThan(70) : lessThan(70));
    });
  }

  for (final lang in ['en', 'bn', 'hi']) {
    testWidgets('Cloud workspaces, $lang', (tester) async {
      final locale = Locale(lang);
      final l10n = await AppLocalizations.delegate.load(locale);
      final tools = visionCatalog(l10n);
      const local = {
        'color_palette_extractor',
        'social_crop_advisor',
        'product_photo_enhancer',
        'lighting_fixer',
        'background_remover',
      };
      const disabled = {
        'portrait_retoucher',
        'style_transfer',
        'image_upscaler',
      };
      expect(
        tools.where((t) => local.contains(t.id)).map((t) => t.estimatedCredits),
        [0, 0, 0, 0, 0],
      );
      final cloud = tools.where(
        (t) => !local.contains(t.id) && !disabled.contains(t.id),
      );
      expect(cloud.length, 12);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final width in [360.0, 900.0]) {
        tester.view.physicalSize = Size(width, 720);
        for (final tool in cloud) {
          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: width == 360 ? ThemeData.dark() : ThemeData.light(),
                home: VisionToolScreen(key: ValueKey(tool.id), tool: tool),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(tool.title), findsWidgets);
          final action = find.text(l10n.visionRunAction);
          await tester.ensureVisible(action);
          await tester.pumpAndSettle();
          expect(
            tester.getSemantics(action).label,
            contains(l10n.visionRunAction),
          );
          await tester.tap(action);
          await tester.pumpAndSettle();
          expect(find.text(l10n.visionSelectImage), findsWidgets);
          expect(tester.takeException(), isNull, reason: tool.id);
        }
      }
    });
  }

  testWidgets('Shared result loading, error, empty, Unicode and actions', (
    tester,
  ) async {
    String? shared;
    String? saved;
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = call.arguments['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    Future<void> show({
      bool loading = false,
      String? error,
      String? body,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: VisionResultView(
                thumbnailPath: null,
                isLoading: loading,
                errorMessage: error,
                sections: [
                  if (body != null)
                    VisionResultSection(label: 'Result', body: body),
                ],
                onShare: (value) => shared = value,
                onSave: (value) => saved = value,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await show(loading: true);
    expect(find.byType(TechHubSkeleton), findsWidgets);
    await show(error: 'timeout');
    expect(find.text('timeout'), findsOneWidget);
    await show();
    expect(find.text('timeout'), findsNothing);
    expect(tester.takeException(), isNull);
    const message = 'বাংলা हिंदी';
    await show(body: message);
    expect(find.text(message), findsWidgets);
    for (final icon in [
      Icons.share_outlined,
      Icons.bookmark_add_outlined,
      Icons.copy_rounded,
    ]) {
      await tester.tap(find.byIcon(icon).first);
      await tester.pump();
    }
    for (final value in [copied, shared, saved]) {
      expect(value, contains(message));
    }
  });
}
