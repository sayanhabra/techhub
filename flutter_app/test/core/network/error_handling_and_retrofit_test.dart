import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/auth_models.dart';
import 'package:techhub_app/core/network/dio_client.dart';
import 'package:techhub_app/features/auth/data/auth_api.dart';
import 'package:techhub_app/features/catalog/data/catalog_api.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';
import 'package:techhub_app/features/catalog/data/catalog_repository.dart';

import 'auth_interceptor_test.dart';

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

void main() {
  const testConfig = AppConfig(
    environment: AppEnvironment.dev,
    apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
    enableHttpLogging: false,
  );

  group('ApiException mapping', () {
    test('parses 422 VALIDATION_ERROR with details and request_id', () async {
      final adapter = MockHttpClientAdapter((_, _) async {
        return _jsonResponse(
          {
            'error': {
              'code': 'VALIDATION_ERROR',
              'message': 'Validation failed',
              'details': [
                {'field': 'email', 'msg': 'value is not a valid email address'},
              ],
              'request_id': 'req-422-abc',
            },
          },
          422,
          headers: {
            'x-request-id': ['req-422-abc'],
          },
        );
      });

      final dio = createDioClient(
        config: testConfig,
        tokenStorage: InMemoryTokenStorage(),
        httpClientAdapter: adapter,
      );

      await expectLater(
        () => guardApiCall(() => dio.post<dynamic>(ApiEndpoints.login)),
        throwsA(
          isA<ApiException>()
              .having((e) => e.type, 'type', ApiExceptionType.validationError)
              .having((e) => e.statusCode, 'statusCode', 422)
              .having((e) => e.errorCode, 'errorCode', 'VALIDATION_ERROR')
              .having((e) => e.message, 'message', 'Validation failed')
              .having((e) => e.requestId, 'requestId', 'req-422-abc')
              .having((e) => e.details, 'details', isList),
        ),
      );
    });

    test(
      'parses 429 RATE_LIMIT_EXCEEDED with numeric Retry-After header',
      () async {
        final adapter = MockHttpClientAdapter((_, _) async {
          return _jsonResponse(
            {
              'error': {
                'code': 'RATE_LIMIT_EXCEEDED',
                'message': 'Too many requests',
                'details': null,
                'request_id': 'req-429-xyz',
              },
            },
            429,
            headers: {
              'retry-after': ['45'],
              'x-request-id': ['req-429-xyz'],
            },
          );
        });

        final dio = createDioClient(
          config: testConfig,
          tokenStorage: InMemoryTokenStorage(),
          httpClientAdapter: adapter,
        );

        await expectLater(
          () => guardApiCall(() => dio.post<dynamic>(ApiEndpoints.login)),
          throwsA(
            isA<ApiException>()
                .having((e) => e.type, 'type', ApiExceptionType.rateLimited)
                .having((e) => e.statusCode, 'statusCode', 429)
                .having((e) => e.errorCode, 'errorCode', 'RATE_LIMIT_EXCEEDED')
                .having(
                  (e) => e.retryAfter,
                  'retryAfter',
                  const Duration(seconds: 45),
                )
                .having((e) => e.requestId, 'requestId', 'req-429-xyz'),
          ),
        );
      },
    );

    test(
      'maps 400, 403, 404, 409 and masks leaked 500/502/503 server details',
      () {
        final expectedTypes = <int, ApiExceptionType>{
          400: ApiExceptionType.badRequest,
          403: ApiExceptionType.forbidden,
          404: ApiExceptionType.notFound,
          409: ApiExceptionType.conflict,
          500: ApiExceptionType.serverError,
          502: ApiExceptionType.serverError,
          503: ApiExceptionType.serverError,
        };

        for (final entry in expectedTypes.entries) {
          final status = entry.key;
          final dioError = DioException(
            requestOptions: RequestOptions(path: '/test'),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: '/test'),
              statusCode: status,
              headers: Headers.fromMap({
                'x-request-id': ['hdr-$status'],
              }),
              data: status >= 500
                  ? {
                      'error': {
                        'code': 'INTERNAL_SERVER_ERROR',
                        'message': 'Traceback: sqlalchemy asyncpg failure',
                        'details': {'sql': 'SELECT *'},
                      },
                    }
                  : null,
            ),
          );

          final mapped = ApiException.fromDioException(dioError);
          expect(mapped.type, entry.value);
          expect(mapped.statusCode, status);
          expect(mapped.requestId, 'hdr-$status');
          if (status >= 500) {
            expect(mapped.message, isNot(contains('sqlalchemy')));
            expect(mapped.message, isNot(contains('Traceback')));
            expect(mapped.details, isNull);
          }
        }
      },
    );

    test(
      'maps connectionTimeout, receiveTimeout, sendTimeout, offline, and cancel',
      () {
        final req = RequestOptions(path: '/catalog/tools');

        expect(
          ApiException.fromDioException(
            DioException(
              requestOptions: req,
              type: DioExceptionType.connectionTimeout,
            ),
          ).type,
          ApiExceptionType.connectionTimeout,
        );
        expect(
          ApiException.fromDioException(
            DioException(
              requestOptions: req,
              type: DioExceptionType.receiveTimeout,
            ),
          ).type,
          ApiExceptionType.receiveTimeout,
        );
        expect(
          ApiException.fromDioException(
            DioException(
              requestOptions: req,
              type: DioExceptionType.sendTimeout,
            ),
          ).type,
          ApiExceptionType.sendTimeout,
        );
        expect(
          ApiException.fromDioException(
            DioException(
              requestOptions: req,
              type: DioExceptionType.connectionError,
            ),
          ).type,
          ApiExceptionType.noInternet,
        );
        expect(
          ApiException.fromDioException(
            DioException(
              requestOptions: req,
              type: DioExceptionType.unknown,
              error: const SocketException('Network unreachable'),
            ),
          ).type,
          ApiExceptionType.noInternet,
        );
        expect(
          ApiException.fromDioException(
            DioException(requestOptions: req, type: DioExceptionType.cancel),
          ).type,
          ApiExceptionType.cancelled,
        );
      },
    );
  });

  group('Retrofit foundation & contracts', () {
    test(
      'AuthApi serializes login request and parses TokenPairResponse',
      () async {
        final adapter = MockHttpClientAdapter((options, _) async {
          expect(options.path, ApiEndpoints.login);
          expect(options.method, 'POST');
          return _jsonResponse({
            'access_token': 'jwt-token-value',
            'refresh_token': 'opaque-refresh-value',
            'token_type': 'bearer',
            'expires_in': 1800,
            'user': {
              'id': 'user-uuid-1',
              'email': 'arjun@example.com',
              'full_name': 'Arjun Mehta',
              'role': 'user',
              'is_active': true,
              'is_premium': true,
              'last_login_at': '2026-12-18T10:00:00Z',
              'created_at': '2026-12-18T09:00:00Z',
            },
          }, 200);
        });

        final dio = createDioClient(
          config: testConfig,
          tokenStorage: InMemoryTokenStorage(),
          httpClientAdapter: adapter,
        );
        final authApi = AuthApi(dio);

        final result = await authApi.login(
          const LoginRequest(
            email: 'arjun@example.com',
            password: 'StrongPassword123!',
            deviceName: 'Pixel 8',
          ),
        );

        expect(result.accessToken, 'jwt-token-value');
        expect(result.refreshToken, 'opaque-refresh-value');
        expect(result.expiresIn, 1800);
        expect(result.user.fullName, 'Arjun Mehta');
        expect(result.user.isPremium, isTrue);
      },
    );

    test(
      'CatalogRepository verifies query params, path params, and error propagation',
      () async {
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.catalogTools) {
            expect(options.queryParameters['category'], 'pdf-tools');
            expect(options.queryParameters['execution_mode'], 'offline');
            expect(options.queryParameters['featured'], true);
            return _jsonResponse([
              {
                'id': 'tool-uuid-1',
                'category_id': 'cat-uuid-1',
                'slug': 'merge-pdf',
                'name': 'Merge PDF',
                'short_description': 'Combine PDFs locally',
                'icon_name': 'merge',
                'execution_mode': 'offline',
                'is_premium': false,
                'is_featured': true,
                'is_active': true,
                'min_app_version': '1.0.0',
                'sort_order': 1,
                'config_json': {'max_files': 20},
              },
            ], 200);
          }

          if (options.path == '/guides/whatsapp-backup') {
            return _jsonResponse({
              'id': 'guide-uuid-1',
              'slug': 'whatsapp-backup',
              'platform': 'whatsapp',
              'title': 'WhatsApp Backup Guide',
              'summary': 'Restore official cloud or local backup.',
              'disclaimer': 'Educational instructions only.',
              'steps_json': [
                {
                  'step_number': 1,
                  'title': 'Open Settings',
                  'instruction': 'Go to Chats > Chat backup.',
                  'android_settings_action': null,
                },
              ],
              'android_min_sdk': 26,
              'sort_order': 1,
              'updated_at': '2026-12-18T10:00:00Z',
            }, 200);
          }

          return _jsonResponse({
            'error': {
              'code': 'NOT_FOUND',
              'message': 'Guide not found',
              'details': null,
              'request_id': 'req-404',
            },
          }, 404);
        });

        final dio = createDioClient(
          config: testConfig,
          tokenStorage: InMemoryTokenStorage(),
          httpClientAdapter: adapter,
        );
        final repository = CatalogRepository(CatalogApi(dio));

        final tools = await repository.fetchTools(
          category: 'pdf-tools',
          executionMode: 'offline',
          featured: true,
        );
        expect(tools, hasLength(1));
        expect(tools.first.slug, 'merge-pdf');
        expect(tools.first.configJson['max_files'], 20);

        final guide = await repository.fetchGuideBySlug('whatsapp-backup');
        expect(guide.platform, 'whatsapp');
        expect(guide.stepsJson.first.stepNumber, 1);

        await expectLater(
          () => repository.fetchGuideBySlug('unknown-guide'),
          throwsA(
            isA<ApiException>()
                .having((e) => e.type, 'type', ApiExceptionType.notFound)
                .having((e) => e.statusCode, 'statusCode', 404)
                .having((e) => e.requestId, 'requestId', 'req-404'),
          ),
        );
      },
    );

    test(
      'PaginatedResponse deserializes items wrapper matching FastAPI contract',
      () {
        final page = PaginatedResponse<CatalogToolDto>.fromJson({
          'items': [
            {
              'id': 'tool-1',
              'category_id': 'cat-1',
              'slug': 'compress-pdf',
              'name': 'Compress PDF',
              'short_description': 'Shrink PDFs offline',
              'icon_name': 'compress',
              'execution_mode': 'offline',
              'is_premium': false,
              'is_featured': false,
              'is_active': true,
              'min_app_version': '1.0.0',
              'sort_order': 2,
              'config_json': <String, dynamic>{},
            },
          ],
          'total': 1,
          'limit': 20,
          'offset': 0,
        }, (json) => CatalogToolDto.fromJson(json! as Map<String, dynamic>));

        expect(page.total, 1);
        expect(page.limit, 20);
        expect(page.offset, 0);
        expect(page.items.single.slug, 'compress-pdf');
      },
    );
  });
}
