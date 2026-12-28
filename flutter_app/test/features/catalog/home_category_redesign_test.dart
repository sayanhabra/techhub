import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_theme.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/catalog/presentation/screens/category_details_screen.dart';
import 'package:techhub_app/features/daily_vibe/presentation/widgets/daily_vibe_promo_card.dart';
import 'package:techhub_app/features/home/presentation/home_screen.dart';
import 'package:techhub_app/features/profile/presentation/profile_screen.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

class _FakeBootstrapController extends CatalogBootstrapController {
  _FakeBootstrapController(this._data);
  final CatalogBootstrap _data;

  @override
  Future<CatalogBootstrap> build() async => _data;
}

CatalogBootstrap _sampleBootstrap() {
  return CatalogBootstrap.fromDto(
    const CatalogBootstrapDto(
      categories: [
        CatalogCategoryDto(
          id: 'cat-pdf',
          slug: 'pdf-tools',
          name: 'PDF Tools',
          description: 'Local PDF utilities',
          iconName: 'picture_as_pdf',
          accentHex: '#2563EB',
          sortOrder: 1,
          isActive: true,
        ),
        CatalogCategoryDto(
          id: 'cat-empty',
          slug: 'empty-category',
          name: 'Empty Category',
          description: 'Has zero tools',
          iconName: 'apps',
          accentHex: '#2563EB',
          sortOrder: 2,
          isActive: true,
        ),
        CatalogCategoryDto(
          id: 'cat-recovery',
          slug: 'recovery-assistant',
          name: 'Recovery Assistant',
          description: 'Removed category',
          iconName: 'restore',
          accentHex: '#2563EB',
          sortOrder: 3,
          isActive: true,
        ),
        CatalogCategoryDto(
          id: 'cat-ent',
          slug: 'entertainment',
          name: 'Entertainment',
          description: 'Removed category',
          iconName: 'music_note',
          accentHex: '#22D3EE',
          sortOrder: 4,
          isActive: true,
        ),
        CatalogCategoryDto(
          id: 'cat-offer',
          slug: 'offers-recharge',
          name: 'Offers & Recharge',
          description: 'Removed category',
          iconName: 'local_offer',
          accentHex: '#F59E0B',
          sortOrder: 5,
          isActive: true,
        ),
      ],
      tools: [
        CatalogToolDto(
          id: 'tool-merge',
          categoryId: 'cat-pdf',
          slug: 'pdf-merge',
          name: 'PDF Merge',
          shortDescription: 'Merge PDFs offline',
          iconName: 'call_merge',
          executionMode: 'offline',
          isPremium: false,
          isFeatured: true,
          isActive: true,
          minAppVersion: '1.0.0',
          sortOrder: 1,
          configJson: {},
        ),
        CatalogToolDto(
          id: 'tool-sum',
          categoryId: 'cat-pdf',
          slug: 'ai-summarizer',
          name: 'AI Text Summarizer',
          shortDescription: 'Removed standalone tool',
          iconName: 'auto_awesome',
          executionMode: 'online',
          isPremium: false,
          isFeatured: false,
          isActive: true,
          minAppVersion: '1.0.0',
          sortOrder: 2,
          configJson: {},
        ),
      ],
      featureFlags: {},
      themePalette: {},
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('CatalogBootstrap excludes removed categories, removed tools, and empty categories', () {
    final bootstrap = _sampleBootstrap();
    final available = bootstrap.availableCategories;
    expect(available.map((c) => c.slug).toList(), ['pdf-tools']);
    expect(bootstrap.findToolBySlug('ai-summarizer'), isNull);
    expect(bootstrap.findToolBySlug('pdf-merge'), isNotNull);
  });

  testWidgets('Home displays categories only and hides removed/empty/non-category sections', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final bootstrap = _sampleBootstrap();

    String? navigatedTo;
    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen()),
        GoRoute(
          path: AppRoutes.categoryDetailPattern,
          builder: (_, state) {
            navigatedTo = state.uri.path;
            return CategoryDetailsScreen(slug: state.pathParameters['slug']!);
          },
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          catalogBootstrapControllerProvider.overrideWith(
            () => _FakeBootstrapController(bootstrap),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(const Locale('en')),
          darkTheme: AppTheme.dark(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Explore Tools'), findsOneWidget);
    expect(find.text('PDF Tools'), findsOneWidget);
    expect(find.text('Empty Category'), findsNothing);
    expect(find.text('Recovery Assistant'), findsNothing);
    expect(find.text('Entertainment'), findsNothing);
    expect(find.text('Offers & Recharge'), findsNothing);
    expect(find.text('Featured Tools'), findsNothing);
    expect(find.text('Recently Used'), findsNothing);
    expect(find.text('PDF Merge'), findsNothing);
    expect(find.text('Welcome back'), findsNothing);

    // Verify all 4 AI Labs and DailyVibe are restored on Home.
    await tester.scrollUntilVisible(find.text('AI Labs'), 200);
    expect(find.text('AI Document Lab'), findsOneWidget);
    expect(find.text('AI Writing Lab'), findsOneWidget);
    expect(find.text('AI Vision Studio'), findsOneWidget);
    expect(find.text('AI Productivity Lab'), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(DailyVibePromoCard), 200);
    expect(find.byType(DailyVibePromoCard), findsOneWidget);

    await tester.scrollUntilVisible(find.text('PDF Tools'), -200);
    await tester.tap(find.text('PDF Tools'));
    await tester.pumpAndSettle();
    expect(navigatedTo, '/categories/pdf-tools');
    expect(find.text('PDF Merge'), findsOneWidget);
    expect(find.text('AI Text Summarizer'), findsNothing);
  });

  testWidgets('Removed category deep link fails gracefully without crashing', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final bootstrap = _sampleBootstrap();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          catalogBootstrapControllerProvider.overrideWith(
            () => _FakeBootstrapController(bootstrap),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CategoryDetailsScreen(slug: 'recovery-assistant'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('This category is unavailable or has no tools.'), findsOneWidget);
  });

  testWidgets('Profile renders Quick Access shortcuts including AI Labs and DailyVibe', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final bootstrap = _sampleBootstrap();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          catalogBootstrapControllerProvider.overrideWith(
            () => _FakeBootstrapController(bootstrap),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Quick Access'), findsOneWidget);
    expect(find.text('Recently Used'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('DailyVibe'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('AI Labs'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('AI Labs'), findsOneWidget);
  });

  testWidgets('Home renders cleanly in dark mode with 1.5x text scale without overflow', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final bootstrap = _sampleBootstrap();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          catalogBootstrapControllerProvider.overrideWith(
            () => _FakeBootstrapController(bootstrap),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.5),
            ),
            child: child!,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Explore Tools'), findsOneWidget);
    expect(find.text('PDF Tools'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('AI Labs'), 200);
    expect(find.text('AI Document Lab'), findsOneWidget);
    expect(find.text('AI Writing Lab'), findsOneWidget);
    expect(find.text('AI Vision Studio'), findsOneWidget);
    expect(find.text('AI Productivity Lab'), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(DailyVibePromoCard), 200);
    expect(find.byType(DailyVibePromoCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
