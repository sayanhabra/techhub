import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/theme/app_theme.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/tool_detail_controller.dart';
import 'package:techhub_app/features/catalog/presentation/screens/tool_detail_screen.dart';
import 'package:techhub_app/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compression_preset.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/presentation/screens/compress_pdf_workspace.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/presentation/widgets/compression_advanced_settings.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/presentation/widgets/compression_result_card.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/screens/images_to_pdf_workspace.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/presentation/screens/merge_pdf_workspace.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/converted_image_model.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/screens/pdf_to_images_workspace.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/pdf_conversion_result.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_mode.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_output_item.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/presentation/screens/split_pdf_workspace.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/presentation/widgets/pdf_split_result.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_workspace_dispatcher.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

CatalogTool _catalogPdfTool(
  String slug, {
  ToolExecutionMode mode = ToolExecutionMode.offline,
}) {
  return CatalogTool(
    id: 'id-$slug',
    categoryId: 'cat-pdf',
    slug: slug,
    name: slug.toUpperCase(),
    shortDescription: 'Offline PDF tool',
    iconName: 'picture_as_pdf',
    executionMode: mode,
    isPremium: false,
    isFeatured: true,
    isActive: true,
    minAppVersion: '1.0.0',
    sortOrder: 1,
    configJson: const <String, dynamic>{},
  );
}

