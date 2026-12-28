import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/theme/app_theme.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';
import 'package:techhub_app/features/daily_vibe/presentation/screens/daily_vibe_favorites_screen.dart';
import 'package:techhub_app/features/daily_vibe/presentation/screens/daily_vibe_quote_detail_screen.dart';
import 'package:techhub_app/features/daily_vibe/presentation/widgets/daily_vibe_promo_card.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('DailyVibePromoCard renders without overflow in light mode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.light(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: DailyVibePromoCard(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DailyVibePromoCard), findsOneWidget);
    expect(find.text('DailyVibe'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('DailyVibeQuoteDetailScreen renders cleanly in dark mode at 1.5x text scale', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final quote = Quote(
      id: 'q1',
      text: 'Small consistent steps compound into lasting results.',
      language: QuoteLanguage.en,
      categorySlug: 'motivation',
      categoryName: 'Motivation',
      tone: QuoteTone.inspiring,
      createdAt: DateTime.utc(2026, 12, 28),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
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
          home: DailyVibeQuoteDetailScreen(
            quoteId: quote.id,
            initialQuote: quote,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(quote.text), findsOneWidget);
    expect(find.text('Motivation'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('DailyVibeFavoritesScreen renders tabs and empty state', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.light(const Locale('en')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DailyVibeFavoritesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TabBar), findsOneWidget);
    expect(find.text('No Favorites Yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
