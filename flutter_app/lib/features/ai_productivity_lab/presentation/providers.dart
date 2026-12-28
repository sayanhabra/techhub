import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/storage/app_database.dart'
    show guestOwnerUserId;
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import '../data/productivity_repository.dart';
import '../domain/productivity.dart';

final productivityOwnerProvider = Provider<String>((ref) {
  final auth = ref.watch(authControllerProvider);
  final id = auth.user?.id.trim();
  return auth.isAuthenticated && id != null && id.isNotEmpty
      ? id
      : guestOwnerUserId;
});

final productivityRepositoryProvider = Provider<ProductivityRepository>(
  (ref) => RemoteProductivityRepository(
    ProductivityDatasource(ref.watch(dioProvider)),
  ),
);

final productivityCatalogProvider =
    FutureProvider.autoDispose<ProductivityCatalog>(
      (ref) => ref.watch(productivityRepositoryProvider).catalog(),
    );

// Family keys prevent stale activity or balance flashing during account changes.
final productivityBalanceProvider = FutureProvider.autoDispose
    .family<int, String>((ref, owner) async {
      if (owner == guestOwnerUserId ||
          owner != ref.watch(productivityOwnerProvider)) {
        throw StateError('Authentication required');
      }
      final source = ref.watch(documentLabRemoteDatasourceProvider);
      return (await source.fetchCreditBalance()).totalAvailable;
    });

final productivityRecentProvider = FutureProvider.autoDispose
    .family<List<ProductivityActivity>, String>((ref, owner) async {
      if (owner == guestOwnerUserId ||
          owner != ref.watch(productivityOwnerProvider)) {
        return const [];
      }
      return ref.watch(productivityRepositoryProvider).recent();
    });

final productivityFavoritesProvider =
    NotifierProvider<ProductivityFavorites, Set<String>>(
      ProductivityFavorites.new,
    );

class ProductivityFavorites extends Notifier<Set<String>> {
  String _key(String owner) => 'productivity.favorites.v1.$owner';

  @override
  Set<String> build() {
    final owner = ref.watch(productivityOwnerProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    return Set.unmodifiable(
      (prefs.getStringList(_key(owner)) ?? const <String>[]).where(
        ProductivityTool.byId.containsKey,
      ),
    );
  }

  Future<bool> toggle(ProductivityTool tool) async {
    final owner = ref.read(productivityOwnerProvider);
    final before = state;
    final next = {...state};
    if (!next.add(tool.id)) next.remove(tool.id);
    final updated = Set<String>.unmodifiable(next);
    state = updated;
    try {
      if (await ref
          .read(sharedPreferencesProvider)
          .setStringList(_key(owner), next.toList())) {
        return true;
      }
    } catch (_) {
      // No prompt or account information in diagnostics.
    }
    if (ref.mounted &&
        owner == ref.read(productivityOwnerProvider) &&
        identical(state, updated)) {
      state = before;
    }
    return false;
  }
}

final implementedWorkspaces = planningFields.keys.toSet();

final productivityRunProvider = NotifierProvider.autoDispose
    .family<ProductivityRun, AsyncValue<ProductivityResult?>, ProductivityTool>(
      ProductivityRun.new,
    );

class ProductivityRun extends Notifier<AsyncValue<ProductivityResult?>> {
  ProductivityRun(this.tool);
  final ProductivityTool tool;
  void edit() {
    if (!state.isLoading) state = const AsyncData(null);
  }

  @override
  AsyncValue<ProductivityResult?> build() {
    ref.watch(productivityOwnerProvider);
    return const AsyncData(null);
  }

  Future<void> submit(ProductivityRequest request) async {
    if (state.isLoading) return;
    final owner = ref.read(productivityOwnerProvider);
    final catalog = ref.read(productivityCatalogProvider).asData?.value;
    if (owner == guestOwnerUserId ||
        catalog == null ||
        !implementedWorkspaces.contains(request.tool)) {
      throw StateError('Unavailable workspace');
    }
    final config = catalog.tools.singleWhere((c) => c.tool == request.tool);
    if (!config.available ||
        config.credits != request.expectedCredits ||
        (config.premiumOnly &&
            !ref.read(documentLabPremiumInfoProvider).isPremiumUser) ||
        request.tool != tool ||
        request.length > config.effectiveLimit(catalog.inputLimit)) {
      throw StateError('Invalid request');
    }
    state = const AsyncLoading();
    try {
      final result = await ref
          .read(productivityRepositoryProvider)
          .generate(request);
      if (ref.mounted && ref.read(productivityOwnerProvider) == owner) {
        state = AsyncData(result);
      }
    } catch (error) {
      if (ref.mounted && ref.read(productivityOwnerProvider) == owner) {
        final status = error is DioException
            ? error.response?.statusCode
            : null;
        state = AsyncError(status ?? 0, StackTrace.current);
      }
    } finally {
      if (ref.mounted && ref.read(productivityOwnerProvider) == owner) {
        ref.invalidate(productivityBalanceProvider(owner));
        ref.invalidate(documentLabCreditBalanceProvider);
        ref.invalidate(productivityRecentProvider(owner));
      }
    }
  }
}
