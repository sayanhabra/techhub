import 'package:flutter/material.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/image_tools/background_remover/data/services/background_remover_executor.dart';
import 'package:techhub_app/features/image_tools/background_remover/presentation/screens/background_remover_screen.dart';
import 'package:techhub_app/features/image_tools/editor/data/services/image_editor_executor.dart';
import 'package:techhub_app/features/image_tools/editor/presentation/screens/image_editor_screen.dart';
import 'package:techhub_app/features/image_tools/passport_photo/data/services/passport_photo_executor.dart';
import 'package:techhub_app/features/image_tools/passport_photo/presentation/screens/passport_photo_screen.dart';
import 'package:techhub_app/features/image_tools/compressor/presentation/screens/image_compressor_screen.dart';
import 'package:techhub_app/features/image_tools/converter/data/services/image_converter_executor.dart';
import 'package:techhub_app/features/image_tools/converter/presentation/screens/image_converter_screen.dart';
import 'package:techhub_app/features/image_tools/crop/data/services/image_crop_executor.dart';
import 'package:techhub_app/features/image_tools/crop/presentation/screens/image_crop_screen.dart';
import 'package:techhub_app/features/image_tools/resizer/data/services/image_resizer_executor.dart';
import 'package:techhub_app/features/image_tools/resizer/presentation/screens/image_resizer_screen.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/data/compress_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/presentation/screens/compress_pdf_workspace.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/data/images_to_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/screens/images_to_pdf_workspace.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/data/merge_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/presentation/screens/merge_pdf_workspace.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/data/pdf_to_images_executor.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/screens/pdf_to_images_workspace.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/data/split_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/presentation/screens/split_pdf_workspace.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_generator_executor.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_scanner_executor.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_generator_executor.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_history_executor.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_scanner_executor.dart';
import 'package:techhub_app/features/qr_barcode/presentation/screens/barcode_generator_screen.dart';
import 'package:techhub_app/features/qr_barcode/presentation/screens/qr_barcode_history_screen.dart';
import 'package:techhub_app/features/qr_barcode/presentation/screens/qr_generator_screen.dart';
import 'package:techhub_app/features/qr_barcode/presentation/screens/qr_scanner_screen.dart';
import 'package:techhub_app/features/tools/data/executors/digital_notes_executor.dart';
import 'package:techhub_app/features/tools/data/executors/gst_calculator_executor.dart';
import 'package:techhub_app/features/tools/data/executors/image_compress_executor.dart';
import 'package:techhub_app/features/tools/data/executors/upi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/executors/wifi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/tool_registry.dart';
import 'package:techhub_app/features/tools/presentation/widgets/digital_notes_workspace.dart';
import 'package:techhub_app/features/tools/presentation/widgets/gst_calculator_workspace.dart';
import 'package:techhub_app/features/tools/presentation/widgets/upi_qr_workspace.dart';
import 'package:techhub_app/features/tools/presentation/widgets/wifi_qr_workspace.dart';

/// Maps a verified, registry-approved [CatalogTool] to its interactive workspace.
///
/// Returns `null` when [registry.resolveForTool(tool)] rejects the tool
/// (e.g., backend-only or unimplemented utility).
abstract final class ToolWorkspaceDispatcher {
  static Widget? buildWorkspace({
    required CatalogTool tool,
    required ToolRegistry registry,
  }) {
    final executor = registry.resolveForTool(tool);
    if (executor == null) return null;

    return switch (executor.slug) {
      GstCalculatorExecutor.toolSlug => GstCalculatorWorkspace(
        toolName: tool.name,
      ),
      UpiQrExecutor.toolSlug => UpiQrWorkspace(toolName: tool.name),
      WifiQrExecutor.toolSlug => WifiQrWorkspace(toolName: tool.name),
      DigitalNotesExecutor.toolSlug => DigitalNotesWorkspace(
        toolName: tool.name,
      ),
      ImageCompressExecutor.toolSlug => ImageCompressorScreen(
        toolName: tool.name,
      ),
      ImageResizerExecutor.toolSlug => ImageResizerScreen(
        toolName: tool.name,
      ),
      ImageConverterExecutor.toolSlug => ImageConverterScreen(
        toolName: tool.name,
      ),
      ImageCropExecutor.toolSlug => ImageCropScreen(
        toolName: tool.name,
      ),
      BackgroundRemoverExecutor.toolSlug => BackgroundRemoverScreen(
        toolName: tool.name,
      ),
      ImageEditorExecutor.toolSlug => ImageEditorScreen(
        toolName: tool.name,
      ),
      PassportPhotoExecutor.toolSlug => PassportPhotoScreen(
        toolName: tool.name,
      ),
      QrGeneratorExecutor.toolSlug => QrGeneratorScreen(
        toolName: tool.name,
      ),
      QrScannerExecutor.toolSlug => QrScannerScreen(
        toolName: tool.name,
      ),
      BarcodeGeneratorExecutor.toolSlug => BarcodeGeneratorScreen(
        toolName: tool.name,
      ),
      BarcodeScannerExecutor.toolSlug => QrScannerScreen(
        toolName: tool.name,
        isBarcodeMode: true,
      ),
      QrHistoryExecutor.toolSlug => const QrBarcodeHistoryScreen(
        embedded: true,
      ),
      ImagesToPdfExecutor.toolSlug => ImagesToPdfWorkspace(toolName: tool.name),
      PdfToImagesExecutor.toolSlug => PdfToImagesWorkspace(toolName: tool.name),
      MergePdfExecutor.toolSlug => MergePdfWorkspace(toolName: tool.name),
      SplitPdfExecutor.toolSlug => SplitPdfWorkspace(toolName: tool.name),
      CompressPdfExecutor.toolSlug => CompressPdfWorkspace(toolName: tool.name),
      _ => null,
    };
  }
}
