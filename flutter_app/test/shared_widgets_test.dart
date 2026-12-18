import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/app.dart';
import 'package:techhub_app/core/constants/app_durations.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/routing/app_router.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_theme.dart';
import 'package:techhub_app/core/widgets/widgets.dart';

Widget _wrapWithTheme(Widget child, {bool disableAnimations = false}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: MaterialApp(
      theme: AppTheme.light(const Locale('en')),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('TechHubPrimaryButton handles tap and disables during loading', (
    WidgetTester tester,
  ) async {
    var tapCount = 0;

    await tester.pumpWidget(
      _wrapWithTheme(
        TechHubPrimaryButton(
          label: 'Run Tool',
          icon: Icons.play_arrow_rounded,
          onPressed: () => tapCount++,
        ),
      ),
    );

    await tester.tap(find.text('Run Tool'));
    await tester.pump();
    expect(tapCount, 1);

    await tester.pumpWidget(
      _wrapWithTheme(
        TechHubPrimaryButton(
          label: 'Run Tool',
          isLoading: true,
          onPressed: () => tapCount++,
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Run Tool'));
    await tester.pump();
    expect(tapCount, 1);
  });

  testWidgets('TechHubSecondaryButton triggers callback when enabled', (
    WidgetTester tester,
  ) async {
    var tapped = false;

    await tester.pumpWidget(
      _wrapWithTheme(
        TechHubSecondaryButton(label: 'Cancel', onPressed: () => tapped = true),
      ),
    );

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('TechHubCard supports tap interaction and semantics', (
    WidgetTester tester,
  ) async {
    final semanticsHandle = tester.ensureSemantics();
    try {
      var tapped = false;

      await tester.pumpWidget(
        _wrapWithTheme(
          TechHubCard(
            semanticLabel: 'Sample Tool Card',
            onTap: () => tapped = true,
            child: const Text('Inside Card'),
          ),
        ),
      );

      expect(find.text('Inside Card'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Sample Tool Card')), findsOneWidget);

      await tester.tap(find.text('Inside Card'));
      await tester.pump();
      expect(tapped, isTrue);
    } finally {
      semanticsHandle.dispose();
    }
  });

  testWidgets(
    'TechHubTextField displays label, hint, error, and updates text',
    (WidgetTester tester) async {
      String latestValue = '';

      await tester.pumpWidget(
        _wrapWithTheme(
          TechHubTextField(
            label: 'Search Label',
            hintText: 'Type here',
            errorText: 'Required field',
            onChanged: (value) => latestValue = value,
          ),
        ),
      );

      expect(find.text('Search Label'), findsOneWidget);
      expect(find.text('Type here'), findsOneWidget);
      expect(find.text('Required field'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'PDF Merge');
      expect(latestValue, 'PDF Merge');
    },
  );

  testWidgets('TechHubSectionHeader and TechHubEmptyState handle actions', (
    WidgetTester tester,
  ) async {
    var headerTapped = false;
    var retryTapped = false;

    await tester.pumpWidget(
      _wrapWithTheme(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TechHubSectionHeader(
              title: 'Popular Tools',
              subtitle: 'Offline ready',
              actionLabel: 'See All',
              onActionTap: () => headerTapped = true,
            ),
            TechHubEmptyState(
              title: 'Nothing here',
              subtitle: 'Try refreshing later',
              actionLabel: 'Retry',
              onAction: () => retryTapped = true,
            ),
          ],
        ),
      ),
    );

    expect(find.text('Popular Tools'), findsOneWidget);
    expect(find.text('Offline ready'), findsOneWidget);

    await tester.tap(find.text('See All'));
    await tester.pump();
    expect(headerTapped, isTrue);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(retryTapped, isTrue);
  });

  testWidgets('TechHubLoadingIndicator displays progress and optional label', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithTheme(const TechHubLoadingIndicator(label: 'Preparing...')),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Preparing...'), findsOneWidget);
  });

  testWidgets('AppDurations.resolve respects MediaQuery.disableAnimations', (
    WidgetTester tester,
  ) async {
    late Duration resolvedNormal;
    late Duration resolvedDisabled;

    await tester.pumpWidget(
      _wrapWithTheme(
        Builder(
          builder: (context) {
            resolvedNormal = AppDurations.resolve(context, AppDurations.normal);
            return const SizedBox.shrink();
          },
        ),
        disableAnimations: false,
      ),
    );
    expect(resolvedNormal, AppDurations.normal);

    await tester.pumpWidget(
      _wrapWithTheme(
        Builder(
          builder: (context) {
            resolvedDisabled = AppDurations.resolve(
              context,
              AppDurations.normal,
            );
            return const SizedBox.shrink();
          },
        ),
        disableAnimations: true,
      ),
    );
    expect(resolvedDisabled, Duration.zero);
  });

  testWidgets('DesignSystemPreviewScreen allows switching theme and language', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          initialLocationProvider.overrideWithValue(AppRoutes.designSystem),
        ],
        child: const TechHubApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Dark mode segment
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(prefs.getString('techhub_theme_mode'), 'dark');

    // Verify all 3 native language labels are shown and switch bn -> hi
    expect(find.text('English'), findsOneWidget);
    expect(find.text('বাংলা'), findsOneWidget);
    expect(find.text('हिन्दी'), findsOneWidget);

    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();
    expect(prefs.getString('techhub_locale_code'), 'bn');
    expect(find.text('ডিজাইন সিস্টেম প্রিভিউ'), findsOneWidget);

    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();
    expect(prefs.getString('techhub_locale_code'), 'hi');
    expect(find.text('डिज़ाइन सिस्टम प्रीव्यू'), findsOneWidget);
  });
}
