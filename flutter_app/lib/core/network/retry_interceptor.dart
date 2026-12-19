import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';

/// Callback signature used to wait between retry attempts (injectable for tests).
typedef RetryDelayScheduler = Future<void> Function(Duration delay);

/// Applies cold-start timeout elevation for the initial request(s) before the
/// server responds, and performs bounded exponential-backoff retries ONLY for
/// idempotent requests hitting transient transport/gateway failures.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this._dio,
    this.maxRetries = 2,
    this.baseDelay = const Duration(seconds: 2),
    this.firstRequestConnectTimeout = const Duration(seconds: 30),
    this.firstRequestReceiveTimeout = const Duration(seconds: 90),
    this.enableLogging = false,
    RetryDelayScheduler? delayScheduler,
    void Function(String line)? logSink,
  }) : _delayScheduler = delayScheduler ?? Future<void>.delayed,
       _logSink = logSink ?? debugPrint;

  static const String retryAttemptExtra = '_retryAttempt';
  static const String idempotentExtra = '_retryIdempotent';
  static const String disableRetryExtra = '_disableRetry';
  static const String coldStartTimeoutExtra = '_coldStartTimeout';

  static const Set<String> _safeIdempotentMethods = {'GET', 'HEAD', 'OPTIONS'};
  static const Set<int> _retryableStatusCodes = {502, 503, 504};

  final Dio _dio;
  final int maxRetries;
  final Duration baseDelay;
  final Duration firstRequestConnectTimeout;
  final Duration firstRequestReceiveTimeout;
  final bool enableLogging;
  final RetryDelayScheduler _delayScheduler;
  final void Function(String line) _logSink;

  bool _serverWarmedUp = false;

  @visibleForTesting
  bool get isServerWarmedUp => _serverWarmedUp;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final allowColdStartTimeout =
        !_serverWarmedUp || options.extra[coldStartTimeoutExtra] == true;

    if (allowColdStartTimeout) {
      final currentConnect = options.connectTimeout;
      if (currentConnect == null ||
          currentConnect < firstRequestConnectTimeout) {
        options.connectTimeout = firstRequestConnectTimeout;
      }

      final currentReceive = options.receiveTimeout;
      if (currentReceive == null ||
          currentReceive < firstRequestReceiveTimeout) {
        options.receiveTimeout = firstRequestReceiveTimeout;
      }
    }

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _serverWarmedUp = true;
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;

    if (options.cancelToken?.isCancelled == true ||
        err.type == DioExceptionType.cancel) {
      handler.next(err);
      return;
    }

    final isTransient = _isTransientFailure(err);
    if (!isTransient && err.response?.statusCode != null) {
      // Server responded cleanly with an application status (e.g. 400/401/404/422/500).
      _serverWarmedUp = true;
    }

    final currentAttempt = (options.extra[retryAttemptExtra] as int?) ?? 0;

    if (options.extra[disableRetryExtra] == true ||
        !_isIdempotentRequest(options) ||
        !isTransient ||
        currentAttempt >= maxRetries) {
      handler.next(err);
      return;
    }

    final nextAttempt = currentAttempt + 1;
    final delay = baseDelay == Duration.zero
        ? Duration.zero
        : baseDelay * (1 << currentAttempt);

    if (enableLogging) {
      final status = err.response?.statusCode ?? 'NETWORK';
      _logSink(
        '[API] RETRY $nextAttempt/$maxRetries ${options.method} ${options.path} '
        'in ${delay.inMilliseconds}ms '
        '(status=$status, error_type=${err.type.name})',
      );
    }

    await _delayScheduler(delay);

    if (options.cancelToken?.isCancelled == true) {
      handler.next(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          error: err.error,
        ),
      );
      return;
    }

    final retryExtra = Map<String, dynamic>.from(options.extra)
      ..[retryAttemptExtra] = nextAttempt;

    final retryOptions = options.copyWith(extra: retryExtra);

    try {
      final response = await _dio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  static bool _isIdempotentRequest(RequestOptions options) {
    final method = options.method.trim().toUpperCase();
    if (_safeIdempotentMethods.contains(method)) {
      return true;
    }
    return options.extra[idempotentExtra] == true;
  }

  static bool _isTransientFailure(DioException err) {
    final inner = err.error;
    if (inner is ApiException &&
        (inner.type == ApiExceptionType.noInternet ||
            inner.type == ApiExceptionType.connectionTimeout ||
            inner.type == ApiExceptionType.receiveTimeout)) {
      return true;
    }

    switch (err.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return true;
      case DioExceptionType.unknown:
        return inner is SocketException;
      case DioExceptionType.badResponse:
        final status = err.response?.statusCode;
        return status != null && _retryableStatusCodes.contains(status);
      case DioExceptionType.sendTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
        return false;
    }
  }
}
