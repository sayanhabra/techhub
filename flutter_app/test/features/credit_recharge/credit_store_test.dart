import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/entitlements/entitlement_model.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/features/auth/domain/auth_state.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/credit_recharge/data/credit_recharge_repository.dart';
import 'package:techhub_app/features/credit_recharge/domain/credit_pack_models.dart';
import 'package:techhub_app/features/credit_recharge/presentation/controllers/credit_recharge_controller.dart';
import 'package:techhub_app/features/credit_recharge/presentation/screens/credit_store_screen.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

class _FakeAuthController extends AuthController {
  @override
  AuthState build() => const AuthState(status: AuthStatus.guest);
}

class _FakeCreditRechargeRepository extends CreditRechargeRepository {
  _FakeCreditRechargeRepository({this.configured = false}) : super(Dio());

  final bool configured;
  int verifyCalls = 0;

  @override
  Future<List<CreditPackModel>> fetchPacks({CancelToken? cancelToken}) async {
    return [
      CreditPackModel(
        id: '1',
        code: 'credits_100',
        googlePlayProductId: 'techhub_credits_100',
        displayName: '100 AI Credits',
        description: 'Starter pack',
        credits: 100,
        active: true,
        configured: configured,
      ),
      CreditPackModel(
        id: '2',
        code: 'credits_250',
        googlePlayProductId: 'techhub_credits_250',
        displayName: '250 AI Credits',
        description: 'Standard pack',
        credits: 250,
        active: true,
        configured: configured,
      ),
    ];
  }

  @override
  Future<CreditVerifyResult> verifyPurchase({
    required String purchaseToken,
    required String productId,
  }) async {
    verifyCalls++;
    return const CreditVerifyResult(
      purchase: CreditPurchaseModel(
        id: 'pur-1',
        googlePlayProductId: 'techhub_credits_100',
        purchaseState: 'purchased',
        consumptionState: 'consumed',
        grantedCredits: 100,
      ),
      creditsGranted: 100,
      alreadyGranted: false,
      purchasedCreditsBalance: 100,
      totalAvailableCredits: 105,
      needsConsumeRetry: false,
    );
  }
}

void main() {
  testWidgets('renders credit packs and store unavailable state for Free user', (
    tester,
  ) async {
    final repo = _FakeCreditRechargeRepository(configured: false);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          creditRechargeRepositoryProvider.overrideWithValue(repo),
          entitlementProvider.overrideWithValue(EntitlementModel.freeFallback),
          authControllerProvider.overrideWith(_FakeAuthController.new),
        ],
        child: const MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: CreditStoreScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('100 AI Credits'), findsOneWidget);
    expect(find.text('250 AI Credits'), findsOneWidget);
    expect(
      find.textContaining('No Premium subscription is required'),
      findsOneWidget,
    );
  });

  test('verifies purchase token once and deduplicates repeat calls', () async {
    final repo = _FakeCreditRechargeRepository(configured: true);
    final container = ProviderContainer(
      overrides: [
        creditRechargeRepositoryProvider.overrideWithValue(repo),
        authControllerProvider.overrideWith(_FakeAuthController.new),
      ],
    );
    addTearDown(container.dispose);

    final sub = container.listen(creditRechargeControllerProvider, (_, _) {});
    addTearDown(sub.close);
    await Future<void>.delayed(Duration.zero);

    final ctrl = container.read(creditRechargeControllerProvider.notifier);
    final first = await ctrl.verifyPurchaseToken(
      purchaseToken: 'tok_m5_once',
      productId: 'techhub_credits_100',
    );
    final dup = await ctrl.verifyPurchaseToken(
      purchaseToken: 'tok_m5_once',
      productId: 'techhub_credits_100',
    );

    expect(first?.creditsGranted, 100);
    expect(dup, isNull);
    expect(repo.verifyCalls, 1);
  });
}
