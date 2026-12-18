import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/api_interceptors.dart';
import 'package:techhub_app/core/network/dio_client.dart';
import 'package:techhub_app/core/storage/secure_token_storage.dart';

class InMemoryTokenStorage implements TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<void> saveAccessToken(String token) async => _access = token;

  @override
  Future<void> saveRefreshToken(String token) async => _refresh = token;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<String?> getAccessToken() async => _access;

  @override
  Future<String?> getRefreshToken() async => _refresh;

  @override
  Future<void> clearTokens() async {
    _access = null;
    _refresh = null;
  }

  @override
  Future<bool> hasTokens() async =>
      (_access?.isNotEmpty ?? false) && (_refresh?.isNotEmpty ?? false);
}

typedef MockTransportHandler =
    Future<ResponseBody> Function(RequestOptions options, int callIndex);

class MockHttpClientAdapter implements HttpClientAdapter {
  MockHttpClientAdapter(this._handler);

  final MockTransportHandler _handler;
  final List<RequestOptions> recordedRequests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    recordedRequests.add(options);
    return _handler(options, recordedRequests.length);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(
  Object body,
  int statusCode, {
  Map<String, List<String>>? headers,
}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      ...?headers,
    },
  );
}

Map<String, dynamic> _sampleTokenResponse({
  required String accessToken,
  required String refreshToken,
}) {
  return {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'token_type': 'bearer',
    'expires_in': 1800,
    'user': {
      'id': '00000000-0000-0000-0000-000000000001',
      'email': 'tester@example.com',
      'full_name': 'Test User',
      'role': 'user',
      'is_active': true,
      'is_premium': false,
      'last_login_at': null,
      'created_at': '2026-12-18T10:00:00Z',
    },
  };
}

