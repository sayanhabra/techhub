import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/app.dart';
import 'package:techhub_app/features/home/presentation/home_screen.dart';
import 'package:techhub_app/features/splash/splash_screen.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('TechHubBootstrapApp displays SplashScreen then mounts HomeScreen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final completer = Completer<SharedPreferences>();

    await tester.pumpWidget(
      TechHubBootstrapApp(loader: () => completer.future),
    );
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Preparing your toolkit...'), findsOneWidget);

    completer.complete(await SharedPreferences.getInstance());
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('TechHubBootstrapApp recovers gracefully on initialization error',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    var shouldFail = true;

    await tester.pumpWidget(
      TechHubBootstrapApp(
        loader: () async {
          if (shouldFail) {
            throw Exception('Storage unavailable');
          }
          return SharedPreferences.getInstance();
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BootstrapErrorScreen), findsOneWidget);
    expect(find.text('Could not start TechHub+'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
