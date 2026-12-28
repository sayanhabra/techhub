import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/theme/app_theme.dart';
import 'package:techhub_app/features/ai_productivity_lab/domain/productivity.dart';
import 'package:techhub_app/features/ai_productivity_lab/presentation/dashboard.dart';
import 'package:techhub_app/features/ai_productivity_lab/presentation/providers.dart';
import 'package:techhub_app/features/ai_productivity_lab/presentation/workspace.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ProductivityTool enum exposes 20 distinct tools across 4 categories', () {
    expect(ProductivityTool.values.length, 20);
    expect(ProductivityTool.values.map((t) => t.id).toSet().length, 20);
    expect(ProductivityCategory.values.length, 4);
  });

  testWidgets('ProductivityDashboard renders cleanly in dark mode at 1.5x text scale', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          productivityCatalogProvider.overrideWith(
            (_) async => ProductivityCatalog.offline,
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
          home: const ProductivityDashboard(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProductivityDashboard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProductivityWorkspace renders tool header cleanly in light mode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          productivityCatalogProvider.overrideWith(
            (_) async => ProductivityCatalog.offline,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ProductivityWorkspace(
            tool: ProductivityTool.dailyPlanner,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProductivityWorkspace), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
