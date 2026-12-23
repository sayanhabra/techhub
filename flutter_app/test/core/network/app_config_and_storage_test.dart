import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/storage/secure_token_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppConfig', () {
    test('uses Render dev API URL and timeouts by default in dev', () {
      final config = AppConfig.fromEnvironment(environmentOverride: 'dev');

      expect(config.environment, AppEnvironment.dev);
      expect(config.apiBaseUrl, 'https://techhub-api-dev.onrender.com/api/v1');
      expect(config.rootBaseUrl, 'https://techhub-api-dev.onrender.com');
      expect(config.connectTimeout, const Duration(seconds: 20));
      expect(config.receiveTimeout, const Duration(seconds: 30));
      expect(config.sendTimeout, const Duration(seconds: 30));
      expect(config.firstRequestConnectTimeout, const Duration(seconds: 30));
      expect(config.firstRequestReceiveTimeout, const Duration(seconds: 90));
    });

    test('supports physical device LAN override and strips trailing slash', () {
      final config = AppConfig.fromEnvironment(
        environmentOverride: 'dev',
        apiBaseUrlOverride: 'http://192.168.1.42:8000/api/v1/',
      );

      expect(config.apiBaseUrl, 'http://192.168.1.42:8000/api/v1');
      expect(config.rootBaseUrl, 'http://192.168.1.42:8000');
    });

    test('rejects missing or non-HTTPS URL in production', () {
      expect(
        () => AppConfig.fromEnvironment(
          environmentOverride: 'prod',
          apiBaseUrlOverride: '',
        ),
        throwsStateError,
      );

      expect(
        () => AppConfig.fromEnvironment(
          environmentOverride: 'prod',
          apiBaseUrlOverride: 'http://api.techhub.example/api/v1',
        ),
        throwsStateError,
      );

      expect(
        () => AppConfig.fromEnvironment(
          environmentOverride: 'prod',
          apiBaseUrlOverride: AppConfig.defaultDevApiBaseUrl,
        ),
        throwsStateError,
      );

      expect(
        () => AppConfig.fromEnvironment(
          environmentOverride: 'prod',
          apiBaseUrlOverride: 'https://10.0.2.2:8000/api/v1',
        ),
        throwsStateError,
      );
    });

    test('supports staging release targeting explicit or dev URL', () {
      final config = AppConfig.fromEnvironment(
        environmentOverride: 'staging',
        apiBaseUrlOverride: AppConfig.defaultDevApiBaseUrl,
      );

      expect(config.environment, AppEnvironment.staging);
      expect(config.apiBaseUrl, AppConfig.defaultDevApiBaseUrl);
    });

    test('accepts HTTPS URL in production with logging disabled', () {
      final config = AppConfig.fromEnvironment(
        environmentOverride: 'prod',
        apiBaseUrlOverride: 'https://api.techhub.example/api/v1',
      );

      expect(config.environment, AppEnvironment.prod);
      expect(config.apiBaseUrl, 'https://api.techhub.example/api/v1');
      expect(config.enableHttpLogging, isFalse);
      expect(config.connectTimeout, const Duration(seconds: 20));
      expect(config.receiveTimeout, const Duration(seconds: 30));
      expect(config.sendTimeout, const Duration(seconds: 30));
      expect(config.firstRequestReceiveTimeout, const Duration(seconds: 90));
      expect(config.apiBaseUrl, isNot(contains('10.0.2.2')));
      expect(config.apiBaseUrl, isNot(contains('127.0.0.1')));
    });
  });

  group('Dio & Riverpod providers', () {
    test('provides single configured Dio instance and overrides cleanly', () {
      final config = AppConfig.fromEnvironment(
        environmentOverride: 'dev',
        apiBaseUrlOverride: 'http://192.168.0.10:8000/api/v1',
      );

      final container = ProviderContainer(
        overrides: [appConfigProvider.overrideWithValue(config)],
      );
      addTearDown(container.dispose);

      final dio1 = container.read(dioProvider);
      final dio2 = container.read(dioProvider);

      expect(identical(dio1, dio2), isTrue);
      expect(dio1.options.baseUrl, 'http://192.168.0.10:8000/api/v1');
      expect(dio1.options.connectTimeout, config.connectTimeout);
      expect(dio1.options.receiveTimeout, config.receiveTimeout);
      expect(dio1.options.sendTimeout, config.sendTimeout);
      expect(dio1.options.contentType, 'application/json');
      expect(dio1.options.headers['accept'], 'application/json');
    });
  });

  group('SecureTokenStorage', () {
    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
    });

    test(
      'saves, reads, checks, and clears access and refresh tokens',
      () async {
        final storage = SecureTokenStorage();

        expect(await storage.hasTokens(), isFalse);
        expect(await storage.getAccessToken(), isNull);
        expect(await storage.getRefreshToken(), isNull);

        await storage.saveAccessToken('acc-1');
        expect(await storage.hasTokens(), isFalse);

        await storage.saveRefreshToken('ref-1');
        expect(await storage.hasTokens(), isTrue);
        expect(await storage.getAccessToken(), 'acc-1');
        expect(await storage.getRefreshToken(), 'ref-1');

        await storage.saveTokens(accessToken: 'acc-2', refreshToken: 'ref-2');
        expect(await storage.getAccessToken(), 'acc-2');
        expect(await storage.getRefreshToken(), 'ref-2');

        await storage.clearTokens();
        expect(await storage.hasTokens(), isFalse);
        expect(await storage.getAccessToken(), isNull);
        expect(await storage.getRefreshToken(), isNull);
      },
    );
  });
}
