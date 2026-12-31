import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/entitlements/entitlement_model.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/features/auth/domain/auth_state.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/subscriptions/data/billing_store_client.dart';
import 'package:techhub_app/features/subscriptions/data/subscription_repository.dart';
import 'package:techhub_app/features/subscriptions/domain/subscription_models.dart';
import 'package:techhub_app/features/subscriptions/presentation/controllers/subscription_controller.dart';
import 'package:techhub_app/features/subscriptions/presentation/screens/premium_subscription_screen.dart';

class _FakeBillingStoreClient implements BillingStoreClient {
  _FakeBillingStoreClient({this.available = true, this.products = const {}});

  final bool available;
  final Map<String, StoreProductInfo> products;
  final _ctrl = StreamController<List<BillingPurchaseEvent>>.broadcast();
  final List<BillingPurchaseEvent> completed = [];
  int buyCalls = 0;
  int restoreCalls = 0;

  void emit(List<BillingPurchaseEvent> events) => _ctrl.add(events);

  @override
  Stream<List<BillingPurchaseEvent>> get purchaseUpdates => _ctrl.stream;

  @override
  Future<bool> isStoreAvailable() async => available;

  @override
  Future<Map<String, StoreProductInfo>> queryProducts(
    List<SubscriptionPlanModel> plans,
  ) async => products;

  @override
  Future<void> buySubscription(SubscriptionPlanModel plan) async {
    buyCalls++;
  }

  @override
  Future<void> restorePurchases() async {
    restoreCalls++;
  }

  @override
  Future<void> completePurchase(BillingPurchaseEvent event) async {
    completed.add(event);
  }

  @override
  Future<void> dispose() async {
    await _ctrl.close();
  }
}

class _FakeAuthController extends AuthController {
  @override
  AuthState build() => const AuthState(status: AuthStatus.guest);
}

class _FakeSubscriptionRepository extends SubscriptionRepository {
  _FakeSubscriptionRepository({this.shouldFailVerify = false}) : super(Dio());

  final bool shouldFailVerify;
  int verifyCalls = 0;

  static const _defaultPlans = [
    SubscriptionPlanModel(
      id: 'p-monthly',
      code: 'premium_monthly',
      displayName: 'TechHub+ Premium Monthly',
      description: 'Monthly plan',
      monthlyAiCredits: 100,
      billingPeriod: 'monthly',
      googlePlayProductId: 'techhub_premium',
      basePlanId: 'monthly',
      active: true,
      configured: true,
    ),
    SubscriptionPlanModel(
      id: 'p-yearly',
      code: 'premium_yearly',
      displayName: 'TechHub+ Premium Yearly',
      description: 'Yearly plan',
      monthlyAiCredits: 100,
      billingPeriod: 'yearly',
      googlePlayProductId: 'techhub_premium',
      basePlanId: 'yearly',
      active: true,
      configured: true,
    ),
  ];

  @override
  Future<List<SubscriptionPlanModel>> fetchPlans({
    CancelToken? cancelToken,
  }) async => _defaultPlans;

  @override
  Future<CurrentSubscriptionModel> fetchCurrent({
    CancelToken? cancelToken,
  }) async {
    return const CurrentSubscriptionModel(
      hasActiveSubscription: false,
      effectiveAccessLevel: 'free',
      premiumEnabled: false,
      monthlyAiCreditAllowance: 0,
      totalAvailableCredits: 5,
      reservedCredits: 0,
    );
  }

  @override
  Future<SubscriptionVerifyResult> verifyGooglePlayPurchase({
    required String purchaseToken,
    required String productId,
    String? basePlanId,
  }) async {
    verifyCalls++;
    if (shouldFailVerify) {
      throw Exception('server rejected');
    }
    return const SubscriptionVerifyResult(
      subscription: UserSubscriptionModel(
        id: 'sub-1',
        planId: 'p-monthly',
        status: 'active',
        provider: 'mock',
        autoRenewing: true,
      ),
      effectiveAccessLevel: 'premium',
      premiumEnabled: true,
      creditsGranted: 100,
      alreadyGranted: false,
      aiCreditBalance: 105,
      needsAcknowledgement: true,
    );
  }
}

