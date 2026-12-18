import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Central registry mapping verified backend catalog slugs to local executors.
class ToolRegistry {
  ToolRegistry(Iterable<BaseToolExecutor> executors)
    : _executors = {for (final executor in executors) executor.slug: executor};

  final Map<String, BaseToolExecutor> _executors;

  List<String> get supportedSlugs => List<String>.unmodifiable(_executors.keys);

  /// Classifies a catalog tool strictly using its backend `execution_mode`
  /// and whether a local executor exists for its exact slug.
  ToolCapabilityKind capabilityFor(CatalogTool tool) {
    if (tool.executionMode == ToolExecutionMode.online) {
      return ToolCapabilityKind.backend;
    }

    final executor = _executors[tool.slug];
    if (executor == null) {
      return ToolCapabilityKind.unsupported;
    }

    if (tool.executionMode == ToolExecutionMode.hybrid ||
        executor.capabilityKind == ToolCapabilityKind.hybrid) {
      return ToolCapabilityKind.hybrid;
    }

    return ToolCapabilityKind.local;
  }

  /// Resolves a registered executor ONLY when [tool] is permitted for local execution.
  BaseToolExecutor? resolveForTool(CatalogTool tool) {
    final capability = capabilityFor(tool);
    if (capability != ToolCapabilityKind.local &&
        capability != ToolCapabilityKind.hybrid) {
      return null;
    }
    return _executors[tool.slug];
  }

  /// Looks up a registered local executor directly by exact catalog slug.
  BaseToolExecutor? resolveBySlug(String slug) {
    return _executors[slug];
  }

  bool isSupportedLocally(CatalogTool tool) => resolveForTool(tool) != null;
}
