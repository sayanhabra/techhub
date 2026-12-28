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

  /// Active, non-removed categories that contain at least one available tool,
  /// preserving catalog sort order.
  List<CatalogCategory> get availableCategories {
    return categories
        .where(
          (c) =>
              c.isActive &&
              !removedCategorySlugs.contains(c.slug) &&
              toolCountForCategory(c.id) > 0,
        )
        .toList(growable: false)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  CatalogCategory? categoryBySlug(String slug) {
    for (final cat in availableCategories) {
      if (cat.slug == slug) return cat;
    }
    return null;
  }

  List<CatalogTool> toolsForCategory(String categoryId) {
    return tools
        .where((tool) => tool.categoryId == categoryId && tool.isActive)
        .toList(growable: false)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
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

  /// Permanently removed categories (excluded even from older backends/caches).
  static const Set<String> removedCategorySlugs = {
    'recovery-assistant',
    'entertainment',
    'offers-recharge',
  };

  /// Permanently removed standalone tool slugs (preserves PDF/Document/Writing labs).
  static const Set<String> removedToolSlugs = {
    'ai-summarizer',
  };

  factory CatalogBootstrap.fromDto(CatalogBootstrapDto dto) {
    final activeCategories = dto.categories
        .where((c) => c.isActive && !removedCategorySlugs.contains(c.slug))
        .map(CatalogCategory.fromDto)
        .toList(growable: false);
    final allowedCategoryIds = activeCategories.map((c) => c.id).toSet();
    final activeTools = dto.tools
        .where(
          (t) =>
              t.isActive &&
              !removedToolSlugs.contains(t.slug) &&
              allowedCategoryIds.contains(t.categoryId),
        )
        .map(CatalogTool.fromDto)
        .toList(growable: false);
    return CatalogBootstrap(
      categories: activeCategories,
      tools: activeTools,
      featureFlags: {
        for (final entry in dto.featureFlags.entries)
          entry.key: entry.value.isEnabled,
      },
      themePalette: dto.themePalette,
    );
  }
}
