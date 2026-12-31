import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/advertising/data/rewarded_ad_repository.dart';
import 'package:techhub_app/features/advertising/domain/ad_eligibility.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';

enum RewardedAdFlowPhase {
  idle,
  loading,
  showing,
  verificationPending,
  credited,
  dailyLimitReached,
  unavailable,
  error,
}

@immutable
class RewardedAdFlowState {
  const RewardedAdFlowState({
    this.phase = RewardedAdFlowPhase.idle,
    this.attemptId,
    this.rewardAmount = 0,
    this.remainingToday = 0,
    this.errorMessage,
  });

  final RewardedAdFlowPhase phase;
  final String? attemptId;
  final int rewardAmount;
  final int remainingToday;
  final String? errorMessage;

  bool get isBusy =>
      phase == RewardedAdFlowPhase.loading ||
      phase == RewardedAdFlowPhase.showing ||
      phase == RewardedAdFlowPhase.verificationPending;

  RewardedAdFlowState copyWith({
    RewardedAdFlowPhase? phase,
    String? attemptId,
    int? rewardAmount,
    int? remainingToday,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RewardedAdFlowState(
      phase: phase ?? this.phase,
      attemptId: attemptId ?? this.attemptId,
      rewardAmount: rewardAmount ?? this.rewardAmount,
      remainingToday: remainingToday ?? this.remainingToday,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Safe client-side rewarded-ad state machine.
///
/// SECURITY RULE: Receiving `onUserEarnedReward` NEVER grants credits locally.
/// It strictly transitions to [RewardedAdFlowPhase.verificationPending] until
/// the backend confirms the AdMob SSV callback credited `bonus_credits`.
class RewardedAdFlowController {
  RewardedAdFlowState _state = const RewardedAdFlowState();
  RewardedAdFlowState get state => _state;

  void onAttemptCreated({
    required String attemptId,
    required int rewardAmount,
    required int remainingToday,
  }) {
    _state = _state.copyWith(
      phase: RewardedAdFlowPhase.loading,
      attemptId: attemptId,
      rewardAmount: rewardAmount,
      remainingToday: remainingToday,
      clearError: true,
    );
  }

  void onAdShowing() {
    _state = _state.copyWith(
      phase: RewardedAdFlowPhase.showing,
      clearError: true,
    );
  }

  /// Called on SDK `onUserEarnedReward` — NEVER grants credits directly.
  void onClientEarnedRewardCallback() {
    _state = _state.copyWith(
      phase: RewardedAdFlowPhase.verificationPending,
      clearError: true,
    );
  }

  void onServerStatusConfirmed(String serverStatus) {
    if (serverStatus == 'credited') {
      _state = _state.copyWith(
        phase: RewardedAdFlowPhase.credited,
        remainingToday: (_state.remainingToday - 1).clamp(0, 999),
        clearError: true,
      );
    } else if (serverStatus == 'expired' || serverStatus == 'rejected') {
      _state = _state.copyWith(
        phase: RewardedAdFlowPhase.error,
        errorMessage: 'Reward verification was not accepted.',
      );
    }
  }

  void onDailyLimitReached() {
    _state = _state.copyWith(
      phase: RewardedAdFlowPhase.dailyLimitReached,
      remainingToday: 0,
      clearError: true,
    );
  }

  void onUnavailable(String message) {
    _state = _state.copyWith(
      phase: RewardedAdFlowPhase.unavailable,
      errorMessage: message,
    );
  }

  void onError(String message) {
    _state = _state.copyWith(
      phase: RewardedAdFlowPhase.error,
      errorMessage: message,
    );
  }
}

/// Abstract loader so unit tests can verify the rewarded flow without platform channels.
abstract class RewardedAdSdkLoader {
  Future<bool> loadAndShow({
    required String adUnitId,
    required String customData,
    required VoidCallback onShowing,
    required VoidCallback onEarnedReward,
  });
}

class GoogleMobileAdsRewardedLoader implements RewardedAdSdkLoader {
  const GoogleMobileAdsRewardedLoader();

  @override
  Future<bool> loadAndShow({
    required String adUnitId,
    required String customData,
    required VoidCallback onShowing,
    required VoidCallback onEarnedReward,
  }) async {
    final completer = Completer<bool>();
    var earned = false;

    await RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) async {
          try {
            // Bind server-generated attempt ID to SSV callback before showing.
            await ad.setServerSideOptions(
              ServerSideVerificationOptions(customData: customData),
            );
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdShowedFullScreenContent: (_) => onShowing(),
              onAdDismissedFullScreenContent: (dismissedAd) {
                dismissedAd.dispose();
                if (!completer.isCompleted) completer.complete(earned);
              },
              onAdFailedToShowFullScreenContent: (failedAd, _) {
                failedAd.dispose();
                if (!completer.isCompleted) completer.complete(false);
              },
            );
            await ad.show(
              onUserEarnedReward: (_, _) {
                earned = true;
                onEarnedReward();
              },
            );
          } catch (_) {
            ad.dispose();
            if (!completer.isCompleted) completer.complete(false);
          }
        },
        onAdFailedToLoad: (_) {
          if (!completer.isCompleted) completer.complete(false);
        },
      ),
    );
    return completer.future;
  }
}

