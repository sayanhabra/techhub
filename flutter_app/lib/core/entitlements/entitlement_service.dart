import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/entitlements/entitlement_model.dart';
import 'package:techhub_app/core/entitlements/entitlement_repository.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';

final entitlementRepositoryProvider = Provider<EntitlementRepository>((ref) {
  return EntitlementRepository(ref.watch(dioProvider));
});

/// Keyed by authenticated user ID so entitlements never leak across accounts.
final remoteEntitlementProvider = FutureProvider.autoDispose
    .family<EntitlementModel, String>((ref, userId) async {
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(entitlementRepositoryProvider)
          .fetchCurrentEntitlements(cancelToken: cancelToken);
    });

/// Single global entitlement selector consumed by all TechHub+ features.
///
/// Fails closed to [EntitlementModel.freeFallback] when signed out, loading,
/// expired, revoked, or encountering a network error.
final entitlementProvider = Provider<EntitlementModel>((ref) {
  final auth = ref.watch(authControllerProvider);
  final userId = auth.user?.id.trim();
  if (!auth.isAuthenticated || userId == null || userId.isEmpty) {
    return EntitlementModel.freeFallback;
  }

  final remote = ref.watch(remoteEntitlementProvider(userId));
  return remote.maybeWhen(
    data: (entitlement) => entitlement,
    orElse: () => EntitlementModel.freeFallback,
  );
});

/// Global advertisement gate: disables ads only for verified premium/tester sessions.
final adsEnabledProvider = Provider<bool>((ref) {
  final appConfig = ref.watch(appConfigProvider);
  if (!appConfig.enableAds) return false;
  return ref.watch(entitlementProvider).shouldShowAds;
});