void main() {
  const testConfig = AppConfig(
    environment: AppEnvironment.dev,
    apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
    enableHttpLogging: false,
  );

  group('AuthInterceptor & DioClient', () {
    test(
      'attaches Bearer token on protected endpoints and skips auth endpoints',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'initial-access-jwt',
          refreshToken: 'initial-refresh-tok',
        );

        final adapter = MockHttpClientAdapter((options, _) async {
          return _jsonResponse({'ok': true}, 200);
        });

        final dio = createDioClient(
          config: testConfig,
          tokenStorage: storage,
          httpClientAdapter: adapter,
        );

        await dio.get<Map<String, dynamic>>(ApiEndpoints.currentUser);
        await dio.post<Map<String, dynamic>>(
          ApiEndpoints.login,
          data: {'email': 'a@b.com', 'password': 'secret'},
        );
        await dio.post<Map<String, dynamic>>(
          ApiEndpoints.register,
          data: {'email': 'a@b.com', 'password': 'secret', 'full_name': 'A B'},
        );
        await dio.post<Map<String, dynamic>>(
          ApiEndpoints.logout,
          data: {'refresh_token': 'initial-refresh-tok'},
        );

        expect(
          adapter.recordedRequests[0].headers['Authorization'],
          'Bearer initial-access-jwt',
        );
        expect(
          adapter.recordedRequests[1].headers.containsKey('Authorization'),
          isFalse,
        );
        expect(
          adapter.recordedRequests[2].headers.containsKey('Authorization'),
          isFalse,
        );
        expect(
          adapter.recordedRequests[3].headers['Authorization'],
          'Bearer initial-access-jwt',
        );
      },
    );

    test(
      'executes single-flight refresh for 10 simultaneous 401 responses',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'expired-jwt',
          refreshToken: 'old-refresh-token',
        );

        var refreshCalls = 0;

        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.refresh) {
            refreshCalls++;
            // Simulate async network delay so all 10 401s overlap in flight.
            await Future<void>.delayed(const Duration(milliseconds: 25));
            return _jsonResponse(
              _sampleTokenResponse(
                accessToken: 'fresh-jwt',
                refreshToken: 'rotated-refresh-token',
              ),
              200,
            );
          }

          if (options.headers['Authorization'] == 'Bearer expired-jwt') {
            return _jsonResponse({
              'error': {
                'code': 'UNAUTHORIZED',
                'message': 'Token expired',
                'details': null,
                'request_id': 'req-401',
              },
            }, 401);
          }

          expect(options.headers['Authorization'], 'Bearer fresh-jwt');
          return _jsonResponse({'path': options.path, 'ok': true}, 200);
        });

        final dio = createDioClient(
          config: testConfig,
          tokenStorage: storage,
          httpClientAdapter: adapter,
        );

        final responses = await Future.wait(
          List.generate(
            10,
            (index) => dio.get<Map<String, dynamic>>('/sync/item-$index'),
          ),
        );

        expect(refreshCalls, 1);
        expect(responses, hasLength(10));
        for (final res in responses) {
          expect(res.statusCode, 200);
        }
        expect(await storage.getAccessToken(), 'fresh-jwt');
        expect(await storage.getRefreshToken(), 'rotated-refresh-token');
      },
    );

    test(
      'does not loop infinitely when retried request still returns 401',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'old-jwt',
          refreshToken: 'old-refresh',
        );

        var refreshCalls = 0;
        var protectedCalls = 0;

        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.refresh) {
            refreshCalls++;
            return _jsonResponse(
              _sampleTokenResponse(
                accessToken: 'new-jwt',
                refreshToken: 'new-refresh',
              ),
              200,
            );
          }

          protectedCalls++;
          return _jsonResponse({
            'error': {
              'code': 'UNAUTHORIZED',
              'message': 'Still unauthorized',
              'details': null,
              'request_id': 'req-still-401',
            },
          }, 401);
        });

        final dio = createDioClient(
          config: testConfig,
          tokenStorage: storage,
          httpClientAdapter: adapter,
        );

        await expectLater(
          () => guardApiCall(() => dio.get<dynamic>(ApiEndpoints.currentUser)),
          throwsA(
            isA<ApiException>()
                .having((e) => e.type, 'type', ApiExceptionType.unauthorized)
                .having((e) => e.statusCode, 'statusCode', 401),
          ),
        );

        expect(refreshCalls, 1);
        expect(protectedCalls, 2); // initial attempt + 1 retried attempt
      },
    );

    test(
      'clears tokens and triggers session-expired callback on failed refresh',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'expired-jwt',
          refreshToken: 'revoked-refresh-token',
        );

        var expiredCallbacks = 0;
        var refreshCalls = 0;

        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.refresh) {
            refreshCalls++;
            return _jsonResponse({
              'error': {
                'code': 'UNAUTHORIZED',
                'message': 'Refresh token reused or revoked',
                'details': null,
                'request_id': 'req-revoked',
              },
            }, 401);
          }
          return _jsonResponse({
            'error': {
              'code': 'UNAUTHORIZED',
              'message': 'Token expired',
              'details': null,
            },
          }, 401);
        });

        final dio = createDioClient(
          config: testConfig,
          tokenStorage: storage,
          httpClientAdapter: adapter,
          onSessionExpired: () => expiredCallbacks++,
        );

        await expectLater(
          () => guardApiCall(() => dio.get<dynamic>(ApiEndpoints.currentUser)),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
          ),
        );

        expect(refreshCalls, 1);
        expect(expiredCallbacks, 1);
        expect(await storage.hasTokens(), isFalse);
      },
    );

    test(
      'does not attempt refresh on 401 from /auth/login, /auth/register, or /auth/refresh',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'any-jwt',
          refreshToken: 'any-refresh',
        );

        var refreshEndpointCalls = 0;
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.refresh) {
            refreshEndpointCalls++;
          }
          return _jsonResponse({
            'error': {
              'code': 'UNAUTHORIZED',
              'message': 'Invalid credentials',
              'details': null,
            },
          }, 401);
        });

        final dio = createDioClient(
          config: testConfig,
          tokenStorage: storage,
          httpClientAdapter: adapter,
        );

        for (final excludedPath in [
          ApiEndpoints.login,
          ApiEndpoints.register,
          ApiEndpoints.refresh,
        ]) {
          await expectLater(
            () => guardApiCall(
              () => dio.post<dynamic>(excludedPath, data: {'dummy': true}),
            ),
            throwsA(
              isA<ApiException>().having(
                (e) => e.type,
                'type',
                ApiExceptionType.unauthorized,
              ),
            ),
          );
        }

        // Only the explicit call to /auth/refresh itself hit /auth/refresh.
        expect(refreshEndpointCalls, 1);
      },
    );

    test('SafeLoggingInterceptor never logs token values', () async {
      final logs = <String>[];
      final logger = SafeLoggingInterceptor(logSink: logs.add);
      final storage = InMemoryTokenStorage();
      await storage.saveTokens(
        accessToken: 'SUPER_SECRET_ACCESS_JWT',
        refreshToken: 'SUPER_SECRET_REFRESH_TOK',
      );

      final adapter = MockHttpClientAdapter(
        (_, _) => Future.value(
          _jsonResponse(
            {'ok': true},
            200,
            headers: {
              'x-request-id': ['req-safe-log'],
            },
          ),
        ),
      );

      final dio = Dio(BaseOptions(baseUrl: testConfig.apiBaseUrl))
        ..httpClientAdapter = adapter
        ..interceptors.addAll([
          AuthInterceptor(dio: Dio(), tokenStorage: storage),
          logger,
        ]);

      await dio.get<dynamic>(ApiEndpoints.currentUser);

      final combinedLogs = logs.join('\n');
      expect(combinedLogs, contains('GET /users/me'));
      expect(combinedLogs, contains('req-safe-log'));
      expect(combinedLogs, isNot(contains('SUPER_SECRET_ACCESS_JWT')));
      expect(combinedLogs, isNot(contains('SUPER_SECRET_REFRESH_TOK')));
      expect(combinedLogs, isNot(contains('Bearer')));
    });
  });
}
