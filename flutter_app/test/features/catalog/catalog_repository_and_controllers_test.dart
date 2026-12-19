import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/auth/domain/auth_state.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/catalog/data/catalog_local_cache.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/explore_catalog_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/tool_detail_controller.dart';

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

Map<String, dynamic> _bootstrapPayload() {
  return {
    'categories': [
      {
        'id': 'cat-pdf',
        'slug': 'pdf-tools',
        'name': 'PDF Tools',
        'description': 'Document utilities',
        'icon_name': 'picture_as_pdf',
        'accent_hex': '#243B80',
        'sort_order': 1,
        'is_active': true,
      },
      {
        'id': 'cat-img',
        'slug': 'image-tools',
        'name': 'Image Tools',
        'description': 'Image utilities',
        'icon_name': 'image',
        'accent_hex': '#14B8A6',
        'sort_order': 2,
        'is_active': true,
      },
    ],
    'tools': [
      {
        'id': 't-1',
        'category_id': 'cat-pdf',
        'slug': 'merge-pdf',
        'name': 'Merge PDF',
        'short_description': 'Combine PDFs locally.',
        'icon_name': 'call_merge',
        'execution_mode': 'offline',
        'is_premium': false,
        'is_featured': true,
        'is_active': true,
        'min_app_version': '1.0.0',
        'sort_order': 1,
        'config_json': {'max_files': 15},
      },
      {
        'id': 't-2',
        'category_id': 'cat-img',
        'slug': 'compress-image',
        'name': 'Image Compressor',
        'short_description': 'Reduce image size privately.',
        'icon_name': 'compress',
        'execution_mode': 'hybrid',
        'is_premium': true,
        'is_featured': false,
        'is_active': true,
        'min_app_version': '1.1.0',
        'sort_order': 2,
        'config_json': <String, dynamic>{},
      },
    ],
    'feature_flags': {
      'ai_tools_enabled': {
        'key': 'ai_tools_enabled',
        'is_enabled': true,
        'description': 'Enable AI utilities',
        'payload_json': <String, dynamic>{},
      },
    },
    'theme_palette': {'primary': '#243B80'},
  };
}

ProviderContainer _createContainer({
  required MockHttpClientAdapter adapter,
  InMemoryTokenStorage? storage,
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
      tokenStorageProvider.overrideWithValue(storage ?? InMemoryTokenStorage()),
      httpClientAdapterOverrideProvider.overrideWithValue(adapter),
    ],
  );
}

