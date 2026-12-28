import 'dart:async';

import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/dio_client.dart';
import 'package:techhub_app/features/catalog/data/catalog_api.dart';
import 'package:techhub_app/features/catalog/data/catalog_local_cache.dart';
import 'package:techhub_app/features/catalog/data/catalog_models.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';
import 'package:techhub_app/features/catalog/domain/catalog_category.dart';
import 'package:techhub_app/features/catalog/domain/catalog_repository.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';

class _InFlightBootstrapCall {
  _InFlightBootstrapCall(this.upstreamToken);

  final CancelToken upstreamToken;
  final Set<int> activeCallerIds = <int>{};
  late final Future<CatalogBootstrap> future;
}

/// Concrete catalog repository wrapping [CatalogApi] with [guardApiCall]
/// so callers receive sanitized [ApiException] values and typed domain models.
class CatalogRepository implements CatalogRepositoryContract {
  CatalogRepository(this._api, {this._localCache});

  final CatalogApi _api;
  final CatalogLocalCache? _localCache;

  _InFlightBootstrapCall? _inFlightBootstrap;
  int _callerSequence = 0;

  @override
  Future<CatalogBootstrap> fetchBootstrap({CancelToken? cancelToken}) {
    if (cancelToken?.isCancelled == true) {
      return Future.error(
        const ApiException(
          type: ApiExceptionType.cancelled,
          errorCode: 'REQUEST_CANCELLED',
          message: 'Request was cancelled.',
        ),
      );
    }

    var inFlight = _inFlightBootstrap;
    if (inFlight == null) {
      final upstreamToken = CancelToken();
      inFlight = _InFlightBootstrapCall(upstreamToken);
      inFlight.future = _executeBootstrap(upstreamToken).whenComplete(() {
        if (identical(_inFlightBootstrap, inFlight)) {
          _inFlightBootstrap = null;
        }
      });
      _inFlightBootstrap = inFlight;
    }

    final callerId = ++_callerSequence;
    inFlight.activeCallerIds.add(callerId);

    if (cancelToken == null) {
      return inFlight.future.whenComplete(() {
        inFlight!.activeCallerIds.remove(callerId);
      });
    }

    final completer = Completer<CatalogBootstrap>();
    cancelToken.whenCancel.then((_) {
      inFlight!.activeCallerIds.remove(callerId);
      if (inFlight.activeCallerIds.isEmpty &&
          !inFlight.upstreamToken.isCancelled) {
        inFlight.upstreamToken.cancel('All callers cancelled');
      }
      if (!completer.isCompleted) {
        completer.completeError(
          const ApiException(
            type: ApiExceptionType.cancelled,
            errorCode: 'REQUEST_CANCELLED',
            message: 'Request was cancelled.',
          ),
        );
      }
    });

    inFlight.future.then(
      (value) {
        inFlight!.activeCallerIds.remove(callerId);
        if (!completer.isCompleted) {
          completer.complete(value);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        inFlight!.activeCallerIds.remove(callerId);
        if (!completer.isCompleted) {
          completer.completeError(error, stackTrace);
        }
      },
    );

    return completer.future;
  }

  Future<CatalogBootstrap> _executeBootstrap(CancelToken upstreamToken) async {
    final dto = await guardApiCall(
      () => _api.getBootstrap(cancelToken: upstreamToken),
    );
    await _localCache?.saveBootstrap(dto);
    return CatalogBootstrap.fromDto(dto);
  }

  @override
  Future<List<CatalogCategory>> fetchCategories({
    CancelToken? cancelToken,
  }) async {
    final dtos = await guardApiCall(
      () => _api.getCategories(cancelToken: cancelToken),
    );
    return dtos
        .where(
          (c) =>
              c.isActive &&
              !CatalogBootstrap.removedCategorySlugs.contains(c.slug),
        )
        .map(CatalogCategory.fromDto)
        .toList(growable: false);
  }

  @override
  Future<List<CatalogTool>> fetchDomainTools({
    String? categorySlug,
    String? executionMode,
    bool? featured,
    CancelToken? cancelToken,
  }) async {
    final dtos = await fetchTools(
      category: categorySlug,
      executionMode: executionMode,
      featured: featured,
      cancelToken: cancelToken,
    );
    return dtos
        .where(
          (t) => t.isActive && !CatalogBootstrap.removedToolSlugs.contains(t.slug),
        )
        .map(CatalogTool.fromDto)
        .toList(growable: false);
  }

  @override
  Future<CatalogTool?> fetchToolBySlug(
    String slug, {
    CancelToken? cancelToken,
  }) async {
    // FastAPI currently exposes `GET /catalog/tools` (without `/tools/{slug}`),
    // so tool details resolve by matching `slug` against the live catalog list.
    final tools = await fetchDomainTools(cancelToken: cancelToken);
    for (final tool in tools) {
      if (tool.slug == slug) {
        return tool;
      }
    }
    return null;
  }

  /// Raw DTO fetch retained for Phase 4 Retrofit foundation verification.
  Future<List<CatalogToolDto>> fetchTools({
    String? category,
    String? executionMode,
    bool? featured,
    CancelToken? cancelToken,
  }) {
    return guardApiCall(
      () => _api.getTools(
        category: category,
        executionMode: executionMode,
        featured: featured,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<RecoveryGuideDto> fetchGuideBySlug(
    String slug, {
    CancelToken? cancelToken,
  }) {
    return guardApiCall(
      () => _api.getGuideBySlug(slug, cancelToken: cancelToken),
    );
  }
}
