import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/auth/domain/auth_state.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';

import '../../core/network/auth_interceptor_test.dart';

ResponseBody _json(Object body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: const {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

Map<String, dynamic> _userJson({
  String id = 'user-1',
  String email = 'arjun@example.com',
  String fullName = 'Arjun Mehta',
}) {
  return {
    'id': id,
    'email': email,
    'full_name': fullName,
    'role': 'user',
    'is_active': true,
    'is_premium': false,
    'last_login_at': '2026-12-18T10:00:00Z',
    'created_at': '2026-12-18T09:00:00Z',
  };
}

Map<String, dynamic> _tokenPairJson({
  required String accessToken,
  required String refreshToken,
  String fullName = 'Arjun Mehta',
}) {
  return {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'token_type': 'bearer',
    'expires_in': 1800,
    'user': _userJson(fullName: fullName),
  };
}

ProviderContainer _createAuthContainer({
  required InMemoryTokenStorage storage,
  required MockHttpClientAdapter adapter,
}) {
  return ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(
        const AppConfig(
          environment: AppEnvironment.dev,
          apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
          enableHttpLogging: false,
        ),
      ),
      tokenStorageProvider.overrideWithValue(storage),
      httpClientAdapterOverrideProvider.overrideWithValue(adapter),
    ],
  );
}