void main() {
  const sampleProducts = {
    'techhub_premium:monthly': StoreProductInfo(
      productId: 'techhub_premium',
      basePlanId: 'monthly',
      formattedPrice: '₹99',
      currencyCode: 'INR',
      rawPrice: 99,
    ),
    'techhub_premium:yearly': StoreProductInfo(
      productId: 'techhub_premium',
      basePlanId: 'yearly',
      formattedPrice: '₹999',
      currencyCode: 'INR',
      rawPrice: 999,
    ),
  };

  Widget buildApp({
    required _FakeBillingStoreClient store,
    required _FakeSubscriptionRepository repo,
    EntitlementModel entitlement = EntitlementModel.freeFallback,
    ThemeMode themeMode = ThemeMode.light,
  }) {
    return ProviderScope(
      overrides: [
        billingStoreClientProvider.overrideWithValue(store),
        subscriptionRepositoryProvider.overrideWithValue(repo),
        entitlementProvider.overrideWithValue(entitlement),
        authControllerProvider.overrideWith(_FakeAuthController.new),
      ],
      child: MaterialApp(
        themeMode: themeMode,
        theme: ThemeData.light(useMaterial3: true),
        darkTheme: ThemeData.dark(useMaterial3: true),
        home: const PremiumSubscriptionScreen(),
      ),
    );
  }

  testWidgets('renders monthly and yearly store prices in light and dark mode', (
    tester,
  ) async {
    final store = _FakeBillingStoreClient(products: sampleProducts);
    final repo = _FakeSubscriptionRepository();

    await tester.pumpWidget(buildApp(store: store, repo: repo));
    await tester.pumpAndSettle();

    expect(find.text('TechHub+ Premium Monthly'), findsOneWidget);
    expect(find.text('TechHub+ Premium Yearly'), findsOneWidget);
    expect(find.text('₹99'), findsOneWidget);
    expect(find.text('₹999'), findsOneWidget);

    await tester.pumpWidget(
      buildApp(store: store, repo: repo, themeMode: ThemeMode.dark),
    );
    await tester.pumpAndSettle();
    expect(find.text('Unlock TechHub+ Premium'), findsOneWidget);
  });

  testWidgets('shows store unavailable state safely when Play is unavailable', (
    tester,
  ) async {
    final store = _FakeBillingStoreClient(available: false);
    final repo = _FakeSubscriptionRepository();

    await tester.pumpWidget(buildApp(store: store, repo: repo));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Google Play subscriptions are not available yet'),
      findsOneWidget,
    );
    expect(find.text('Unavailable'), findsNWidgets(2));
  });

  testWidgets('shows internal tester state and disables subscribe buttons', (
    tester,
  ) async {
    final store = _FakeBillingStoreClient(products: sampleProducts);
    final repo = _FakeSubscriptionRepository();
    const testerEnt = EntitlementModel(
      accessLevel: AccessLevel.internalTester,
      isInternalTester: true,
      premiumEnabled: true,
      adsEnabled: false,
      subscriptionRequired: false,
      localPremiumUnlimited: true,
      canAccessPremiumTools: true,
      canAccessPremiumTemplates: true,
      canAccessPremiumExport: true,
      canAccessPremiumHistory: true,
      canUseAdvancedAiTools: true,
      aiCreditBalance: 100,
      aiCreditLimit: 100,
    );

    await tester.pumpWidget(
      buildApp(store: store, repo: repo, entitlement: testerEnt),
    );
    await tester.pumpAndSettle();

    expect(find.text('Internal Tester Access Active'), findsOneWidget);
    final buttons = tester.widgetList<FilledButton>(find.byType(FilledButton));
    expect(buttons.every((b) => b.onPressed == null), isTrue);
  });

  test('verifies before completePurchase and blocks duplicate callbacks', () async {
    final store = _FakeBillingStoreClient(products: sampleProducts);
    final repo = _FakeSubscriptionRepository();
    final container = ProviderContainer(
      overrides: [
        billingStoreClientProvider.overrideWithValue(store),
        subscriptionRepositoryProvider.overrideWithValue(repo),
        authControllerProvider.overrideWith(_FakeAuthController.new),
      ],
    );
    addTearDown(container.dispose);

    final sub = container.listen(subscriptionControllerProvider, (_, _) {});
    addTearDown(sub.close);
    await Future<void>.delayed(Duration.zero);

    const event = BillingPurchaseEvent(
      status: BillingPurchaseStatus.purchased,
      productId: 'techhub_premium',
      basePlanId: 'monthly',
      purchaseToken: 'tok_unique_123',
    );
    store.emit([event, event]);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(repo.verifyCalls, 1);
    expect(store.completed.length, 1);
    expect(
      container.read(subscriptionControllerProvider).statusMessage,
      'Premium subscription verified.',
    );
  });

  test('does not completePurchase when backend verification fails', () async {
    final store = _FakeBillingStoreClient(products: sampleProducts);
    final repo = _FakeSubscriptionRepository(shouldFailVerify: true);
    final container = ProviderContainer(
      overrides: [
        billingStoreClientProvider.overrideWithValue(store),
        subscriptionRepositoryProvider.overrideWithValue(repo),
        authControllerProvider.overrideWith(_FakeAuthController.new),
      ],
    );
    addTearDown(container.dispose);

    final sub = container.listen(subscriptionControllerProvider, (_, _) {});
    addTearDown(sub.close);
    await Future<void>.delayed(Duration.zero);

    store.emit([
      const BillingPurchaseEvent(
        status: BillingPurchaseStatus.purchased,
        productId: 'techhub_premium',
        basePlanId: 'monthly',
        purchaseToken: 'tok_fail_123',
      ),
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(repo.verifyCalls, 1);
    expect(store.completed, isEmpty);
    expect(
      container.read(subscriptionControllerProvider).phase,
      SubscriptionUiPhase.error,
    );
  });
}
