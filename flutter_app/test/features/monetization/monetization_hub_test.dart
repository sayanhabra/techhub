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
import 'package:techhub_app/features/monetization/presentation/screens/credit_history_screen.dart';
import 'package:techhub_app/features/monetization/presentation/screens/monetization_hub_screen.dart';
import 'package:techhub_app/features/monetization/presentation/screens/purchase_history_screen.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

class _FakeAuth extends AuthController {
  @override
  AuthState build() => const AuthState(status: AuthStatus.guest);
}

class _FakeRepo extends CreditRechargeRepository {
  _FakeRepo() : super(Dio());

  @override
  Future<List<CreditPackModel>> fetchPacks({CancelToken? cancelToken}) async =>
      const [];

  @override
  Future<List<CreditHistoryItem>> fetchCreditHistory({
    int limit = 20,
    int offset = 0,
  }) async => const [];

  @override
  Future<List<CreditPurchaseModel>> fetchPurchaseHistory({
    int limit = 20,
    int offset = 0,
  }) async => const [];
}

EntitlementModel _ent({
  required AccessLevel level,
  required bool premium,
  required bool tester,
  required int balance,
}) {
  return EntitlementModel(
    accessLevel: level,
    isInternalTester: tester,
    premiumEnabled: premium,
    adsEnabled: !premium && !tester,
    subscriptionRequired: !premium,
    localPremiumUnlimited: premium || tester,
    canAccessPremiumTools: premium || tester,
    canAccessPremiumTemplates: premium || tester,
    canAccessPremiumExport: premium || tester,
    canAccessPremiumHistory: premium || tester,
    canUseAdvancedAiTools: premium || tester,
    aiCreditBalance: balance,
    aiCreditLimit: 100,
  );
}

Widget _wrap(
  Widget child, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  double textScale = 1.0,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    themeMode: themeMode,
    theme: ThemeData.light(useMaterial3: true),
    darkTheme: ThemeData.dark(useMaterial3: true),
    builder: (context, w) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: w!,
    ),
    home: child,
  );
}

void main() {
  testWidgets('MonetizationHubScreen renders Free state in EN light mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          entitlementProvider.overrideWithValue(
            _ent(
              level: AccessLevel.free,
              premium: false,
              tester: false,
              balance: 5,
            ),
          ),
        ],
        child: _wrap(const MonetizationHubScreen()),
      ),
    );
    expect(find.text('Free Plan'), findsOneWidget);
    expect(find.text('5 AI credits available'), findsOneWidget);
    expect(find.text('Buy AI Credits'), findsOneWidget);
    expect(find.text('Manage Subscription'), findsNothing);
    expect(find.text('Internal Tester'), findsNothing);
  });

  testWidgets('renders Bengali and Hindi labels cleanly at 1.5x text scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          entitlementProvider.overrideWithValue(
            _ent(
              level: AccessLevel.free,
              premium: false,
              tester: false,
              balance: 10,
            ),
          ),
        ],
        child: _wrap(
          const MonetizationHubScreen(),
          locale: const Locale('bn'),
          textScale: 1.5,
        ),
      ),
    );
    expect(find.text('ফ্রি প্ল্যান'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          entitlementProvider.overrideWithValue(
            _ent(
              level: AccessLevel.free,
              premium: false,
              tester: false,
              balance: 10,
            ),
          ),
        ],
        child: _wrap(
          const MonetizationHubScreen(),
          locale: const Locale('hi'),
          textScale: 1.5,
        ),
      ),
    );
    expect(find.text('फ़्री प्लान'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('MonetizationHubScreen renders Premium & Manage link in dark mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          entitlementProvider.overrideWithValue(
            _ent(
              level: AccessLevel.premium,
              premium: true,
              tester: false,
              balance: 105,
            ),
          ),
        ],
        child: _wrap(
          const MonetizationHubScreen(),
          themeMode: ThemeMode.dark,
        ),
      ),
    );
    expect(find.text('TechHub+ Premium'), findsOneWidget);
    expect(find.text('105 AI credits available'), findsOneWidget);
    expect(find.text('Manage Subscription'), findsOneWidget);
  });

  testWidgets('MonetizationHubScreen renders Internal Tester without Manage link', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          entitlementProvider.overrideWithValue(
            _ent(
              level: AccessLevel.internalTester,
              premium: true,
              tester: true,
              balance: 100,
            ),
          ),
        ],
        child: _wrap(const MonetizationHubScreen()),
      ),
    );
    expect(find.text('Internal Tester'), findsOneWidget);
    expect(find.text('Manage Subscription'), findsNothing);
  });

  testWidgets('CreditHistoryScreen and PurchaseHistoryScreen show empty states', (
    tester,
  ) async {
    final repo = _FakeRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          creditRechargeRepositoryProvider.overrideWithValue(repo),
          authControllerProvider.overrideWith(_FakeAuth.new),
        ],
        child: _wrap(const CreditHistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No credit transactions yet.'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          creditRechargeRepositoryProvider.overrideWithValue(repo),
          authControllerProvider.overrideWith(_FakeAuth.new),
        ],
        child: _wrap(const PurchaseHistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No AI credit purchases yet.'), findsOneWidget);
  });
}
