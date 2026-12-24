import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';

/// Immutable UI state for the AI Document Lab dashboard.
@immutable
class DocumentLabDashboardState {
  const DocumentLabDashboardState({
    this.catalog,
    this.selectedCategoryId,
    this.isLoading = false,
    this.isRefreshing = false,
    this.isOfflineFallback = false,
    this.errorMessage,
  });

  final DocumentLabFeaturesCatalog? catalog;
  final String? selectedCategoryId;
  final bool isLoading;
  final bool isRefreshing;
  final bool isOfflineFallback;
  final String? errorMessage;

  List<DocumentLabCategory> get categories =>
      catalog?.categories ?? const <DocumentLabCategory>[];

  List<DocumentLabTool> get visibleTools {
    final currentCatalog = catalog;
    if (currentCatalog == null) return const <DocumentLabTool>[];
    if (selectedCategoryId == null || selectedCategoryId!.isEmpty) {
      return currentCatalog.tools;
    }
    return currentCatalog.toolsForCategory(selectedCategoryId!);
  }

  bool get moduleEnabled => catalog?.moduleEnabled ?? true;

  DocumentLabDashboardState copyWith({
    DocumentLabFeaturesCatalog? catalog,
    String? selectedCategoryId,
    bool clearSelectedCategory = false,
    bool? isLoading,
    bool? isRefreshing,
    bool? isOfflineFallback,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DocumentLabDashboardState(
      catalog: catalog ?? this.catalog,
      selectedCategoryId: clearSelectedCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isOfflineFallback: isOfflineFallback ?? this.isOfflineFallback,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
