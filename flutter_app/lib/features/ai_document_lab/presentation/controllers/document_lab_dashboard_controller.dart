import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_dashboard_state.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';

/// Controller managing AI Document Lab dashboard catalog state, category
/// filtering, and pull-to-refresh without placing networking inside widgets.
class DocumentLabDashboardController
    extends Notifier<DocumentLabDashboardState> {
  @override
  DocumentLabDashboardState build() {
    final localCatalog = ref.read(documentLabRepositoryProvider).getLocalCatalog();
    Future.microtask(() => loadCatalog());
    return DocumentLabDashboardState(
      catalog: localCatalog,
      isLoading: true,
      isOfflineFallback: true,
    );
  }

  Future<void> loadCatalog({bool forceRefresh = false}) async {
    if (!ref.mounted) return;
    final repo = ref.read(documentLabRepositoryProvider);

    state = state.copyWith(
      isLoading: state.catalog == null,
      isRefreshing: forceRefresh,
      clearError: true,
    );

    try {
      final catalog = await repo.loadCatalog(forceRefresh: forceRefresh);
      if (!ref.mounted) return;
      state = state.copyWith(
        catalog: catalog,
        isLoading: false,
        isRefreshing: false,
        isOfflineFallback: !catalog.isFromRemote,
        clearError: true,
      );
    } catch (error) {
      if (!ref.mounted) return;
      final message = error is ApiException ? error.message : null;
      state = state.copyWith(
        catalog: state.catalog ?? repo.getLocalCatalog(),
        isLoading: false,
        isRefreshing: false,
        isOfflineFallback: true,
        errorMessage: message,
      );
    }
  }

  Future<void> refresh() async {
    ref.invalidate(documentLabCreditBalanceProvider);
    await loadCatalog(forceRefresh: true);
  }

  void selectCategory(String? categoryId) {
    if (categoryId == null ||
        categoryId.isEmpty ||
        categoryId == state.selectedCategoryId) {
      state = state.copyWith(clearSelectedCategory: true);
      return;
    }
    state = state.copyWith(selectedCategoryId: categoryId);
  }
}

final documentLabDashboardControllerProvider =
    NotifierProvider<DocumentLabDashboardController, DocumentLabDashboardState>(
      DocumentLabDashboardController.new,
    );
