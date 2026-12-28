import 'package:flutter/foundation.dart';

/// Supported deployment environments configured via `--dart-define=APP_ENV`.
enum AppEnvironment {
  dev,
  staging,
  prod;

  static AppEnvironment fromString(String value) {
    return switch (value.trim().toLowerCase()) {
      'prod' || 'production' => AppEnvironment.prod,
      'staging' => AppEnvironment.staging,
      _ => AppEnvironment.dev,
    };
  }
}

/// Centralized, immutable runtime configuration for networking, branding, and logging.
///
/// SECURITY RULE: `internalTesting` (`--dart-define=INTERNAL_TESTING=true`)
/// ONLY controls build presentation, diagnostics, and environment tagging.
/// It must NEVER independently unlock premium features or backend privileges.
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    this.internalTesting = false,
    this.connectTimeout = const Duration(seconds: 20),
    this.receiveTimeout = const Duration(seconds: 30),
    this.sendTimeout = const Duration(seconds: 30),
    this.firstRequestConnectTimeout = const Duration(seconds: 30),
    this.firstRequestReceiveTimeout = const Duration(seconds: 90),
    this.enableHttpLogging = false,
  });

  /// Compile-time build flag (always defaults to `false` / production).
  static const bool defaultInternalTesting = bool.fromEnvironment(
    'INTERNAL_TESTING',
    defaultValue: false,
  );

  /// Default hosted development API base URL on Render.
  static const String defaultDevApiBaseUrl =
      'https://techhub-api-dev.onrender.com/api/v1';

  /// Local Android emulator base URL for reaching a local FastAPI host.
  static const String defaultEmulatorApiBaseUrl = 'http://10.0.2.2:8000/api/v1';

  /// Default base URL when running directly on a local desktop/iOS host.
  static const String defaultLocalhostApiBaseUrl =
      'http://127.0.0.1:8000/api/v1';

  final AppEnvironment environment;
  final String apiBaseUrl;
  final bool internalTesting;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final Duration sendTimeout;
  final Duration firstRequestConnectTimeout;
  final Duration firstRequestReceiveTimeout;
  final bool enableHttpLogging;

  bool get isInternalBuild => internalTesting;
  bool get isProductionBuild => !internalTesting && environment == AppEnvironment.prod;
  String get environmentName => internalTesting ? 'internal' : environment.name;
  String get appDisplayName => internalTesting ? 'TechHub+ Beta' : 'TechHub+';
  /// Default build-level ad switch; always gated further by server entitlement.
  bool get enableAds => !internalTesting;
  bool get enableInternalDiagnostics => internalTesting || kDebugMode;
  String get firebaseEnvironment => environmentName;
  String get crashlyticsEnvironment => environmentName;
  String get analyticsEnvironment => environmentName;

  /// Root host URL without `/api/v1`, used for root endpoints like `/health/live`.
  String get rootBaseUrl {
    const suffix = '/api/v1';
    if (apiBaseUrl.endsWith(suffix)) {
      return apiBaseUrl.substring(0, apiBaseUrl.length - suffix.length);
    }
    return apiBaseUrl;
  }

  /// Resolves compile-time environment values from `--dart-define`.
  ///
  /// - `APP_ENV`: `dev` (default), `staging`, or `prod`.
  /// - `INTERNAL_TESTING`: `false` (default) or `true` (internal beta build only).
  /// - `API_BASE_URL`: Explicit base URL (e.g. physical-device LAN IP in dev,
  ///   or required HTTPS URL in production).
  factory AppConfig.fromEnvironment({
    String? environmentOverride,
    String? apiBaseUrlOverride,
    bool? internalTestingOverride,
  }) {
    const envRaw = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    const urlRaw = String.fromEnvironment('API_BASE_URL', defaultValue: '');

    final env = AppEnvironment.fromString(environmentOverride ?? envRaw);
    final configuredUrl = (apiBaseUrlOverride ?? urlRaw).trim();
    final isInternal = internalTestingOverride ?? defaultInternalTesting;

    if (env == AppEnvironment.prod) {
      if (configuredUrl.isEmpty) {
        throw StateError(
          'API_BASE_URL must be provided via --dart-define when APP_ENV=prod.',
        );
      }
      final normalizedUrl = _stripTrailingSlash(configuredUrl);
      if (!normalizedUrl.startsWith('https://')) {
        throw StateError('API_BASE_URL must use HTTPS when APP_ENV=prod.');
      }
      final uri = Uri.tryParse(normalizedUrl);
      final host = uri?.host.toLowerCase() ?? '';
      if (uri == null || host.isEmpty) {
        throw StateError('API_BASE_URL must be a valid HTTPS URL.');
      }
      final devHost = Uri.parse(defaultDevApiBaseUrl).host.toLowerCase();
      const localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};
      if (host == devHost || localHosts.contains(host)) {
        throw StateError(
          'API_BASE_URL cannot point to a development or local host when APP_ENV=prod.',
        );
      }
      return AppConfig(
        environment: env,
        apiBaseUrl: normalizedUrl,
        internalTesting: isInternal,
        enableHttpLogging: false,
      );
    }

    final resolvedUrl = configuredUrl.isNotEmpty
        ? _stripTrailingSlash(configuredUrl)
        : defaultDevApiBaseUrl;

    return AppConfig(
      environment: env,
      apiBaseUrl: resolvedUrl,
      internalTesting: isInternal,
      enableHttpLogging: kDebugMode,
    );
  }

  static String _stripTrailingSlash(String url) {
    if (url.endsWith('/')) {
      return url.substring(0, url.length - 1);
    }
    return url;
  }
}
