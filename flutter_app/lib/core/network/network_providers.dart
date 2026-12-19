import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/config/app_config.dart';
import 'package:techhub_app/core/network/dio_client.dart';
import 'package:techhub_app/core/storage/secure_token_storage.dart';
import 'package:techhub_app/features/auth/data/auth_api.dart';
import 'package:techhub_app/features/auth/data/auth_repository_impl.dart';
import 'package:techhub_app/features/auth/domain/auth_repository.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/catalog/data/catalog_api.dart';
import 'package:techhub_app/features/catalog/data/catalog_local_cache.dart';
import 'package:techhub_app/features/catalog/data/catalog_repository.dart';
import 'package:techhub_app/features/catalog/domain/catalog_repository.dart';
import 'package:techhub_app/features/guides/data/datasources/guides_api.dart';
import 'package:techhub_app/features/sync/data/sync_api.dart';

part 'network_providers.g.dart';

@Riverpod(keepAlive: true)
AppConfig appConfig(Ref ref) {
  return AppConfig.fromEnvironment();
}

@Riverpod(keepAlive: true)
TokenStorage tokenStorage(Ref ref) {
  return SecureTokenStorage();
}

/// Optional HTTP client adapter override hook for deterministic networking tests.
@Riverpod(keepAlive: true)
HttpClientAdapter? httpClientAdapterOverride(Ref ref) {
  return null;
}

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final config = ref.watch(appConfigProvider);
  final storage = ref.watch(tokenStorageProvider);
  final adapter = ref.watch(httpClientAdapterOverrideProvider);

  final client = createDioClient(
    config: config,
    tokenStorage: storage,
    httpClientAdapter: adapter,
    onSessionExpired: () {
      if (ref.mounted) {
        ref.read(authControllerProvider.notifier).handleSessionExpired();
      }
    },
  );
  ref.onDispose(client.close);
  return client;
}

@Riverpod(keepAlive: true)
AuthApi authApi(Ref ref) {
  return AuthApi(ref.watch(dioProvider));
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(
    authApi: ref.watch(authApiProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
}

@Riverpod(keepAlive: true)
CatalogApi catalogApi(Ref ref) {
  return CatalogApi(ref.watch(dioProvider));
}

@Riverpod(keepAlive: true)
CatalogRepository catalogRepository(Ref ref) {
  return CatalogRepository(
    ref.watch(catalogApiProvider),
    localCache: ref.watch(catalogLocalCacheProvider),
  );
}

@Riverpod(keepAlive: true)
CatalogRepositoryContract catalogRepositoryContract(Ref ref) {
  return ref.watch(catalogRepositoryProvider);
}

@Riverpod(keepAlive: true)
SyncApi syncApi(Ref ref) {
  return SyncApi(ref.watch(dioProvider));
}

@Riverpod(keepAlive: true)
GuidesApi guidesApi(Ref ref) {
  return GuidesApi(ref.watch(dioProvider));
}
