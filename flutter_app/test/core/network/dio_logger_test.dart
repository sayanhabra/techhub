import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/network/dio_client.dart';
import 'package:techhub_app/core/network/dio_logger.dart';

import 'auth_interceptor_test.dart';

void main() {
  group('DioLogger', () {
    test('attaches to createDioClient only when enableHttpLogging is true', () {
      final loggedDio = createDioClient(
        config: const AppConfig(
          environment: AppEnvironment.dev,
          apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
          enableHttpLogging: true,
        ),
        tokenStorage: InMemoryTokenStorage(),
      );
      expect(loggedDio.interceptors.whereType<DioLogger>(), hasLength(1));

      final silentDio = createDioClient(
        config: const AppConfig(
          environment: AppEnvironment.prod,
          apiBaseUrl: 'https://api.techhub.example/api/v1',
          enableHttpLogging: false,
        ),
        tokenStorage: InMemoryTokenStorage(),
      );
      expect(silentDio.interceptors.whereType<DioLogger>(), isEmpty);
    });

    test(
      'logs full request and response details while redacting tokens and secrets',
      () async {
        final logs = <String>[];
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'SECRET_ACCESS_TOKEN_123',
          refreshToken: 'SECRET_REFRESH_TOKEN_456',
        );

        final adapter = MockHttpClientAdapter((_, _) async {
          return ResponseBody.fromString(
            jsonEncode({
              'access_token': 'NEW_ACCESS_TOKEN_789',
              'refresh_token': 'NEW_REFRESH_TOKEN_012',
              'user': {'email': 'arjun@example.com'},
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
              'x-request-id': ['req-log-200'],
              'set-cookie': ['session=abc; HttpOnly'],
            },
          );
        });

        final dio = createDioClient(
          config: const AppConfig(
            environment: AppEnvironment.dev,
            apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
            enableHttpLogging: true,
          ),
          tokenStorage: storage,
          httpClientAdapter: adapter,
          logSink: logs.add,
        );

        await dio.post<Map<String, dynamic>>(
          '/auth/login',
          queryParameters: {'lang': 'en'},
          data: {
            'email': 'arjun@example.com',
            'password': 'SuperSecretPassword!',
          },
        );

        final output = logs.join('\n');
        expect(output, contains('POST /auth/login'));
        expect(
          output,
          contains('http://10.0.2.2:8000/api/v1/auth/login?lang=en'),
        );
        expect(output, contains('arjun@example.com'));
        expect(output, contains('<-- 200 POST /auth/login'));
        expect(output, contains('request_id=req-log-200'));
        expect(output, contains('[REDACTED]'));

        expect(output, isNot(contains('SECRET_ACCESS_TOKEN_123')));
        expect(output, isNot(contains('SECRET_REFRESH_TOKEN_456')));
        expect(output, isNot(contains('SuperSecretPassword!')));
        expect(output, isNot(contains('NEW_ACCESS_TOKEN_789')));
        expect(output, isNot(contains('NEW_REFRESH_TOKEN_012')));
        expect(output, isNot(contains('session=abc')));
      },
    );

    test(
      'logs error status, response body, and request ID on HTTP errors',
      () async {
        final logs = <String>[];
        final adapter = MockHttpClientAdapter((_, _) async {
          return ResponseBody.fromString(
            jsonEncode({
              'error': {
                'code': 'VALIDATION_ERROR',
                'message': 'Invalid payload field',
              },
            }),
            422,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
              'x-request-id': ['req-err-422'],
            },
          );
        });

        final dio = createDioClient(
          config: const AppConfig(
            environment: AppEnvironment.dev,
            apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
            enableHttpLogging: true,
          ),
          tokenStorage: InMemoryTokenStorage(),
          httpClientAdapter: adapter,
          logSink: logs.add,
        );

        await expectLater(
          () => dio.post<dynamic>('/sync/notes', data: {'title': 'Note'}),
          throwsA(isA<DioException>()),
        );

        final output = logs.join('\n');
        expect(output, contains('--> POST /sync/notes'));
        expect(output, contains('<-- ERROR 422 POST /sync/notes'));
        expect(output, contains('request_id=req-err-422'));
        expect(output, contains('VALIDATION_ERROR'));
        expect(output, contains('Invalid payload field'));
      },
    );

    test('summarizes binary payloads and truncates oversized bodies', () async {
      final logs = <String>[];
      final adapter = MockHttpClientAdapter((_, _) async {
        return ResponseBody.fromString(
          jsonEncode({'long_text': List.filled(200, 'abcde').join()}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:8000/api/v1'))
        ..httpClientAdapter = adapter
        ..interceptors.add(DioLogger(logSink: logs.add, maxBodyCharacters: 80));

      await dio.post<dynamic>(
        '/media/upload',
        data: Uint8List.fromList([1, 2, 3, 4]),
      );

      final output = logs.join('\n');
      expect(output, contains('<binary 4 bytes>'));
      expect(output, contains('... [truncated'));
    });
  });
}