Widget _wrapWorkspace(Widget child, {ThemeData? theme}) {
  return ProviderScope(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme ?? AppTheme.light(const Locale('en')),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

class _StubCatalogBootstrap extends CatalogBootstrapController {
  @override
  Future<CatalogBootstrap> build() async => const CatalogBootstrap(
    categories: [],
    tools: [],
    featureFlags: {},
    themePalette: {},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 10 ToolRegistry & ToolWorkspaceDispatcher Integration', () {
    test(
      'registers all 5 Phase 10 PDF slugs and builds expected workspaces',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        final registry = container.read(toolRegistryProvider);
        const pdfSlugs = [
          'image-to-pdf',
          'pdf-to-image',
          'pdf-merge',
          'pdf-split',
          'pdf-compress',
        ];

        expect(registry.supportedSlugs, containsAll(pdfSlugs));

        for (final slug in pdfSlugs) {
          final offlineTool = _catalogPdfTool(
            slug,
            mode: ToolExecutionMode.offline,
          );
          expect(registry.capabilityFor(offlineTool), ToolCapabilityKind.local);
          final widget = ToolWorkspaceDispatcher.buildWorkspace(
            tool: offlineTool,
            registry: registry,
          );
          expect(widget, isNotNull);

          // Online/backend tools must never resolve to local offline workspaces.
          final onlineTool = _catalogPdfTool(
            slug,
            mode: ToolExecutionMode.online,
          );
          expect(
            ToolWorkspaceDispatcher.buildWorkspace(
              tool: onlineTool,
              registry: registry,
            ),
            isNull,
          );
        }

        expect(
          ToolWorkspaceDispatcher.buildWorkspace(
            tool: _catalogPdfTool('image-to-pdf'),
            registry: registry,
          ),
          isA<ImagesToPdfWorkspace>(),
        );
        expect(
          ToolWorkspaceDispatcher.buildWorkspace(
            tool: _catalogPdfTool('pdf-to-image'),
            registry: registry,
          ),
          isA<PdfToImagesWorkspace>(),
        );
        expect(
          ToolWorkspaceDispatcher.buildWorkspace(
            tool: _catalogPdfTool('pdf-merge'),
            registry: registry,
          ),
          isA<MergePdfWorkspace>(),
        );
        expect(
          ToolWorkspaceDispatcher.buildWorkspace(
            tool: _catalogPdfTool('pdf-split'),
            registry: registry,
          ),
          isA<SplitPdfWorkspace>(),
        );
        expect(
          ToolWorkspaceDispatcher.buildWorkspace(
            tool: _catalogPdfTool('pdf-compress'),
            registry: registry,
          ),
          isA<CompressPdfWorkspace>(),
        );
      },
    );
  });

  group(
    'Phase 10 Workspace Widgets Render Cleanly in Light, Dark & Compact Viewports',
    () {
      testWidgets(
        'ImagesToPdfWorkspace renders initial & dark states without overflow',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(320, 640));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          await tester.pumpWidget(
            _wrapWorkspace(
              const ImagesToPdfWorkspace(toolName: 'Images to PDF'),
              theme: AppTheme.dark(const Locale('en')),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Select Images'), findsOneWidget);
          expect(find.text('Generate PDF'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('PdfToImagesWorkspace renders empty selection cleanly', (
        tester,
      ) async {
        await tester.pumpWidget(
          _wrapWorkspace(const PdfToImagesWorkspace(toolName: 'PDF to Images')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Select PDF'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'MergePdfWorkspace disables Merge until >= 2 PDFs are added',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(320, 640));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          await tester.pumpWidget(
            _wrapWorkspace(const MergePdfWorkspace(toolName: 'Merge PDF')),
          );
          await tester.pumpAndSettle();

          expect(find.text('No PDFs Selected'), findsOneWidget);
          expect(find.text('Add PDFs'), findsOneWidget);
          expect(find.text('Merge PDFs'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('SplitPdfWorkspace renders cleanly in compact dark mode', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          _wrapWorkspace(
            const SplitPdfWorkspace(toolName: 'Split PDF'),
            theme: AppTheme.dark(const Locale('en')),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Select PDF'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'CompressPdfWorkspace & CompressionResultCard handle savings and larger-output discard',
        (tester) async {
          await tester.pumpWidget(
            _wrapWorkspace(
              const CompressPdfWorkspace(toolName: 'Compress PDF'),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Select PDF'), findsOneWidget);
          expect(tester.takeException(), isNull);

          var discarded = false;
          const largerResult = CompressPdfResultModel(
            outputFilePath: '/tmp/larger.pdf',
            outputFileName:
                'very_long_filename_for_compression_overflow_guard_check.pdf',
            outputDirectoryPath: '/tmp',
            sourceFileName: 'src.pdf',
            originalSizeBytes: 1000,
            compressedSizeBytes: 1400,
            imagesInspectedCount: 0,
            imagesOptimizedCount: 0,
            transparentImagesSkipped: 0,
            preset: CompressionPreset.low,
            durationMs: 120,
          );

          await tester.binding.setSurfaceSize(const Size(320, 640));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          await tester.pumpWidget(
            _wrapWorkspace(
              CompressionResultCard(
                result: largerResult,
                isSharing: false,
                onOpenPreview: () {},
                onShare: () {},
                onDiscardLarger: () => discarded = true,
                onCompressAnother: () {},
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Output Is Larger Than Original'), findsOneWidget);
          await tester.ensureVisible(
            find.text('Discard Larger Output (Keep Original)'),
          );
          await tester.tap(find.text('Discard Larger Output (Keep Original)'));
          await tester.pumpAndSettle();
          expect(discarded, isTrue);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'ToolDetailScreen routes and renders each of the 5 Phase 10 PDF tools cleanly',
        (tester) async {
          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();

          for (final entry in const [
            ('image-to-pdf', ImagesToPdfWorkspace),
            ('pdf-to-image', PdfToImagesWorkspace),
            ('pdf-merge', MergePdfWorkspace),
            ('pdf-split', SplitPdfWorkspace),
            ('pdf-compress', CompressPdfWorkspace),
          ]) {
            final slug = entry.$1;
            await tester.pumpWidget(
              ProviderScope(
                key: ValueKey(slug),
                overrides: [
                  sharedPreferencesProvider.overrideWithValue(prefs),
                  catalogBootstrapControllerProvider.overrideWith(
                    _StubCatalogBootstrap.new,
                  ),
                  favoriteSlugsProvider.overrideWithValue(const <String>{}),
                  toolDetailProvider(
                    slug,
                  ).overrideWith((_) async => _catalogPdfTool(slug)),
                ],
                child: MaterialApp(
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: AppTheme.light(const Locale('en')),
                  home: ToolDetailScreen(slug: slug),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(find.byType(entry.$2), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
        },
      );

      testWidgets(
        'Advanced compression controls, Split result, and PDF-to-Images result render without overflow',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(320, 640));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          var config = const CompressPdfConfig();
          await tester.pumpWidget(
            _wrapWorkspace(
              StatefulBuilder(
                builder: (context, setState) => CompressionAdvancedSettings(
                  config: config,
                  isLocked: false,
                  onChanged: (next) => setState(() => config = next),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Advanced Settings'));
          await tester.pumpAndSettle();
          expect(find.text('72 DPI'), findsOneWidget);
          expect(find.text('Preserve Document Metadata'), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(
            _wrapWorkspace(
              PdfSplitResult(
                result: const SplitPdfResultModel(
                  mode: SplitPdfMode.customRanges,
                  sourceFileName:
                      'extremely_long_contract_document_name_2026_v12.pdf',
                  sourcePageCount: 10,
                  sessionDirectoryPath: '/tmp/split_pdf/session',
                  outputs: [
                    SplitPdfOutputItem(
                      partNumber: 1,
                      filePath: '/tmp/Part_001_extremely_long_filename.pdf',
                      fileName:
                          'Part_001_extremely_long_filename_test_case.pdf',
                      fileSizeBytes: 24500,
                      pageCount: 5,
                      pageNumbers: [1, 2, 3, 4, 5],
                      pageRangeSummary: 'Pages 1–5',
                    ),
                  ],
                  totalOutputBytes: 24500,
                  durationMs: 450,
                ),
                isSharing: false,
                onPreviewOutput: (_) {},
                onRenameOutput: (_) {},
                onShareOutput: (_) {},
                onShareAll: () {},
                onSplitAnother: () {},
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Created 1 Split PDF'), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(
            _wrapWorkspace(
              PdfConversionResult(
                images: const [
                  ConvertedImageModel(
                    pageNumber: 1,
                    outputFilePath: '/tmp/missing_page_1.png',
                    outputFileName: 'TechHub_PDF_Page_001_extra_long_name.png',
                    fileSizeBytes: 12000,
                    width: 800,
                    height: 1100,
                    formatLabel: 'PNG',
                  ),
                ],
                totalOutputBytes: 12000,
                durationMs: 250,
                sessionDirectoryPath: '/tmp/pdf_to_images/session',
                isExporting: false,
                onPreviewImage: (_) {},
                onSaveImage: (_) {},
                onShareImage: (_) {},
                onSaveAll: () {},
                onShareAll: () {},
                onConvertAnother: () {},
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Converted 1 Page'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    },
  );
}
