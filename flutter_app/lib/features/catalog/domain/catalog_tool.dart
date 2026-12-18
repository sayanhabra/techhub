import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';

part 'catalog_tool.freezed.dart';

/// Execution modes returned by the backend `ToolOut.execution_mode` field.
enum ToolExecutionMode {
  offline,
  online,
  hybrid;

  static ToolExecutionMode fromApi(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'online' => ToolExecutionMode.online,
      'hybrid' => ToolExecutionMode.hybrid,
      _ => ToolExecutionMode.offline,
    };
  }
}

/// Domain entity representing an active utility tool from the backend catalog.
@freezed
abstract class CatalogTool with _$CatalogTool {
  const CatalogTool._();

  const factory CatalogTool({
    required String id,
    required String categoryId,
    required String slug,
    required String name,
    required String shortDescription,
    required String iconName,
    required ToolExecutionMode executionMode,
    required bool isPremium,
    required bool isFeatured,
    required bool isActive,
    required String minAppVersion,
    required int sortOrder,
    required Map<String, dynamic> configJson,
  }) = _CatalogTool;

  bool get isOfflineCapable => executionMode != ToolExecutionMode.online;

  factory CatalogTool.fromDto(CatalogToolDto dto) => CatalogTool(
    id: dto.id,
    categoryId: dto.categoryId,
    slug: dto.slug,
    name: dto.name,
    shortDescription: dto.shortDescription,
    iconName: dto.iconName,
    executionMode: ToolExecutionMode.fromApi(dto.executionMode),
    isPremium: dto.isPremium,
    isFeatured: dto.isFeatured,
    isActive: dto.isActive,
    minAppVersion: dto.minAppVersion,
    sortOrder: dto.sortOrder,
    configJson: dto.configJson,
  );
}
