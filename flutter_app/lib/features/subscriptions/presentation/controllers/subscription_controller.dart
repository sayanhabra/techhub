import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/subscriptions/data/billing_store_client.dart';
import 'package:techhub_app/features/subscriptions/data/google_play_billing_store_client.dart';
import 'package:techhub_app/features/subscriptions/data/subscription_repository.dart';
import 'package:techhub_app/features/subscriptions/domain/subscription_models.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return SubscriptionRepository(ref.watch(dioProvider));
});

final billingStoreClientProvider = Provider<BillingStoreClient>((ref) {
  final BillingStoreClient client =
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? GooglePlayBillingStoreClient()
      : UnavailableBillingStoreClient();
  ref.onDispose(() => unawaited(client.dispose()));
  return client;
});

enum SubscriptionUiPhase {
  loading,
  ready,
  storeUnavailable,
  purchasePending,
  verifying,
  error,
}

@immutable
class SubscriptionUiState {
  const SubscriptionUiState({
    this.phase = SubscriptionUiPhase.loading,
    this.plans = const [],
    this.storeProducts = const {},
    this.current,
    this.statusMessage,
    this.errorMessage,
  });

  final SubscriptionUiPhase phase;
  final List<SubscriptionPlanModel> plans;
  final Map<String, StoreProductInfo> storeProducts;
  final CurrentSubscriptionModel? current;
  final String? statusMessage;
  final String? errorMessage;

  StoreProductInfo? productFor(SubscriptionPlanModel plan) {
    final key = '${plan.googlePlayProductId ?? ''}:${plan.basePlanId ?? ''}';
    return storeProducts[key];
  }

