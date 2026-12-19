import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/dio_client.dart';

import 'auth_interceptor_test.dart';

ResponseBody _json(Object body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: const {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  const prodConfig = AppConfig(
    environment: AppEnvironment.prod,
    apiBaseUrl: 'https://techhub-api-dev.onrender.com/api/v1',
    connectTimeout: Duration(seconds: 20),
    receiveTimeout: Duration(seconds: 30),
    sendTimeout: Duration(seconds: 30),
    firstRequestConnectTimeout: Duration(seconds: 30),
    firstRequestReceiveTimeout: Duration(seconds: 90),
    enableHttpLogging: false,
  );

  group('RetryInterceptor & Cold-Start Timeout Behavior', () {
    test(
      'elevates first request timeout to 90s then reverts subsequent requests to 30s',
      () async {
        final seenConnectTimeouts = <Duration?>[];
        final seenReceiveTimeouts = <Duration?>[];

        final adapter = MockHttpClientAdapter((options, _) async {
          seenConnectTimeouts.add(options.connectTimeout);
          seenReceiveTimeouts.add(options.receiveTimeout);
          return _json({'ok': true}, 200);
        });

        final dio = createDioClient(
          config: prodConfig,
          tokenStorage: InMemoryTokenStorage(),
          httpClientAdapter: adapter,
          retryDelayScheduler: (_) async {},
        );

        await dio.get<dynamic>('/catalog/bootstrap');
        await dio.get<dynamic>('/catalog/tools');

        expect(seenConnectTimeouts, [
          const Duration(seconds: 30),
          const Duration(seconds: 20),
        ]);
        expect(seenReceiveTimeouts, [
          const Duration(seconds: 90),
          const Duration(seconds: 30),
        ]);
      },
    );

    test(
      'retries idempotent GET on receiveTimeout and succeeds within 2 retries with exponential backoff',
      () async {
        var calls = 0;
        final scheduledDelays = <Duration>[];

        final adapter = MockHttpClientAdapter((options, _) async {
          calls++;
          if (calls <= 2) {
            throw DioException(
              requestOptions: options,
              type: DioExceptionType.receiveTimeout,
            );
          }
          return _json({'recovered': true}, 200);
        });

        final dio = createDioClient(
          config: prodConfig,
          tokenStorage: InMemoryTokenStorage(),
          httpClientAdapter: adapter,
          retryBaseDelay: const Duration(seconds: 2),
          retryDelayScheduler: (delay) async => scheduledDelays.add(delay),
        );

        final response = await dio.get<Map<String, dynamic>>(
          '/catalog/bootstrap',
        );

        expect(response.statusCode, 200);
        expect(response.data?['recovered'], isTrue);
        expect(calls, 3); // 1 initial attempt + 2 retries
        expect(scheduledDelays, [
          const Duration(seconds: 2),
          const Duration(seconds: 4),
        ]);
      },
    );

    test(
      'retries transient 502, 503, 504, connectionError, and SocketException max 2 times then throws ApiException',
      () async {
        for (final failureCase in <String>[
          '502',
          '503',
          '504',
          'connectionError',
          'socket',
        ]) {
          var calls = 0;
          final delays = <Duration>[];

          final adapter = MockHttpClientAdapter((options, _) async {
            calls++;
            switch (failureCase) {
              case '502':
                return _json({'error': 'Bad gateway'}, 502);
              case '503':
                return _json({'error': 'Service unavailable'}, 503);
              case '504':
                return _json({'error': 'Gateway timeout'}, 504);
              case 'connectionError':
                throw DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                );
              default:
                throw DioException(
                  requestOptions: options,
                  type: DioExceptionType.unknown,
                  error: const SocketException('Connection reset'),
                );
            }
          });

          final dio = createDioClient(
            config: prodConfig,
            tokenStorage: InMemoryTokenStorage(),
            httpClientAdapter: adapter,
            retryDelayScheduler: (d) async => delays.add(d),
          );

          await expectLater(
            () => guardApiCall(() => dio.get<dynamic>('/catalog/bootstrap')),
            throwsA(isA<ApiException>()),
          );

          expect(calls, 3, reason: 'Expected 1 + 2 retries for $failureCase');
          expect(delays, [
            const Duration(seconds: 2),
            const Duration(seconds: 4),
          ]);
        }
      },
    );

    test(
      'does NOT retry permanent server error (500) or client errors (400, 404, 422, 429)',
      () async {
        for (final statusCode in [500, 400, 404, 422, 429]) {
          var calls = 0;
          final adapter = MockHttpClientAdapter((_, _) async {
            calls++;
            return _json({
              'error': {
                'code': 'ERR_$statusCode',
                'message': 'Failure $statusCode',
                'details': null,
              },
            }, statusCode);
          });

          final dio = createDioClient(
            config: prodConfig,
            tokenStorage: InMemoryTokenStorage(),
            httpClientAdapter: adapter,
            retryDelayScheduler: (_) async {},
          );

          await expectLater(
            () => guardApiCall(() => dio.get<dynamic>('/catalog/bootstrap')),
            throwsA(
              isA<ApiException>().having(
                (e) => e.statusCode,
                'statusCode',
                statusCode,
              ),
            ),
          );

          expect(
            calls,
            1,
            reason: 'Status $statusCode must not be retried automatically',
          );
        }
      },
    );

    test(
      'does NOT retry non-idempotent requests (POST, PATCH, PUT, DELETE) on 503 or timeout',
      () async {
        for (final method in ['POST', 'PATCH', 'PUT', 'DELETE']) {
          var calls = 0;
          final adapter = MockHttpClientAdapter((options, _) async {
            calls++;
            if (method == 'POST') {
              throw DioException(
                requestOptions: options,
                type: DioExceptionType.receiveTimeout,
              );
            }
            return _json({'error': 'Gateway down'}, 503);
          });

          final dio = createDioClient(
            config: prodConfig,
            tokenStorage: InMemoryTokenStorage(),
            httpClientAdapter: adapter,
            retryDelayScheduler: (_) async {},
          );

          await expectLater(
            () => guardApiCall(
              () => dio.request<dynamic>(
                '/sync/notes',
                options: Options(method: method),
                data: {'title': 'Secret Note', 'password': 'hidden'},
              ),
            ),
            throwsA(isA<ApiException>()),
          );

          expect(calls, 1, reason: '$method must never auto-retry');
        }
      },
    );

    test(
      'logs retry duration, HTTP status, path, and error type safely without secrets',
      () async {
        var calls = 0;
        final logs = <String>[];
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'TOP_SECRET_JWT_TOKEN',
          refreshToken: 'TOP_SECRET_REFRESH_TOKEN',
        );

        final adapter = MockHttpClientAdapter((options, _) async {
          calls++;
          if (calls == 1) {
            return _json({'error': 'Bad gateway'}, 503);
          }
          return _json({'ok': true}, 200);
        });

        final dio = createDioClient(
          config: const AppConfig(
            environment: AppEnvironment.dev,
            apiBaseUrl: 'https://techhub-api-dev.onrender.com/api/v1',
            enableHttpLogging: true,
          ),
          tokenStorage: storage,
          httpClientAdapter: adapter,
          logSink: logs.add,
          retryDelayScheduler: (_) async {},
        );

        await dio.get<dynamic>('/catalog/bootstrap');

        final combined = logs.join('\n');
        expect(combined, contains('ERROR 503 GET /catalog/bootstrap'));
        expect(combined, contains('api_error=serverError'));
        expect(combined, contains('RETRY 1/2 GET /catalog/bootstrap'));
        expect(combined, contains('<-- 200 GET /catalog/bootstrap'));
        expect(combined, contains('ms,'));
        expect(combined, isNot(contains('TOP_SECRET_JWT_TOKEN')));
        expect(combined, isNot(contains('TOP_SECRET_REFRESH_TOKEN')));
      },
    );
  });
}
