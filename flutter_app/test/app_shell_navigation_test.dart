import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/app.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/routing/app_router.dart';
import 'package:techhub_app/features/catalog/presentation/tool_detail_placeholder_screen.dart';
import 'package:techhub_app/features/favorites/presentation/favorites_screen.dart';
import 'package:techhub_app/features/home/presentation/home_screen.dart';
import 'package:techhub_app/features/profile/presentation/profile_screen.dart';
import 'package:techhub_app/features/profile/presentation/profile_subpages.dart';
import 'package:techhub_app/features/routing/not_found_screen.dart';

Future<SharedPreferences> _pumpApp(
  WidgetTester tester, {
  String initialLocation = '/home',
  Size viewportSize = const Size(412, 892),
}) async {
  tester.view.physicalSize = viewportSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        initialLocationProvider.overrideWithValue(initialLocation),
      ],
      child: const TechHubApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Bottom navigation shows 4 destinations and switches tabs cleanly',
      (WidgetTester tester) async {
    await _pumpApp(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Preview catalog — live backend sync starts in Phase 6.'),
        findsOneWidget);

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.byType(FavoritesScreen), findsOneWidget);
    expect(find.text('No favorite tools yet'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Guest User'), findsOneWidget);
  });

  testWidgets('Tablet viewport switches shell to NavigationRail',
      (WidgetTester tester) async {
    await _pumpApp(tester, viewportSize: const Size(900, 800));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Small phone viewport renders Home without overflow',
      (WidgetTester tester) async {
    await _pumpApp(tester, viewportSize: const Size(320, 568));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home screen sections and notification feedback work',
      (WidgetTester tester) async {
    await _pumpApp(tester);

    expect(find.text('TechHub+'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Your Private Mobile Toolbox'), findsOneWidget);
    expect(find.text('Popular Tools'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pump();
    expect(
      find.text('Notifications will be available in a future release.'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Tool Categories'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Tool Categories'), findsOneWidget);
  });

  testWidgets('Explore search filters tools, handles empty search, and preserves tab state',
      (WidgetTester tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'QR Code');
    await tester.pumpAndSettle();
    expect(find.text('QR Code Generator'), findsOneWidget);
    expect(find.text('Merge PDF'), findsNothing);

    // Switch away and back — search state is preserved by StatefulShellRoute.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('QR Code Generator'), findsOneWidget);

    // Empty search state + clear filters
    await tester.enterText(find.byType(TextField), 'nonexistent_xyz_tool');
    await tester.pumpAndSettle();
    expect(find.text('No matching tools'), findsOneWidget);

    await tester.tap(find.text('Clear Filters').last);
    await tester.pumpAndSettle();
    expect(find.text('Merge PDF'), findsOneWidget);
  });

  testWidgets('Favorites supports adding from Home and removing on Favorites tab',
      (WidgetTester tester) async {
    await _pumpApp(tester);

    // Favorite first tool card on Home
    await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('No favorite tools yet'), findsNothing);
    expect(find.text('Merge PDF'), findsOneWidget);

    // Remove favorite from Favorites tab -> empty state returns
    await tester.tap(find.byIcon(Icons.favorite_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('No favorite tools yet'), findsOneWidget);
  });

  testWidgets('Profile supports persisted theme & language switching and subpage navigation',
      (WidgetTester tester) async {
    final prefs = await _pumpApp(tester);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Switch theme to Dark
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(prefs.getString('techhub_theme_mode'), 'dark');

    // Switch language to Hindi
    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();
    expect(prefs.getString('techhub_locale_code'), 'hi');
    expect(find.text('अतिथि उपयोगकर्ता'), findsOneWidget);

    // Navigate to Privacy Policy & back
    await tester.scrollUntilVisible(find.text('गोपनीयता नीति'), 200);
    await tester.tap(find.text('गोपनीयता नीति'));
    await tester.pumpAndSettle();
    expect(find.byType(LegalInfoScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('Deep links and unknown routes resolve properly',
      (WidgetTester tester) async {
    await _pumpApp(tester, initialLocation: '/tools/merge-pdf');
    expect(find.byType(ToolDetailPlaceholderScreen), findsOneWidget);
    expect(find.text('Merge PDF'), findsWidgets);

    await _pumpApp(tester, initialLocation: '/missing-route-123');
    expect(find.byType(NotFoundScreen), findsOneWidget);

    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
