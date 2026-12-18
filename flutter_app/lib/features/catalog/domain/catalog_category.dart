import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';

part 'catalog_category.freezed.dart';

/// Domain entity representing an active backend utility category.
@freezed
abstract class CatalogCategory with _$CatalogCategory {
  const factory CatalogCategory({
    required String id,
    required String slug,
    required String name,
    required String description,
    required String iconName,
    required String accentHex,
    required int sortOrder,
    required bool isActive,
  }) = _CatalogCategory;

  factory CatalogCategory.fromDto(CatalogCategoryDto dto) => CatalogCategory(
    id: dto.id,
    slug: dto.slug,
    name: dto.name,
    description: dto.description,
    iconName: dto.iconName,
    accentHex: dto.accentHex,
    sortOrder: dto.sortOrder,
    isActive: dto.isActive,
  );
}
