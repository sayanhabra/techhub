import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/entitlements/entitlement_model.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/features/advertising/data/ad_configuration.dart';
import 'package:techhub_app/features/advertising/data/rewarded_ad_repository.dart';
import 'package:techhub_app/features/advertising/domain/ad_eligibility.dart';
import 'package:techhub_app/features/advertising/presentation/controllers/rewarded_ad_controller.dart';
import 'package:techhub_app/features/auth/domain/auth_state.dart';
import 'package:techhub_app/features/auth/domain/auth_user.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';

class _FakeAuthController extends AuthController {
  @override
  AuthState build() => AuthState(
    status: AuthStatus.authenticated,
    user: AuthUser(
      id: 'user-1',
      email: 'u@example.com',
      fullName: 'Test User',
      role: 'user',
      isActive: true,
      isPremium: false,
      createdAt: DateTime(2026, 1, 1),
    ),
  );
}

class _FakeRewardedAdRepository extends RewardedAdRepository {
  _FakeRewardedAdRepository() : super(Dio());

  final int remainingToday = 3;
  final List<String> pollStatuses = const ['pending', 'credited'];
  int pollIndex = 0;

  @override
  Future<RewardPolicyModel> fetchPolicy({CancelToken? cancelToken}) async {
    return RewardPolicyModel(
      enabled: true,
      rewardCreditAmount: 2,
      dailyLimit: 3,
      dailyCreditCap: 6,
      usedToday: 3 - remainingToday,
      remainingToday: remainingToday,
    );
  }

  @override
  Future<RewardAttemptModel> createAttempt({CancelToken? cancelToken}) async {
    return const RewardAttemptModel(
      id: 'att-ssv-123',
      rewardType: 'bonus_credits',
      expectedCreditAmount: 2,
      status: 'pending',
    );
  }

  @override
  Future<RewardAttemptModel> fetchAttemptStatus(
    String attemptId, {
    CancelToken? cancelToken,
  }) async {
    final status =
        pollStatuses[pollIndex < pollStatuses.length
            ? pollIndex
            : pollStatuses.length - 1];
    pollIndex++;
    return RewardAttemptModel(
      id: attemptId,
      rewardType: 'bonus_credits',
      expectedCreditAmount: 2,
      status: status,
    );
  }
}

class _FakeRewardedAdSdkLoader implements RewardedAdSdkLoader {
  String? receivedCustomData;
  String? receivedUnitId;

  @override
  Future<bool> loadAndShow({
    required String adUnitId,
    required String customData,
    required VoidCallback onShowing,
    required VoidCallback onEarnedReward,
  }) async {
    receivedUnitId = adUnitId;
    receivedCustomData = customData;
    onShowing();
    onEarnedReward();
    return true;
  }
}

void main() {
  test('client earned reward callback never grants credits locally', () {
    final ctrl = RewardedAdFlowController();
    ctrl.onAttemptCreated(
      attemptId: 'att-1',
      rewardAmount: 2,
      remainingToday: 3,
    );
    expect(ctrl.state.phase, RewardedAdFlowPhase.loading);

    ctrl.onAdShowing();
    expect(ctrl.state.phase, RewardedAdFlowPhase.showing);

    // Client callback strictly enters verificationPending — NOT credited.
    ctrl.onClientEarnedRewardCallback();
    expect(ctrl.state.phase, RewardedAdFlowPhase.verificationPending);
    expect(ctrl.state.remainingToday, 3);

    // Only server confirmation transitions to credited.
    ctrl.onServerStatusConfirmed('credited');
    expect(ctrl.state.phase, RewardedAdFlowPhase.credited);
    expect(ctrl.state.remainingToday, 2);
  });

  test('server rejection or expiry marks error safely', () {
    final ctrl = RewardedAdFlowController();
    ctrl.onAttemptCreated(
      attemptId: 'att-2',
      rewardAmount: 2,
      remainingToday: 1,
    );
    ctrl.onClientEarnedRewardCallback();
    ctrl.onServerStatusConfirmed('expired');
    expect(ctrl.state.phase, RewardedAdFlowPhase.error);
    expect(ctrl.state.remainingToday, 1);
  });

  test('RewardedAdNotifier binds attempt ID as SSV customData and polls server', () async {
    final fakeRepo = _FakeRewardedAdRepository();
    final fakeLoader = _FakeRewardedAdSdkLoader();
    final container = ProviderContainer(
      overrides: [
        adConfigurationProvider.overrideWithValue(
          const AdConfiguration(
            adsFeatureEnabled: true,
            rewardedAdsEnabled: true,
            rewardedAdUnitId: AdConfiguration.testRewardedAndroid,
          ),
        ),
        adEligibilityProvider.overrideWithValue(true),
        entitlementProvider.overrideWithValue(EntitlementModel.freeFallback),
        authControllerProvider.overrideWith(_FakeAuthController.new),
        rewardedAdRepositoryProvider.overrideWithValue(fakeRepo),
        rewardedAdSdkLoaderProvider.overrideWithValue(fakeLoader),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(rewardedAdNotifierProvider, (_, _) {});
    addTearDown(sub.close);

    await container
        .read(rewardedAdNotifierProvider.notifier)
        .startRewardedAd(
          maxPollAttempts: 3,
          pollInterval: Duration.zero,
        );

    final state = container.read(rewardedAdNotifierProvider);
    expect(fakeLoader.receivedUnitId, AdConfiguration.testRewardedAndroid);
    expect(fakeLoader.receivedCustomData, 'att-ssv-123');
    expect(fakeRepo.pollIndex, 2);
    expect(state.phase, RewardedAdFlowPhase.credited);
    expect(state.remainingToday, 2);
  });
}
