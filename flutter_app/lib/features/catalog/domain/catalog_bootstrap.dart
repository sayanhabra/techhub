import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';
import 'package:techhub_app/features/catalog/domain/catalog_category.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';

part 'catalog_bootstrap.freezed.dart';

/// Domain aggregate for `/api/v1/catalog/bootstrap`.
@freezed
abstract class CatalogBootstrap with _$CatalogBootstrap {
  const CatalogBootstrap._();

  const factory CatalogBootstrap({
    required List<CatalogCategory> categories,
    required List<CatalogTool> tools,
    required Map<String, bool> featureFlags,
    required Map<String, String> themePalette,
  }) = _CatalogBootstrap;

  List<CatalogTool> get featuredTools =>
      tools.where((tool) => tool.isFeatured).toList(growable: false);

  /// Active tools ordered by backend `sort_order` (non-featured first if featured
  /// section is shown, or all tools when none are marked featured).
  List<CatalogTool> get popularOrderedTools {
    final nonFeatured = tools
        .where((tool) => !tool.isFeatured)
        .toList(growable: false);
    if (nonFeatured.isNotEmpty) return nonFeatured;
    return tools;
  }

  int toolCountForCategory(String categoryId) {
    return tools.where((tool) => tool.categoryId == categoryId).length;
  }

  CatalogCategory? categoryById(String categoryId) {
    for (final cat in categories) {
      if (cat.id == categoryId) return cat;
    }
    return null;
  }

  CatalogTool? findToolBySlug(String slug) {
    for (final tool in tools) {
      if (tool.slug == slug) return tool;
    }
    return null;
  }

  factory CatalogBootstrap.fromDto(CatalogBootstrapDto dto) => CatalogBootstrap(
    categories: dto.categories
        .where((c) => c.isActive)
        .map(CatalogCategory.fromDto)
        .toList(growable: false),
    tools: dto.tools
        .where((t) => t.isActive)
        .map(CatalogTool.fromDto)
        .toList(growable: false),
    featureFlags: {
      for (final entry in dto.featureFlags.entries)
        entry.key: entry.value.isEnabled,
    },
    themePalette: dto.themePalette,
  );
}
