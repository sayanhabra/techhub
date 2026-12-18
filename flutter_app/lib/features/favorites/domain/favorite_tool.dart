import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/catalog/domain/catalog_category.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';

/// Persisted favorite tool with an offline metadata snapshot so favorites
/// remain readable offline or if removed from a future catalog update.
@immutable
class FavoriteTool {
  const FavoriteTool({
    required this.slug,
    required this.toolName,
    this.categorySlug,
    this.categoryName,
    required this.shortDescription,
    required this.iconName,
    required this.executionMode,
    required this.isPremium,
    required this.createdAt,
    this.syncStatus = RecordSyncState.localOnly,
  });

  final String slug;
  final String toolName;
  final String? categorySlug;
  final String? categoryName;
  final String shortDescription;
  final String iconName;
  final ToolExecutionMode executionMode;
  final bool isPremium;
  final DateTime createdAt;
  final RecordSyncState syncStatus;

  bool get isOfflineCapable => executionMode != ToolExecutionMode.online;

  factory FavoriteTool.fromCatalogTool(
    CatalogTool tool, {
    CatalogCategory? category,
    DateTime? createdAt,
  }) {
    return FavoriteTool(
      slug: tool.slug,
      toolName: tool.name,
      categorySlug: category?.slug,
      categoryName: category?.name,
      shortDescription: tool.shortDescription,
      iconName: tool.iconName,
      executionMode: tool.executionMode,
      isPremium: tool.isPremium,
      createdAt: (createdAt ?? DateTime.now()).toUtc(),
    );
  }
}
