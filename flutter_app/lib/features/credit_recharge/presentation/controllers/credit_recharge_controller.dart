import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/credit_recharge/data/credit_recharge_repository.dart';
import 'package:techhub_app/features/credit_recharge/domain/credit_pack_models.dart';

final creditRechargeRepositoryProvider = Provider<CreditRechargeRepository>((
  ref,
) {
  return CreditRechargeRepository(ref.watch(dioProvider));
});

enum CreditStorePhase {
  loading,
  ready,
  storeUnavailable,
  verifying,
  error,
}

@immutable
class CreditStoreState {
  const CreditStoreState({
    this.phase = CreditStorePhase.loading,
    this.packs = const [],
    this.purchases = const [],
    this.history = const [],
    this.statusMessage,
    this.errorMessage,
  });

  final CreditStorePhase phase;
  final List<CreditPackModel> packs;
  final List<CreditPurchaseModel> purchases;
  final List<CreditHistoryItem> history;
  final String? statusMessage;
  final String? errorMessage;

  CreditStoreState copyWith({
    CreditStorePhase? phase,
    List<CreditPackModel>? packs,
    List<CreditPurchaseModel>? purchases,
    List<CreditHistoryItem>? history,
    String? statusMessage,
    String? errorMessage,
    bool clearStatus = false,
    bool clearError = false,
  }) {
    return CreditStoreState(
      phase: phase ?? this.phase,
      packs: packs ?? this.packs,
      purchases: purchases ?? this.purchases,
      history: history ?? this.history,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final creditRechargeControllerProvider =
    NotifierProvider.autoDispose<CreditRechargeController, CreditStoreState>(
      CreditRechargeController.new,
    );

class CreditRechargeController extends Notifier<CreditStoreState> {
  final Set<String> _verifiedTokens = <String>{};
  final Set<String> _inFlightTokens = <String>{};

  @override
  CreditStoreState build() {
    Future.microtask(load);
    return const CreditStoreState(phase: CreditStorePhase.loading);
  }

  Future<void> load() async {
    state = state.copyWith(
      phase: CreditStorePhase.loading,
      clearError: true,
      clearStatus: true,
    );
    try {
      final repo = ref.read(creditRechargeRepositoryProvider);
      final auth = ref.read(authControllerProvider);
      final packs = await repo.fetchPacks();
      final purchases = auth.isAuthenticated
          ? await repo.fetchPurchaseHistory()
          : const <CreditPurchaseModel>[];
      final history = auth.isAuthenticated
          ? await repo.fetchCreditHistory()
          : const <CreditHistoryItem>[];
      final anyConfigured = packs.any((p) => p.configured);
      state = state.copyWith(
        phase: anyConfigured
            ? CreditStorePhase.ready
            : CreditStorePhase.storeUnavailable,
        packs: packs,
        purchases: purchases,
        history: history,
      );
    } catch (_) {
      state = state.copyWith(
        phase: CreditStorePhase.error,
        errorMessage: 'Unable to load AI credit packs right now.',
      );
    }
  }

  Future<CreditVerifyResult?> verifyPurchaseToken({
    required String purchaseToken,
    required String productId,
  }) async {
    if (_verifiedTokens.contains(purchaseToken) ||
        !_inFlightTokens.add(purchaseToken)) {
      return null;
    }
    state = state.copyWith(
      phase: CreditStorePhase.verifying,
      statusMessage: 'Verifying credit purchase…',
      clearError: true,
    );
    try {
      final repo = ref.read(creditRechargeRepositoryProvider);
      final result = await repo.verifyPurchase(
        purchaseToken: purchaseToken,
        productId: productId,
      );
      _verifiedTokens.add(purchaseToken);
      final userId = ref.read(authControllerProvider).user?.id;
      if (userId != null && userId.isNotEmpty) {
        ref.invalidate(remoteEntitlementProvider(userId));
      }
      state = state.copyWith(
        phase: CreditStorePhase.ready,
        clearError: true,
        statusMessage: result.creditsGranted > 0
            ? 'Added ${result.creditsGranted} AI credits.'
            : 'Purchase already processed.',
      );
      return result;
    } catch (_) {
      state = state.copyWith(
        phase: CreditStorePhase.error,
        clearStatus: true,
        errorMessage: 'Could not verify credit purchase.',
      );
      return null;
    } finally {
      _inFlightTokens.remove(purchaseToken);
    }
  }
}
