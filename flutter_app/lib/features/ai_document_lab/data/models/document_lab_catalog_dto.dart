import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';

/// DTO mapper for `GET /api/v1/ai/document/features`.
abstract final class DocumentLabCatalogDto {
  static DocumentLabFeaturesCatalog fromJson(Map<String, dynamic> json) {
    final rawCategories = json['categories'];
    final rawTools = json['tools'];

    final categories = <DocumentLabCategory>[
      if (rawCategories is List)
        for (final entry in rawCategories)
          if (entry is Map)
            _categoryFromJson(Map<String, dynamic>.from(entry)),
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final tools = <DocumentLabTool>[
      if (rawTools is List)
        for (final entry in rawTools)
          if (entry is Map) _toolFromJson(Map<String, dynamic>.from(entry)),
    ]..sort((a, b) {
        final catCompare = a.categoryId.compareTo(b.categoryId);
        if (catCompare != 0) return catCompare;
        return a.sortOrder.compareTo(b.sortOrder);
      });

    return DocumentLabFeaturesCatalog(
      moduleEnabled: json['module_enabled'] as bool? ?? true,
      moduleFlagKey:
          json['module_flag_key'] as String? ?? 'ai_document_lab_enabled',
      version: json['version'] as String? ?? '14.1.0',
      categories: List<DocumentLabCategory>.unmodifiable(categories),
      tools: List<DocumentLabTool>.unmodifiable(tools),
      isFromRemote: true,
    );
  }

  static DocumentLabCategory _categoryFromJson(Map<String, dynamic> json) {
    return DocumentLabCategory(
      categoryId: json['category_id'] as String? ?? '',
      titleKey: json['title_key'] as String? ?? '',
      descriptionKey: json['description_key'] as String? ?? '',
      iconName: json['icon_name'] as String? ?? 'ai_document_assistant',
      accentHex: json['accent_hex'] as String? ?? '#243B80',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      toolCount: (json['tool_count'] as num?)?.toInt() ?? 0,
    );
  }

  static DocumentLabTool _toolFromJson(Map<String, dynamic> json) {
    return DocumentLabTool(
      toolId: json['tool_id'] as String? ?? '',
      categoryId: json['category_id'] as String? ?? '',
      titleKey: json['title_key'] as String? ?? '',
      descriptionKey: json['description_key'] as String? ?? '',
      iconName: json['icon_name'] as String? ?? 'ai_document_assistant',
      featureFlagKey: json['feature_flag_key'] as String? ?? '',
      availability: DocumentLabAvailability.fromApi(
        json['availability'] as String?,
      ),
      isPremium: json['is_premium'] as bool? ?? false,
      requiresAuth: json['requires_auth'] as bool? ?? true,
      creditConfigRef: json['credit_config_ref'] as String? ?? '',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      routeId: json['route_id'] as String?,
    );
  }
}