void main() {
  group('AuthController unit tests', () {
    test('enters guest state initially when no tokens are stored', () async {
      final storage = InMemoryTokenStorage();
      final adapter = MockHttpClientAdapter((_, _) async => _json({}, 200));
      final container = _createAuthContainer(
        storage: storage,
        adapter: adapter,
      );
      addTearDown(container.dispose);

      await container.read(authControllerProvider.notifier).initialize();

      final state = container.read(authControllerProvider);
      expect(state.status, AuthStatus.guest);
      expect(state.isGuest, isTrue);
      expect(state.isAuthenticated, isFalse);
      expect(adapter.recordedRequests, isEmpty);
    });

    test(
      'login succeeds, saves tokens securely, and authenticates user',
      () async {
        final storage = InMemoryTokenStorage();
        final adapter = MockHttpClientAdapter((options, _) async {
          expect(options.path, ApiEndpoints.login);
          return _json(
            _tokenPairJson(
              accessToken: 'jwt-access-1',
              refreshToken: 'opaque-refresh-1',
            ),
            200,
          );
        });

        final container = _createAuthContainer(
          storage: storage,
          adapter: adapter,
        );
        addTearDown(container.dispose);
        await container.read(authControllerProvider.notifier).initialize();

        final ok = await container
            .read(authControllerProvider.notifier)
            .login(email: 'arjun@example.com', password: 'StrongPassword123!');

        expect(ok, isTrue);
        final state = container.read(authControllerProvider);
        expect(state.status, AuthStatus.authenticated);
        expect(state.user?.email, 'arjun@example.com');
        expect(await storage.getAccessToken(), 'jwt-access-1');
        expect(await storage.getRefreshToken(), 'opaque-refresh-1');
      },
    );

    test('failed login surfaces error without persisting tokens', () async {
      final storage = InMemoryTokenStorage();
      final adapter = MockHttpClientAdapter((options, _) async {
        return _json({
          'error': {
            'code': 'UNAUTHORIZED',
            'message': 'Invalid email or password',
            'details': null,
          },
        }, 401);
      });

      final container = _createAuthContainer(
        storage: storage,
        adapter: adapter,
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.notifier).initialize();

      final ok = await container
          .read(authControllerProvider.notifier)
          .login(email: 'arjun@example.com', password: 'wrong-password');

      expect(ok, isFalse);
      final state = container.read(authControllerProvider);
      expect(state.status, AuthStatus.guest);
      expect(state.errorCode, 'UNAUTHORIZED');
      expect(await storage.hasTokens(), isFalse);
    });

    test('registration succeeds and handles 409 conflict cleanly', () async {
      final storage = InMemoryTokenStorage();
      var returnConflict = false;
      final adapter = MockHttpClientAdapter((options, _) async {
        expect(options.path, ApiEndpoints.register);
        if (returnConflict) {
          return _json({
            'error': {
              'code': 'CONFLICT',
              'message': 'Email already registered',
              'details': null,
            },
          }, 409);
        }
        return _json(
          _tokenPairJson(
            accessToken: 'reg-jwt',
            refreshToken: 'reg-refresh',
            fullName: 'Priya Sen',
          ),
          201,
        );
      });

      final container = _createAuthContainer(
        storage: storage,
        adapter: adapter,
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.notifier).initialize();

      final created = await container
          .read(authControllerProvider.notifier)
          .register(
            email: 'priya@example.com',
            password: 'StrongPassword123!',
            fullName: 'Priya Sen',
          );
      expect(created, isTrue);
      expect(
        container.read(authControllerProvider).user?.fullName,
        'Priya Sen',
      );

      await container.read(authControllerProvider.notifier).logout();
      returnConflict = true;

      final conflict = await container
          .read(authControllerProvider.notifier)
          .register(
            email: 'priya@example.com',
            password: 'StrongPassword123!',
            fullName: 'Priya Sen',
          );
      expect(conflict, isFalse);
      expect(container.read(authControllerProvider).errorCode, 'CONFLICT');
    });

    test('logout clears local tokens even if backend logout fails', () async {
      final storage = InMemoryTokenStorage();
      await storage.saveTokens(accessToken: 'acc-1', refreshToken: 'ref-1');

      final adapter = MockHttpClientAdapter((options, _) async {
        if (options.path == ApiEndpoints.currentUser) {
          return _json(_userJson(), 200);
        }
        return _json({
          'error': {
            'code': 'INTERNAL_SERVER_ERROR',
            'message': 'Server unavailable',
            'details': null,
          },
        }, 503);
      });

      final container = _createAuthContainer(
        storage: storage,
        adapter: adapter,
      );
      addTearDown(container.dispose);
      await container.read(authControllerProvider.notifier).initialize();
      expect(container.read(authControllerProvider).isAuthenticated, isTrue);

      await container.read(authControllerProvider.notifier).logout();

      final state = container.read(authControllerProvider);
      expect(state.status, AuthStatus.guest);
      expect(state.justSignedOut, isTrue);
      expect(await storage.hasTokens(), isFalse);
    });

    test(
      'session restoration refreshes expired access token transparently',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'expired-acc',
          refreshToken: 'valid-ref',
        );

        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.currentUser &&
              options.headers['Authorization'] == 'Bearer expired-acc') {
            return _json({
              'error': {
                'code': 'UNAUTHORIZED',
                'message': 'Expired token',
                'details': null,
              },
            }, 401);
          }
          if (options.path == ApiEndpoints.refresh) {
            return _json(
              _tokenPairJson(
                accessToken: 'refreshed-acc',
                refreshToken: 'rotated-ref',
              ),
              200,
            );
          }
          if (options.path == ApiEndpoints.currentUser &&
              options.headers['Authorization'] == 'Bearer refreshed-acc') {
            return _json(_userJson(), 200);
          }
          return _json({}, 500);
        });

        final container = _createAuthContainer(
          storage: storage,
          adapter: adapter,
        );
        addTearDown(container.dispose);

        await container.read(authControllerProvider.notifier).initialize();

        final state = container.read(authControllerProvider);
        expect(state.status, AuthStatus.authenticated);
        expect(await storage.getAccessToken(), 'refreshed-acc');
        expect(await storage.getRefreshToken(), 'rotated-ref');
      },
    );

    test(
      'session restoration clears tokens and enters guest/sessionExpired on refresh failure',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'expired-acc',
          refreshToken: 'revoked-ref',
        );

        final adapter = MockHttpClientAdapter((options, _) async {
          return _json({
            'error': {
              'code': 'UNAUTHORIZED',
              'message': 'Session revoked',
              'details': null,
            },
          }, 401);
        });

        final container = _createAuthContainer(
          storage: storage,
          adapter: adapter,
        );
        addTearDown(container.dispose);

        await container.read(authControllerProvider.notifier).initialize();

        final state = container.read(authControllerProvider);
        expect(state.status, AuthStatus.sessionExpired);
        expect(state.isGuest, isTrue);
        expect(state.isAuthenticated, isFalse);
        expect(await storage.hasTokens(), isFalse);
      },
    );

    test(
      'prevents duplicate concurrent login requests and handles deleteAccount',
      () async {
        final storage = InMemoryTokenStorage();
        final completer = Completer<ResponseBody>();
        var loginHits = 0;

        final adapter = MockHttpClientAdapter((options, _) {
          if (options.path == ApiEndpoints.login) {
            loginHits++;
            return completer.future;
          }
          if (options.path == ApiEndpoints.account &&
              options.method == 'DELETE') {
            return Future.value(
              _json({'message': 'Account and synced data deleted'}, 200),
            );
          }
          return Future.value(_json({}, 500));
        });

        final container = _createAuthContainer(
          storage: storage,
          adapter: adapter,
        );
        addTearDown(container.dispose);
        await container.read(authControllerProvider.notifier).initialize();

        final notifier = container.read(authControllerProvider.notifier);
        final first = notifier.login(
          email: 'a@b.com',
          password: 'Password123!',
        );
        final second = notifier.login(
          email: 'a@b.com',
          password: 'Password123!',
        );

        completer.complete(
          _json(
            _tokenPairJson(accessToken: 'acc-1', refreshToken: 'ref-1'),
            200,
          ),
        );

        expect(await first, isTrue);
        expect(await second, isFalse);
        expect(loginHits, 1);

        final deleted = await notifier.deleteAccount();
        expect(deleted, isTrue);
        expect(container.read(authControllerProvider).isGuest, isTrue);
        expect(await storage.hasTokens(), isFalse);
      },
    );
  });
}
