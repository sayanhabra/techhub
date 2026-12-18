import 'dart:io';

import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_error_model.dart';

/// Typed error categories covering HTTP status codes and transport failures.
enum ApiExceptionType {
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validationError,
  rateLimited,
  serverError,
  connectionTimeout,
  receiveTimeout,
  sendTimeout,
  noInternet,
  cancelled,
  unknown,
}

/// Application-safe exception wrapping FastAPI errors and Dio transport failures.
class ApiException implements Exception {
  const ApiException({
    required this.type,
    required this.errorCode,
    required this.message,
    this.statusCode,
    this.requestId,
    this.retryAfter,
    this.details,
  });

  final ApiExceptionType type;
  final int? statusCode;
  final String errorCode;
  final String message;
  final String? requestId;
  final Duration? retryAfter;
  final dynamic details;

  /// Converts any thrown error into an [ApiException].
  factory ApiException.fromObject(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final mapped = error.error;
      if (mapped is ApiException) return mapped;
      return ApiException.fromDioException(error);
    }
    return const ApiException(
      type: ApiExceptionType.unknown,
      errorCode: 'UNKNOWN_ERROR',
      message: 'Something went wrong. Please try again.',
    );
  }

  /// Maps a [DioException] into a sanitized [ApiException] preserving metadata.
  factory ApiException.fromDioException(DioException error) {
    final existing = error.error;
    if (existing is ApiException) {
      return existing;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException(
          type: ApiExceptionType.connectionTimeout,
          errorCode: 'CONNECTION_TIMEOUT',
          message: 'Connection timed out. Please check your network and retry.',
        );
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          type: ApiExceptionType.receiveTimeout,
          errorCode: 'RECEIVE_TIMEOUT',
          message: 'The server took too long to respond. Please try again.',
        );
      case DioExceptionType.sendTimeout:
        return const ApiException(
          type: ApiExceptionType.sendTimeout,
          errorCode: 'SEND_TIMEOUT',
          message: 'Sending request timed out. Please try again.',
        );
      case DioExceptionType.transformTimeout:
        return const ApiException(
          type: ApiExceptionType.receiveTimeout,
          errorCode: 'TRANSFORM_TIMEOUT',
          message: 'Processing response timed out. Please try again.',
        );
      case DioExceptionType.cancel:
        return const ApiException(
          type: ApiExceptionType.cancelled,
          errorCode: 'REQUEST_CANCELLED',
          message: 'Request was cancelled.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          type: ApiExceptionType.noInternet,
          errorCode: 'NO_INTERNET',
          message:
              'Unable to reach server. Please check your internet connection.',
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          type: ApiExceptionType.unknown,
          errorCode: 'CERTIFICATE_ERROR',
          message: 'Secure connection could not be verified.',
        );
      case DioExceptionType.badResponse:
        return _fromBadResponse(error.response);
      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return const ApiException(
            type: ApiExceptionType.noInternet,
            errorCode: 'NO_INTERNET',
            message: 'No internet connection. Please try again.',
          );
        }
        return const ApiException(
          type: ApiExceptionType.unknown,
          errorCode: 'UNKNOWN_ERROR',
          message: 'An unexpected network error occurred. Please try again.',
        );
    }
  }

  static ApiException _fromBadResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final headerRequestId = _extractRequestIdHeader(response?.headers);
    final retryAfter = _parseRetryAfter(response?.headers.value('retry-after'));
    final parsedError = _tryParseErrorEnvelope(response?.data);

    final type = _mapStatusToType(statusCode);
    final defaultCode = _defaultErrorCode(type);
    final fallbackMessage = _defaultUserSafeMessage(type);

    final isServerError = statusCode != null && statusCode >= 500;
    final resolvedMessage = isServerError
        ? _sanitizeServerMessage(parsedError?.message, fallbackMessage)
        : (parsedError?.message.trim().isNotEmpty == true
              ? parsedError!.message.trim()
              : fallbackMessage);

    return ApiException(
      type: type,
      statusCode: statusCode,
      errorCode: parsedError?.code ?? defaultCode,
      message: resolvedMessage,
      requestId: parsedError?.requestId ?? headerRequestId,
      retryAfter: retryAfter,
      details: isServerError ? null : parsedError?.details,
    );
  }

  static ApiErrorDetail? _tryParseErrorEnvelope(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data['error'] is Map<String, dynamic>) {
        try {
          return ApiErrorEnvelope.fromJson(data).error;
        } catch (_) {
          return null;
        }
      }
      if (data['error'] is Map) {
        try {
          final normalized = Map<String, dynamic>.from(data['error'] as Map);
          return ApiErrorDetail.fromJson(normalized);
        } catch (_) {
          return null;
        }
      }
    } else if (data is Map) {
      return _tryParseErrorEnvelope(Map<String, dynamic>.from(data));
    }
    return null;
  }

  static String? _extractRequestIdHeader(Headers? headers) {
    final value = headers?.value('x-request-id')?.trim();
    return (value != null && value.isNotEmpty) ? value : null;
  }

  static Duration? _parseRetryAfter(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final seconds = int.tryParse(trimmed);
    if (seconds != null && seconds >= 0) {
      return Duration(seconds: seconds);
    }

    try {
      final targetDate = HttpDate.parse(trimmed);
      final delta = targetDate.difference(DateTime.now().toUtc());
      return delta.isNegative ? Duration.zero : delta;
    } catch (_) {
      return null;
    }
  }

  static String _sanitizeServerMessage(String? candidate, String fallback) {
    if (candidate == null || candidate.trim().isEmpty) {
      return fallback;
    }
    final normalized = candidate.toLowerCase();
    const leakedMarkers = [
      'traceback',
      'sqlalchemy',
      'psycopg',
      'asyncpg',
      'exception:',
      'file "/',
      'stack',
    ];
    for (final marker in leakedMarkers) {
      if (normalized.contains(marker)) {
        return fallback;
      }
    }
    return candidate.trim();
  }

  static ApiExceptionType _mapStatusToType(int? statusCode) {
    return switch (statusCode) {
      400 => ApiExceptionType.badRequest,
      401 => ApiExceptionType.unauthorized,
      403 => ApiExceptionType.forbidden,
      404 => ApiExceptionType.notFound,
      409 => ApiExceptionType.conflict,
      422 => ApiExceptionType.validationError,
      429 => ApiExceptionType.rateLimited,
      500 || 502 || 503 => ApiExceptionType.serverError,
      _ when statusCode != null && statusCode >= 500 =>
        ApiExceptionType.serverError,
      _ => ApiExceptionType.unknown,
    };
  }

  static String _defaultErrorCode(ApiExceptionType type) {
    return switch (type) {
      ApiExceptionType.badRequest => 'BAD_REQUEST',
      ApiExceptionType.unauthorized => 'UNAUTHORIZED',
      ApiExceptionType.forbidden => 'FORBIDDEN',
      ApiExceptionType.notFound => 'NOT_FOUND',
      ApiExceptionType.conflict => 'CONFLICT',
      ApiExceptionType.validationError => 'VALIDATION_ERROR',
      ApiExceptionType.rateLimited => 'RATE_LIMIT_EXCEEDED',
      ApiExceptionType.serverError => 'INTERNAL_SERVER_ERROR',
      ApiExceptionType.connectionTimeout => 'CONNECTION_TIMEOUT',
      ApiExceptionType.receiveTimeout => 'RECEIVE_TIMEOUT',
      ApiExceptionType.sendTimeout => 'SEND_TIMEOUT',
      ApiExceptionType.noInternet => 'NO_INTERNET',
      ApiExceptionType.cancelled => 'REQUEST_CANCELLED',
      ApiExceptionType.unknown => 'UNKNOWN_ERROR',
    };
  }

  static String _defaultUserSafeMessage(ApiExceptionType type) {
    return switch (type) {
      ApiExceptionType.badRequest =>
        'The request could not be processed. Please check your input.',
      ApiExceptionType.unauthorized =>
        'Your session has expired. Please sign in again.',
      ApiExceptionType.forbidden =>
        'You do not have permission to perform this action.',
      ApiExceptionType.notFound => 'The requested resource was not found.',
      ApiExceptionType.conflict => 'This action conflicts with existing data.',
      ApiExceptionType.validationError =>
        'Please review the highlighted fields and try again.',
      ApiExceptionType.rateLimited =>
        'Too many requests. Please wait a moment before trying again.',
      ApiExceptionType.serverError =>
        'The service is temporarily unavailable. Please try again shortly.',
      ApiExceptionType.connectionTimeout =>
        'Connection timed out. Please check your network.',
      ApiExceptionType.receiveTimeout =>
        'The server took too long to respond. Please try again.',
      ApiExceptionType.sendTimeout =>
        'Request upload timed out. Please try again.',
      ApiExceptionType.noInternet =>
        'No internet connection. Please check your network.',
      ApiExceptionType.cancelled => 'Request was cancelled.',
      ApiExceptionType.unknown =>
        'An unexpected error occurred. Please try again.',
    };
  }

  @override
  String toString() =>
      'ApiException(type: $type, statusCode: $statusCode, errorCode: $errorCode, requestId: $requestId, message: $message)';
}