void main() {
  group('CatalogRepository & Controllers', () {
    test(
      'parses bootstrap categories, tools, feature flags, and counts',
      () async {
        final adapter = MockHttpClientAdapter((options, _) async {
          expect(options.path, ApiEndpoints.catalogBootstrap);
          // Public catalog endpoint requires no Authorization header for guests.
          expect(options.headers.containsKey('Authorization'), isFalse);
          return _json(_bootstrapPayload(), 200);
        });

        final container = _createContainer(adapter: adapter);
        addTearDown(container.dispose);

        final bootstrap = await container.read(
          catalogBootstrapControllerProvider.future,
        );
        expect(bootstrap.categories, hasLength(2));
        expect(bootstrap.tools, hasLength(2));
        expect(bootstrap.featuredTools.single.slug, 'merge-pdf');
        expect(bootstrap.popularOrderedTools.single.slug, 'compress-image');
        expect(
          bootstrap.popularOrderedTools.single.executionMode,
          ToolExecutionMode.hybrid,
        );
        expect(bootstrap.toolCountForCategory('cat-pdf'), 1);
        expect(bootstrap.featureFlags['ai_tools_enabled'], isTrue);
      },
    );

    test(
      'CatalogBootstrapController surfaces ApiException and supports retry',
      () async {
        var failFirst = true;
        final adapter = MockHttpClientAdapter((options, _) async {
          if (failFirst) {
            return _json({
              'error': {
                'code': 'INTERNAL_SERVER_ERROR',
                'message': 'Catalog temporarily down',
                'details': null,
              },
            }, 503);
          }
          return _json(_bootstrapPayload(), 200);
        });

        final container = _createContainer(adapter: adapter);
        addTearDown(container.dispose);
        final sub = container.listen(
          catalogBootstrapControllerProvider,
          (_, _) {},
        );
        addTearDown(sub.close);

        await expectLater(
          () => container.read(catalogBootstrapControllerProvider.future),
          throwsA(isA<ApiException>()),
        );

        failFirst = false;
        await container
            .read(catalogBootstrapControllerProvider.notifier)
            .retry();
        final restored = container
            .read(catalogBootstrapControllerProvider)
            .asData
            ?.value;
        expect(restored?.tools, hasLength(2));
      },
    );

    test('catalog failure never logs out an authenticated user', () async {
      final storage = InMemoryTokenStorage();
      await storage.saveTokens(
        accessToken: 'valid-jwt',
        refreshToken: 'valid-refresh',
      );

      final adapter = MockHttpClientAdapter((options, _) async {
        if (options.path == ApiEndpoints.currentUser) {
          return _json({
            'id': 'u-1',
            'email': 'arjun@example.com',
            'full_name': 'Arjun Mehta',
            'role': 'user',
            'is_active': true,
            'is_premium': false,
            'last_login_at': null,
            'created_at': '2026-12-18T10:00:00Z',
          }, 200);
        }
        return _json({
          'error': {
            'code': 'INTERNAL_SERVER_ERROR',
            'message': 'Catalog error',
            'details': null,
          },
        }, 500);
      });

      final container = _createContainer(adapter: adapter, storage: storage);
      addTearDown(container.dispose);
      final sub = container.listen(
        catalogBootstrapControllerProvider,
        (_, _) {},
      );
      addTearDown(sub.close);

      await container.read(authControllerProvider.notifier).initialize();
      expect(container.read(authControllerProvider).isAuthenticated, isTrue);

      await expectLater(
        () => container.read(catalogBootstrapControllerProvider.future),
        throwsA(isA<ApiException>()),
      );

      // Authenticated session remains intact.
      expect(
        container.read(authControllerProvider).status,
        AuthStatus.authenticated,
      );
      expect(await storage.hasTokens(), isTrue);
    });

    test(
      'ExploreCatalogController debounces search, filters category, and deduplicates requests',
      () async {
        final requestedCategories = <String?>[];
        final adapter = MockHttpClientAdapter((options, _) async {
          if (options.path == ApiEndpoints.catalogTools) {
            final category = options.queryParameters['category'] as String?;
            requestedCategories.add(category);
            final tools = (_bootstrapPayload()['tools'] as List<dynamic>);
            final filtered = category == null
                ? tools
                : tools
                      .where(
                        (t) =>
                            (t as Map<String, dynamic>)['category_id'] ==
                            (category == 'pdf-tools' ? 'cat-pdf' : 'cat-img'),
                      )
                      .toList();
            return _json(filtered, 200);
          }
          return _json({}, 404);
        });

        final container = _createContainer(adapter: adapter);
        addTearDown(container.dispose);

        final sub = container.listen(
          exploreCatalogControllerProvider,
          (_, _) {},
        );
        addTearDown(sub.close);

        for (
          var i = 0;
          i < 40 && container.read(exploreCatalogControllerProvider).isLoading;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        expect(requestedCategories, [null]);
        expect(
          container.read(exploreCatalogControllerProvider).filteredTools,
          hasLength(2),
        );

        // Debounced search: no immediate filter before 400ms.
        final notifier = container.read(
          exploreCatalogControllerProvider.notifier,
        );
        notifier.setSearchQuery('Compressor');
        await Future<void>.delayed(const Duration(milliseconds: 150));
        expect(
          container.read(exploreCatalogControllerProvider).debouncedQuery,
          '',
        );
        expect(
          container.read(exploreCatalogControllerProvider).filteredTools,
          hasLength(2),
        );

        // After 400ms debounce window elapses, filteredTools narrows cleanly.
        await Future<void>.delayed(const Duration(milliseconds: 300));
        expect(
          container.read(exploreCatalogControllerProvider).debouncedQuery,
          'Compressor',
        );
        expect(
          container
              .read(exploreCatalogControllerProvider)
              .filteredTools
              .single
              .slug,
          'compress-image',
        );

        // Select category triggers backend request; selecting same category again does not duplicate.
        await notifier.selectCategory('pdf-tools');
        await notifier.selectCategory('pdf-tools');
        expect(requestedCategories, [null, 'pdf-tools']);

        await notifier.clearFilters();
        expect(requestedCategories, [null, 'pdf-tools', null]);
        expect(
          container.read(exploreCatalogControllerProvider).filteredTools,
          hasLength(2),
        );
      },
    );

    test(
      'ExploreCatalogController ignores outdated out-of-order category responses',
      () async {
        final firstCompleter = Completer<ResponseBody>();
        final secondCompleter = Completer<ResponseBody>();

        final adapter = MockHttpClientAdapter((options, callIndex) {
          if (options.queryParameters['category'] == 'pdf-tools') {
            return secondCompleter.future;
          }
          return firstCompleter.future;
        });

        final container = _createContainer(adapter: adapter);
        addTearDown(container.dispose);
        final sub = container.listen(
          exploreCatalogControllerProvider,
          (_, _) {},
        );
        addTearDown(sub.close);

        // Initial unfiltered load starts in microtask; wait for it to start, then switch category.
        await Future<void>.delayed(Duration.zero);
        final notifier = container.read(
          exploreCatalogControllerProvider.notifier,
        );
        final secondFuture = notifier.selectCategory('pdf-tools');

        // Second response resolves first, then stale first response resolves later.
        secondCompleter.complete(
          _json([(_bootstrapPayload()['tools'] as List<dynamic>).first], 200),
        );
        await secondFuture;

        firstCompleter.complete(_json(_bootstrapPayload()['tools']!, 200));
        await Future<void>.delayed(const Duration(milliseconds: 10));

        final state = container.read(exploreCatalogControllerProvider);
        expect(state.selectedCategorySlug, 'pdf-tools');
        expect(state.tools.single.slug, 'merge-pdf');
      },
    );

    test(
      'toolDetailProvider resolves tool by slug, returns null if missing, and throws ApiException on failure',
      () async {
        var shouldFail = false;
        final adapter = MockHttpClientAdapter((options, _) async {
          if (shouldFail) {
            return _json({
              'error': {
                'code': 'INTERNAL_SERVER_ERROR',
                'message': 'Catalog unavailable',
                'details': null,
              },
            }, 500);
          }
          return _json(_bootstrapPayload()['tools']!, 200);
        });

        final container = _createContainer(adapter: adapter);
        addTearDown(container.dispose);
        final mergeSub = container.listen(
          toolDetailProvider('merge-pdf'),
          (_, _) {},
        );
        final unknownSub = container.listen(
          toolDetailProvider('unknown'),
          (_, _) {},
        );
        addTearDown(mergeSub.close);
        addTearDown(unknownSub.close);

        final found = await container.read(
          toolDetailProvider('merge-pdf').future,
        );
        expect(found?.name, 'Merge PDF');

        final missing = await container.read(
          toolDetailProvider('unknown').future,
        );
        expect(missing, isNull);

        shouldFail = true;
        container.invalidate(toolDetailProvider('merge-pdf'));
        await expectLater(
          () => container.read(toolDetailProvider('merge-pdf').future),
          throwsA(isA<ApiException>()),
        );
      },
    );

    test(
      'deduplicates simultaneous catalog bootstrap requests across repository and controller',
      () async {
        var bootstrapCalls = 0;
        final completer = Completer<ResponseBody>();
        final adapter = MockHttpClientAdapter((options, _) {
          if (options.path == ApiEndpoints.catalogBootstrap) {
            bootstrapCalls++;
            return completer.future;
          }
          return Future.value(_json({}, 404));
        });

        final container = _createContainer(adapter: adapter);
        addTearDown(container.dispose);

        final repo = container.read(catalogRepositoryContractProvider);
        final repoFutures = Future.wait([
          repo.fetchBootstrap(),
          repo.fetchBootstrap(),
          repo.fetchBootstrap(),
        ]);

        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bootstrapCalls, 1);

        completer.complete(_json(_bootstrapPayload(), 200));
        final results = await repoFutures;
        expect(results, hasLength(3));
        expect(results.first.tools, hasLength(2));

        // Now test controller build() + concurrent refresh()/retry() deduplication
        bootstrapCalls = 0;
        final controllerCompleter = Completer<ResponseBody>();
        final dedupAdapter = MockHttpClientAdapter((options, _) {
          if (options.path == ApiEndpoints.catalogBootstrap) {
            bootstrapCalls++;
            return controllerCompleter.future;
          }
          return Future.value(_json({}, 404));
        });
        final c2 = _createContainer(adapter: dedupAdapter);
        addTearDown(c2.dispose);
        final sub = c2.listen(catalogBootstrapControllerProvider, (_, _) {});
        addTearDown(sub.close);

        await Future<void>.delayed(const Duration(milliseconds: 20));
        final refreshFuture = c2
            .read(catalogBootstrapControllerProvider.notifier)
            .refresh();
        final retryFuture = c2
            .read(catalogBootstrapControllerProvider.notifier)
            .retry();

        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bootstrapCalls, 1);
        controllerCompleter.complete(_json(_bootstrapPayload(), 200));
        await Future.wait([
          c2.read(catalogBootstrapControllerProvider.future),
          refreshFuture,
          retryFuture,
        ]);
        expect(bootstrapCalls, 1);
      },
    );

    test(
      'displays previously cached real catalog while network retries/fails offline without swallowing errors',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final cache = CatalogLocalCache(prefs);
        await cache.saveBootstrap(
          CatalogBootstrapDto.fromJson(_bootstrapPayload()),
        );

        var failNetwork = true;
        final adapter = MockHttpClientAdapter((options, _) async {
          if (failNetwork) {
            throw DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
            );
          }
          return _json(_bootstrapPayload(), 200);
        });

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appConfigProvider.overrideWithValue(
              const AppConfig(
                environment: AppEnvironment.prod,
                apiBaseUrl: 'https://techhub-api-dev.onrender.com/api/v1',
                enableHttpLogging: false,
              ),
            ),
            tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
            httpClientAdapterOverrideProvider.overrideWithValue(adapter),
          ],
        );
        addTearDown(container.dispose);

        final bootstrap = await container.read(
          catalogBootstrapControllerProvider.future,
        );
        expect(bootstrap.tools, hasLength(2));

        // Wait for background refresh attempt to fail across retries
        await Future<void>.delayed(const Duration(milliseconds: 50));
        // Still wait up to full background completion via explicit refresh check
        await container
            .read(catalogBootstrapControllerProvider.notifier)
            .refresh();

        final status = container.read(catalogBootstrapSyncStatusProvider);
        expect(status.isShowingCachedData, isTrue);
        expect(status.refreshError, isA<ApiException>());
        expect(status.refreshError?.type, ApiExceptionType.noInternet);

        // Once network recovers, retry clears offline error banner
        failNetwork = false;
        await container
            .read(catalogBootstrapControllerProvider.notifier)
            .retry();
        final clearedStatus = container.read(
          catalogBootstrapSyncStatusProvider,
        );
        expect(clearedStatus.isShowingCachedData, isFalse);
        expect(clearedStatus.refreshError, isNull);
      },
    );
  });
}