  SubscriptionUiState copyWith({
    SubscriptionUiPhase? phase,
    List<SubscriptionPlanModel>? plans,
    Map<String, StoreProductInfo>? storeProducts,
    CurrentSubscriptionModel? current,
    String? statusMessage,
    String? errorMessage,
    bool clearStatus = false,
    bool clearError = false,
  }) {
    return SubscriptionUiState(
      phase: phase ?? this.phase,
      plans: plans ?? this.plans,
      storeProducts: storeProducts ?? this.storeProducts,
      current: current ?? this.current,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final subscriptionControllerProvider =
    NotifierProvider.autoDispose<SubscriptionController, SubscriptionUiState>(
      SubscriptionController.new,
    );

class SubscriptionController extends Notifier<SubscriptionUiState> {
  StreamSubscription<List<BillingPurchaseEvent>>? _purchaseSub;
  final Set<String> _processingTokens = <String>{};
  final Set<String> _verifiedTokens = <String>{};
  BillingPurchaseEvent? _lastFailedEvent;

  bool get canRetryVerification => _lastFailedEvent != null;

  @override
  SubscriptionUiState build() {
    final store = ref.watch(billingStoreClientProvider);
    _purchaseSub?.cancel();
    _purchaseSub = store.purchaseUpdates.listen(_onPurchaseUpdates);
    ref.onDispose(() {
      _purchaseSub?.cancel();
      _purchaseSub = null;
    });
    Future.microtask(load);
    return const SubscriptionUiState(phase: SubscriptionUiPhase.loading);
  }

  Future<void> load() async {
    state = state.copyWith(
      phase: SubscriptionUiPhase.loading,
      clearError: true,
      clearStatus: true,
    );
    try {
      final repo = ref.read(subscriptionRepositoryProvider);
      final store = ref.read(billingStoreClientProvider);
      final auth = ref.read(authControllerProvider);

      final plans = await repo.fetchPlans();
      final current = auth.isAuthenticated ? await repo.fetchCurrent() : null;
      final available = await store.isStoreAvailable();
      final products = available
          ? await store.queryProducts(plans)
          : const <String, StoreProductInfo>{};

      state = state.copyWith(
        phase: available
            ? SubscriptionUiPhase.ready
            : SubscriptionUiPhase.storeUnavailable,
        plans: plans,
        current: current,
        storeProducts: products,
      );
    } catch (e) {
      state = state.copyWith(
        phase: SubscriptionUiPhase.error,
        errorMessage: 'Unable to load subscription options.',
      );
    }
  }

  Future<void> subscribe(SubscriptionPlanModel plan) async {
    if (state.phase == SubscriptionUiPhase.storeUnavailable) return;
    state = state.copyWith(
      phase: SubscriptionUiPhase.purchasePending,
      clearError: true,
      statusMessage: 'Waiting for Google Play confirmation…',
    );
    try {
      await ref.read(billingStoreClientProvider).buySubscription(plan);
    } catch (_) {
      state = state.copyWith(
        phase: SubscriptionUiPhase.error,
        clearStatus: true,
        errorMessage: 'Purchase could not be started.',
      );
    }
  }

  Future<void> restorePurchases() async {
    if (state.phase == SubscriptionUiPhase.storeUnavailable) return;
    state = state.copyWith(
      phase: SubscriptionUiPhase.verifying,
      clearError: true,
      statusMessage: 'Checking previous purchases…',
    );
    try {
      await ref.read(billingStoreClientProvider).restorePurchases();
    } catch (_) {
      state = state.copyWith(
        phase: SubscriptionUiPhase.error,
        clearStatus: true,
        errorMessage: 'Unable to restore purchases right now.',
      );
    }
  }

  Future<void> _onPurchaseUpdates(List<BillingPurchaseEvent> events) async {
    for (final event in events) {
      switch (event.status) {
        case BillingPurchaseStatus.pending:
          state = state.copyWith(
            phase: SubscriptionUiPhase.purchasePending,
            statusMessage: 'Purchase pending confirmation…',
            clearError: true,
          );
        case BillingPurchaseStatus.canceled:
          state = state.copyWith(
            phase: SubscriptionUiPhase.ready,
            statusMessage: 'Purchase canceled.',
            clearError: true,
          );
        case BillingPurchaseStatus.error:
          state = state.copyWith(
            phase: SubscriptionUiPhase.error,
            clearStatus: true,
            errorMessage: event.errorMessage ?? 'Purchase failed.',
          );
        case BillingPurchaseStatus.purchased:
        case BillingPurchaseStatus.restored:
          await _verifyAndComplete(event);
      }
    }
  }

  Future<void> _verifyAndComplete(BillingPurchaseEvent event) async {
    final token = event.purchaseToken;
    if (token == null || token.isEmpty) {
      state = state.copyWith(
        phase: SubscriptionUiPhase.error,
        clearStatus: true,
        errorMessage: 'Missing purchase verification token.',
      );
      return;
    }
    // Duplicate callback protection (both in-flight and already verified this session).
    if (_verifiedTokens.contains(token) || !_processingTokens.add(token)) return;

    state = state.copyWith(
      phase: SubscriptionUiPhase.verifying,
      statusMessage: 'Verifying purchase securely…',
      clearError: true,
    );
    try {
      final repo = ref.read(subscriptionRepositoryProvider);
      final result = event.status == BillingPurchaseStatus.restored
          ? await repo.restoreGooglePlayPurchase(
              purchaseToken: token,
              productId: event.productId,
              basePlanId: event.basePlanId,
            )
          : await repo.verifyGooglePlayPurchase(
              purchaseToken: token,
              productId: event.productId,
              basePlanId: event.basePlanId,
            );

      // Refresh server-authoritative entitlement and subscription wallet summary.
      final userId = ref.read(authControllerProvider).user?.id;
      if (userId != null && userId.isNotEmpty) {
        ref.invalidate(remoteEntitlementProvider(userId));
      }
      final updated = await repo.fetchCurrent();

      // Acknowledge/complete ONLY after successful server verification.
      await ref.read(billingStoreClientProvider).completePurchase(event);
      _verifiedTokens.add(token);
      if (_lastFailedEvent?.purchaseToken == token) {
        _lastFailedEvent = null;
      }

      state = state.copyWith(
        phase: SubscriptionUiPhase.ready,
        current: updated,
        clearError: true,
        statusMessage: result.premiumEnabled
            ? 'Premium subscription verified.'
            : 'Subscription status updated: ${result.subscription.status}.',
      );
    } catch (_) {
      _lastFailedEvent = event;
      state = state.copyWith(
        phase: SubscriptionUiPhase.error,
        clearStatus: true,
        errorMessage: 'Could not verify purchase with the server.',
      );
    } finally {
      _processingTokens.remove(token);
    }
  }

  /// Retries server verification for the last unverified purchase event.
  Future<void> retryPendingVerification() async {
    final pending = _lastFailedEvent;
    if (pending == null) return;
    await _verifyAndComplete(pending);
  }
}
