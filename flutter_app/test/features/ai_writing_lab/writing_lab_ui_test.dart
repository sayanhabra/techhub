import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/theme/app_theme.dart';
import 'package:techhub_app/features/ai_writing_lab/data/writing_catalog.dart';
import 'package:techhub_app/features/ai_writing_lab/presentation/providers/writing_dashboard_provider.dart';
import 'package:techhub_app/features/ai_writing_lab/presentation/screens/writing_dashboard_screen.dart';
import 'package:techhub_app/features/ai_writing_lab/presentation/widgets/writing_loading_card.dart';
import 'package:techhub_app/features/ai_writing_lab/presentation/widgets/writing_result_engine.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/l10n/generated/app_localizations_en.dart';

void main() {
  test('writingCatalog contains exactly 20 distinct tools', () {
    final l10n = AppLocalizationsEn();
    final tools = writingCatalog(l10n, const {});
    expect(tools.length, 20);
    expect(tools.map((t) => t.id).toSet().length, 20);
  });

  testWidgets('WritingDashboardScreen renders cleanly in dark mode at 1.5x text scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          writingDashboardProvider.overrideWith(
            (ref) async => (
              costs: const {'content_writer': 3, 'grammar_corrector': 1},
              enabled: const {'content_writer', 'grammar_corrector'},
              rules: const <String, Map<String, dynamic>>{},
              premium: const <String>{},
              maxInput: 8000,
              upgrade: null,
              packs: null,
            ),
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
          home: const WritingDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AI Writing Lab'), findsOneWidget);
    expect(find.text('2 / 20'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('WritingLoadingCard and WritingResultEngine render without overflow', (
    tester,
  ) async {
    var copiedShare = '';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Locale('en')),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const WritingLoadingCard(
                title: 'Generating draft…',
                subtitle: 'Please wait',
              ),
              const SizedBox(height: 16),
              WritingResultEngine(
                title: 'Summary Result',
                bodyText: 'Clean, distraction-free generated output.',
                bullets: const ['First key point', 'Second key point'],
                creditsUsed: 2,
                remainingCredits: 18,
                onShare: (text) => copiedShare = text,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Generating draft…'), findsOneWidget);
    expect(find.text('Summary Result'), findsOneWidget);
    await tester.tap(find.text('Share'));
    expect(copiedShare, 'Clean, distraction-free generated output.');
    expect(tester.takeException(), isNull);
  });
}
