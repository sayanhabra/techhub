import 'package:flutter/material.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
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
import 'package:techhub_app/features/tools/data/executors/digital_notes_executor.dart';
import 'package:techhub_app/features/tools/data/executors/gst_calculator_executor.dart';
import 'package:techhub_app/features/tools/data/executors/image_compress_executor.dart';
import 'package:techhub_app/features/tools/data/executors/upi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/executors/wifi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/tool_registry.dart';
import 'package:techhub_app/features/tools/presentation/widgets/digital_notes_workspace.dart';
import 'package:techhub_app/features/tools/presentation/widgets/gst_calculator_workspace.dart';
import 'package:techhub_app/features/tools/presentation/widgets/image_compress_workspace.dart';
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
      ImageCompressExecutor.toolSlug => ImageCompressWorkspace(
        toolName: tool.name,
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