final rewardedAdRepositoryProvider = Provider<RewardedAdRepository>((ref) {
  return RewardedAdRepository(ref.watch(dioProvider));
});

final rewardedAdSdkLoaderProvider = Provider<RewardedAdSdkLoader>((ref) {
  return const GoogleMobileAdsRewardedLoader();
});

final rewardedAdNotifierProvider =
    NotifierProvider.autoDispose<RewardedAdNotifier, RewardedAdFlowState>(
      RewardedAdNotifier.new,
    );

/// Orchestrates the server-bound rewarded-ad flow:
/// 1. Validates eligibility (never Premium, Internal Tester, or unconsented).
/// 2. Creates a server-side attempt via `POST /api/v1/ads/reward-attempts`.
/// 3. Attaches `attempt.id` via `ServerSideVerificationOptions(customData: ...)`.
/// 4. On `onUserEarnedReward`, strictly enters `verificationPending`.
/// 5. Polls `GET /api/v1/ads/reward-status/{id}` until SSV settlement.
/// 6. Invalidates `remoteEntitlementProvider` only after server confirms `credited`.
class RewardedAdNotifier extends Notifier<RewardedAdFlowState> {
  final RewardedAdFlowController _flow = RewardedAdFlowController();

  @override
  RewardedAdFlowState build() => const RewardedAdFlowState();

  void _emit() {
    if (!ref.mounted) return;
    state = _flow.state;
  }

  Future<void> startRewardedAd({
    int maxPollAttempts = 6,
    Duration pollInterval = const Duration(seconds: 2),
  }) async {
    if (state.isBusy) return;

    final config = ref.read(adConfigurationProvider);
    final unitId = config.effectiveRewardedUnitId;
    final eligible = ref.read(adEligibilityProvider);
    final entitlement = ref.read(entitlementProvider);
    final auth = ref.read(authControllerProvider);

    if (!eligible ||
        unitId == null ||
        unitId.isEmpty ||
        entitlement.premiumEnabled ||
        entitlement.isInternalTester) {
      _flow.onUnavailable('Rewarded ads are currently unavailable.');
      _emit();
      return;
    }

    if (!auth.isAuthenticated) {
      _flow.onUnavailable('Sign in to earn bonus AI credits.');
      _emit();
      return;
    }

    try {
      final repo = ref.read(rewardedAdRepositoryProvider);
      final policy = await repo.fetchPolicy();
      if (!ref.mounted) return;
      if (!policy.enabled) {
        _flow.onUnavailable('Rewarded ads are currently unavailable.');
        _emit();
        return;
      }
      if (policy.remainingToday <= 0) {
        _flow.onDailyLimitReached();
        _emit();
        return;
      }

      final attempt = await repo.createAttempt();
      if (!ref.mounted) return;
      _flow.onAttemptCreated(
        attemptId: attempt.id,
        rewardAmount: attempt.expectedCreditAmount,
        remainingToday: policy.remainingToday,
      );
      _emit();

      final loader = ref.read(rewardedAdSdkLoaderProvider);
      final earned = await loader.loadAndShow(
        adUnitId: unitId,
        customData: attempt.id,
        onShowing: () {
          _flow.onAdShowing();
          _emit();
        },
        onEarnedReward: () {
          _flow.onClientEarnedRewardCallback();
          _emit();
        },
      );
      if (!ref.mounted) return;

      if (!earned) {
        if (state.phase != RewardedAdFlowPhase.verificationPending) {
          _flow.onUnavailable('Ad could not be completed. Please try again.');
          _emit();
        }
        return;
      }

      await _pollServerStatus(
        repo: repo,
        attemptId: attempt.id,
        userId: auth.user?.id,
        maxPollAttempts: maxPollAttempts,
        pollInterval: pollInterval,
      );
    } catch (_) {
      _flow.onError('Could not start rewarded ad right now.');
      _emit();
    }
  }

  Future<void> _pollServerStatus({
    required RewardedAdRepository repo,
    required String attemptId,
    required String? userId,
    required int maxPollAttempts,
    required Duration pollInterval,
  }) async {
    for (var i = 0; i < maxPollAttempts; i++) {
      if (!ref.mounted) return;
      final status = await repo.fetchAttemptStatus(attemptId);
      if (!ref.mounted) return;
      if (status.status == 'credited' ||
          status.status == 'expired' ||
          status.status == 'rejected') {
        _flow.onServerStatusConfirmed(status.status);
        _emit();
        if (status.status == 'credited' && userId != null && userId.isNotEmpty) {
          ref.invalidate(remoteEntitlementProvider(userId));
        }
        return;
      }
      if (i + 1 < maxPollAttempts) {
        await Future<void>.delayed(pollInterval);
      }
    }
  }
}
