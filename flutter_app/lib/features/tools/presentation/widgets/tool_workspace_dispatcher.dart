import 'package:flutter/material.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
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
      _ => null,
    };
  }
}
