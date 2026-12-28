import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/ai_document_lab/data/datasources/document_lab_local_catalog.dart';
import 'package:techhub_app/features/ai_document_lab/data/datasources/document_lab_remote_datasource.dart';
import 'package:techhub_app/features/ai_document_lab/data/repositories/document_lab_repository_impl.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_activity.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';
import 'package:techhub_app/features/ai_document_lab/domain/repositories/document_lab_repository.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/document_lab_dashboard_controller.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';

/// Remote datasource provider reusing existing [dioProvider].
final documentLabRemoteDatasourceProvider =
    Provider<DocumentLabRemoteDatasource>((ref) {
      return DocumentLabRemoteDatasource(ref.watch(dioProvider));
    });

/// Repository provider merging backend availability with existing catalog feature flags.
final documentLabRepositoryProvider = Provider<DocumentLabRepository>((ref) {
  return DocumentLabRepositoryImpl(
    remoteDatasource: ref.watch(documentLabRemoteDatasourceProvider),
    readGlobalFeatureFlags: () =>
        ref.read(catalogBootstrapControllerProvider).value?.featureFlags ??
        const <String, bool>{},
  );
});

/// Read-only module enabled flag resolved from global catalog flags.
final documentLabModuleEnabledProvider = Provider<bool>((ref) {
  final flags =
      ref.watch(catalogBootstrapControllerProvider).value?.featureFlags ??
      const <String, bool>{};
  return flags[DocumentLabLocalCatalog.moduleFlagKey] ?? true;
});

/// Read-only subscription/premium readiness derived from central [entitlementProvider]
/// (which resolves active internal testers, existing subscriptions, and free users).
///
/// Zero hardcoded prices or duplicate subscription state.
final documentLabPremiumInfoProvider =
    Provider<({bool isPremiumUser, bool subscriptionsEnabled})>((ref) {
      final entitlement = ref.watch(entitlementProvider);
      final userIsPremium = ref.watch(
        authControllerProvider.select((s) => s.user?.isPremium ?? false),
      );
      final flags =
          ref.watch(catalogBootstrapControllerProvider).value?.featureFlags ??
          const <String, bool>{};
      return (
        isPremiumUser: entitlement.premiumEnabled || userIsPremium,
        subscriptionsEnabled: flags['subscriptions_enabled'] ?? false,
      );
    });

/// Reuses the existing authenticated `/api/v1/ai/credits` endpoint.
/// Returns `null` when signed out or unreachable so dashboard never fails on credits.
final documentLabCreditBalanceProvider =
    FutureProvider<DocumentLabCreditSummary?>((ref) async {
      final isAuthenticated = ref.watch(
        authControllerProvider.select((s) => s.isAuthenticated),
      );
      if (!isAuthenticated) return null;

      try {
        return await ref
            .watch(documentLabRemoteDatasourceProvider)
            .fetchCreditBalance();
      } catch (_) {
        return null;
      }
    });

/// Real persisted activity projected strictly from existing Drift tool history.
/// Never generates fake documents, scores, or placeholder entries.
final documentLabRecentActivityProvider =
    Provider<List<DocumentLabActivityItem>>((ref) {
      final recent =
          ref.watch(recentToolsListProvider).asData?.value ?? const [];
      return recent
          .where(
            (entry) =>
                DocumentLabLocalCatalog.allToolIds.contains(entry.slug) ||
                entry.slug.startsWith('ai-doc-'),
          )
          .take(5)
          .map(
            (entry) => DocumentLabActivityItem(
              toolId: entry.slug,
              toolName: entry.toolName,
              lastSummary: entry.lastSummary,
              lastUsedAt: entry.lastUsedAt,
              executionCount: entry.executionCount,
              categoryName: entry.categoryName,
            ),
          )
          .toList(growable: false);
    });

/// Convenience selector exposing the live merged availability of a planned tool.
final documentLabToolAvailabilityProvider =
    Provider.family<DocumentLabAvailability, String>((ref, toolId) {
      final catalog = ref.watch(
        documentLabDashboardControllerProvider.select((s) => s.catalog),
      );
      return catalog?.toolById(toolId)?.availability ??
          DocumentLabAvailability.comingSoon;
    });
