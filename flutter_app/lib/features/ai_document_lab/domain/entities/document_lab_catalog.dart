import 'package:flutter/foundation.dart';

/// Availability status for an AI Document Lab module or individual tool.
enum DocumentLabAvailability {
  available('available'),
  comingSoon('coming_soon'),
  disabled('disabled'),
  maintenance('maintenance');

  const DocumentLabAvailability(this.apiValue);

  final String apiValue;

  bool get isInteractive => this == DocumentLabAvailability.available;

  static DocumentLabAvailability fromApi(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'available' => DocumentLabAvailability.available,
      'disabled' => DocumentLabAvailability.disabled,
      'maintenance' => DocumentLabAvailability.maintenance,
      _ => DocumentLabAvailability.comingSoon,
    };
  }
}

/// Typed category definition for AI Document Lab.
@immutable
class DocumentLabCategory {
  const DocumentLabCategory({
    required this.categoryId,
    required this.titleKey,
    required this.descriptionKey,
    required this.iconName,
    required this.accentHex,
    required this.sortOrder,
    required this.toolCount,
  });

  final String categoryId;
  final String titleKey;
  final String descriptionKey;
  final String iconName;
  final String accentHex;
  final int sortOrder;
  final int toolCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentLabCategory &&
          categoryId == other.categoryId &&
          titleKey == other.titleKey &&
          descriptionKey == other.descriptionKey &&
          iconName == other.iconName &&
          accentHex == other.accentHex &&
          sortOrder == other.sortOrder &&
          toolCount == other.toolCount;

  @override
  int get hashCode => Object.hash(
    categoryId,
    titleKey,
    descriptionKey,
    iconName,
    accentHex,
    sortOrder,
    toolCount,
  );
}

/// Typed metadata definition for one AI Document Lab tool.
@immutable
class DocumentLabTool {
  const DocumentLabTool({
    required this.toolId,
    required this.categoryId,
    required this.titleKey,
    required this.descriptionKey,
    required this.iconName,
    required this.featureFlagKey,
    required this.availability,
    required this.isPremium,
    required this.requiresAuth,
    required this.creditConfigRef,
    required this.sortOrder,
    this.routeId,
  });

  final String toolId;
  final String categoryId;
  final String titleKey;
  final String descriptionKey;
  final String iconName;
  final String featureFlagKey;
  final DocumentLabAvailability availability;
  final bool isPremium;
  final bool requiresAuth;

  /// Reference key for server-side credit configuration (never a hardcoded price).
  final String creditConfigRef;
  final int sortOrder;

  /// Reserved route path — null until the tool workflow is actually implemented.
  final String? routeId;

  bool get canNavigate =>
      availability.isInteractive && routeId != null && routeId!.isNotEmpty;

  DocumentLabTool copyWith({
    DocumentLabAvailability? availability,
    String? routeId,
  }) {
    return DocumentLabTool(
      toolId: toolId,
      categoryId: categoryId,
      titleKey: titleKey,
      descriptionKey: descriptionKey,
      iconName: iconName,
      featureFlagKey: featureFlagKey,
      availability: availability ?? this.availability,
      isPremium: isPremium,
      requiresAuth: requiresAuth,
      creditConfigRef: creditConfigRef,
      sortOrder: sortOrder,
      routeId: routeId ?? this.routeId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocumentLabTool &&
          toolId == other.toolId &&
          categoryId == other.categoryId &&
          availability == other.availability &&
          isPremium == other.isPremium &&
          requiresAuth == other.requiresAuth &&
          routeId == other.routeId &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode => Object.hash(
    toolId,
    categoryId,
    availability,
    isPremium,
    requiresAuth,
    routeId,
    sortOrder,
  );
}

/// Complete catalog aggregate returned by the Document Lab repository.
@immutable
class DocumentLabFeaturesCatalog {
  const DocumentLabFeaturesCatalog({
    required this.moduleEnabled,
    required this.moduleFlagKey,
    required this.version,
    required this.categories,
    required this.tools,
    this.isFromRemote = false,
  });

  final bool moduleEnabled;
  final String moduleFlagKey;
  final String version;
  final List<DocumentLabCategory> categories;
  final List<DocumentLabTool> tools;
  final bool isFromRemote;

  List<DocumentLabTool> toolsForCategory(String categoryId) {
    final items = tools
        .where((tool) => tool.categoryId == categoryId)
        .toList(growable: false);
    return items;
  }

  DocumentLabCategory? categoryById(String categoryId) {
    for (final cat in categories) {
      if (cat.categoryId == categoryId) return cat;
    }
    return null;
  }

  DocumentLabTool? toolById(String toolId) {
    for (final tool in tools) {
      if (tool.toolId == toolId) return tool;
    }
    return null;
  }
}
