import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/bootstrap/app_bootstrap.dart';
import 'package:techhub_app/core/constants/app_durations.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/core/routing/app_router.dart';
import 'package:techhub_app/core/theme/app_theme.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';
import 'package:techhub_app/features/splash/splash_screen.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

const List<LocalizationsDelegate<dynamic>> _techHubLocalizationDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// Startup shell that displays a branded splash/error state while local
/// dependencies initialize, then mounts the root [ProviderScope] and [TechHubApp].
class TechHubBootstrapApp extends StatefulWidget {
  const TechHubBootstrapApp({super.key, this.loader, this.httpClientAdapter});

  final SharedPreferencesLoader? loader;
  final HttpClientAdapter? httpClientAdapter;

  @override
  State<TechHubBootstrapApp> createState() => _TechHubBootstrapAppState();
}

class _TechHubBootstrapAppState extends State<TechHubBootstrapApp> {
  late Future<SharedPreferences> _bootstrapFuture;

  @override
  void initState() {
    super.initState();
    _bootstrapFuture = _load();
  }

  Future<SharedPreferences> _load() {
    return (widget.loader ?? SharedPreferences.getInstance)();
  }

  void _retry() {
    setState(() {
      _bootstrapFuture = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: _bootstrapFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(LocaleController.defaultLocale),
            darkTheme: AppTheme.dark(LocaleController.defaultLocale),
            supportedLocales: LocaleController.supportedLocales,
            localizationsDelegates: _techHubLocalizationDelegates,
            home: BootstrapErrorScreen(onRetry: _retry),
          );
        }

        if (!snapshot.hasData) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(LocaleController.defaultLocale),
            darkTheme: AppTheme.dark(LocaleController.defaultLocale),
            supportedLocales: LocaleController.supportedLocales,
            localizationsDelegates: _techHubLocalizationDelegates,
            home: const SplashScreen(),
          );
        }

        return ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(snapshot.data!),
            if (widget.httpClientAdapter != null)
              httpClientAdapterOverrideProvider.overrideWithValue(
                widget.httpClientAdapter,
              ),
          ],
          child: const TechHubApp(),
        );
      },
    );
  }
}

/// Root TechHub+ router application wired to persisted theme, locale, and GoRouter.
class TechHubApp extends ConsumerWidget {
  const TechHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeControllerProvider);
    final locale = ref.watch(localeControllerProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appName,
      themeMode: themeMode,
      theme: AppTheme.light(locale),
      darkTheme: AppTheme.dark(locale),
      themeAnimationDuration: AppDurations.resolve(
        context,
        AppDurations.normal,
      ),
      themeAnimationCurve: Curves.easeInOut,
      locale: locale,
      supportedLocales: LocaleController.supportedLocales,
      localizationsDelegates: _techHubLocalizationDelegates,
      routerConfig: router,
    );
  }
}
