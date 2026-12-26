import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/retry_interceptor.dart';

/// Structured, development-safe Dio HTTP logger that prints every request,
/// response, and error (URL, query params, headers, pretty JSON bodies,
/// status code, latency, and `x-request-id`) while redacting sensitive
/// credentials and tokens.
class DioLogger extends Interceptor {
  DioLogger({
    void Function(String line)? logSink,
    this.requestHeader = true,
    this.requestBody = true,
    this.responseHeader = true,
    this.responseBody = true,
    this.error = true,
    this.maxBodyCharacters = 16000,
  }) : _logSink = logSink ?? debugPrint;

  static const privatePayload = 'privatePayload';
  static const String _startTimeExtra = '_dioLoggerStartMicros';
  static const String _redacted = '[REDACTED]';

  static const Set<String> _sensitiveHeaders = {
    'authorization',
    'proxy-authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
    'x-auth-token',
  };

  static const Set<String> _sensitiveKeys = {
    'password',
    'current_password',
    'currentpassword',
    'new_password',
    'newpassword',
    'confirm_password',
    'confirmpassword',
    'access_token',
    'accesstoken',
    'refresh_token',
    'refreshtoken',
    'id_token',
    'idtoken',
    'secret',
    'secret_key',
    'secretkey',
    'api_key',
    'apikey',
    'client_secret',
    'clientsecret',
    'authorization',
  };

  static final RegExp _bearerPattern = RegExp(
    r'bearer\s+\S+',
    caseSensitive: false,
  );

  final void Function(String line) _logSink;
  final bool requestHeader;
  final bool requestBody;
  final bool responseHeader;
  final bool responseBody;
  final bool error;
  final int maxBodyCharacters;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[privatePayload] == true) return handler.next(options);
    options.extra[_startTimeExtra] = DateTime.now().microsecondsSinceEpoch;
    final attempt =
        (options.extra[RetryInterceptor.retryAttemptExtra] as int?) ?? 0;
    final attemptLabel = attempt > 0 ? ' [retry $attempt]' : '';

    final lines = <String>[
      '┌──────────────────────────────────────────────────────────────',
      '│ [API] --> ${options.method} ${options.path}$attemptLabel (${options.uri})',
    ];

    if (options.queryParameters.isNotEmpty) {
      lines.add('│ Query:');
      lines.addAll(
        _formatIndentedLines(_prettyFormatData(options.queryParameters)),
      );
    }

    if (requestHeader && options.headers.isNotEmpty) {
      lines.add('│ Headers:');
      lines.addAll(_formatIndentedLines(_formatHeaders(options.headers)));
    }

    if (requestBody && options.data != null) {
      lines.add('│ Body:');
      lines.addAll(_formatIndentedLines(_prettyFormatData(options.data)));
    }

    lines.add(
      '└──────────────────────────────────────────────────────────────',
    );
    _emitLines(lines);

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    if (options.extra[privatePayload] == true) return handler.next(response);
    final elapsedMs = _elapsedMs(options);
    final requestId = response.headers.value('x-request-id') ?? '-';

    final lines = <String>[
      '┌──────────────────────────────────────────────────────────────',
      '│ [API] <-- ${response.statusCode} ${options.method} ${options.path} '
          '(${elapsedMs}ms, request_id=$requestId, uri=${options.uri})',
    ];

    if (responseHeader && !response.headers.isEmpty) {
      lines.add('│ Headers:');
      lines.addAll(
        _formatIndentedLines(_formatResponseHeaders(response.headers)),
      );
    }

    if (responseBody && response.data != null) {
      lines.add('│ Body:');
      lines.addAll(_formatIndentedLines(_prettyFormatData(response.data)));
    }

    lines.add(
      '└──────────────────────────────────────────────────────────────',
    );
    _emitLines(lines);

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.requestOptions.extra[privatePayload] == true) {
      return handler.next(err);
    }
    if (!error) {
      handler.next(err);
      return;
    }

    final options = err.requestOptions;
    final elapsedMs = _elapsedMs(options);
    final status = err.response?.statusCode ?? 'NETWORK';
    final requestId = err.response?.headers.value('x-request-id') ?? '-';
    final mapped = err.error;
    final apiErrorTag = mapped is ApiException
        ? ', api_error=${mapped.type.name}'
        : '';

    final lines = <String>[
      '┌──────────────────────────────────────────────────────────────',
      '│ [API] <-- ERROR $status ${options.method} ${options.path} '
          '(${elapsedMs}ms, request_id=$requestId, type=${err.type.name}'
          '$apiErrorTag, uri=${options.uri})',
    ];

    final message = err.message;
    if (message != null && message.trim().isNotEmpty) {
      lines.add('│ Message: ${_scrubString(message)}');
    }

    final response = err.response;
    if (response != null) {
      if (responseHeader && !response.headers.isEmpty) {
        lines.add('│ Headers:');
        lines.addAll(
          _formatIndentedLines(_formatResponseHeaders(response.headers)),
        );
      }
      if (responseBody && response.data != null) {
        lines.add('│ Body:');
        lines.addAll(_formatIndentedLines(_prettyFormatData(response.data)));
      }
    }

    lines.add(
      '└──────────────────────────────────────────────────────────────',
    );
    _emitLines(lines);

    handler.next(err);
  }

  int _elapsedMs(RequestOptions options) {
    final startedMicros = options.extra[_startTimeExtra] as int?;
    if (startedMicros == null) return 0;
    final delta = DateTime.now().microsecondsSinceEpoch - startedMicros;
    return delta < 0 ? 0 : (delta / 1000).round();
  }

  String _formatHeaders(Map<String, dynamic> headers) {
    final sanitized = <String, dynamic>{};
    for (final entry in headers.entries) {
      final keyLower = entry.key.toLowerCase();
      if (_sensitiveHeaders.contains(keyLower)) {
        sanitized[entry.key] = _redacted;
      } else {
        sanitized[entry.key] = _sanitizeValue(entry.value, keyHint: keyLower);
      }
    }
    return _encodePrettyJson(sanitized);
  }

  String _formatResponseHeaders(Headers headers) {
    final sanitized = <String, dynamic>{};
    headers.forEach((key, values) {
      final keyLower = key.toLowerCase();
      if (_sensitiveHeaders.contains(keyLower)) {
        sanitized[key] = _redacted;
      } else {
        final joined = values.length == 1 ? values.first : values;
        sanitized[key] = _sanitizeValue(joined, keyHint: keyLower);
      }
    });
    return _encodePrettyJson(sanitized);
  }

  String _prettyFormatData(Object? data) {
    if (data == null) return 'null';

    if (data is FormData) {
      final fields = <String, String>{};
      for (final field in data.fields) {
        final keyLower = field.key.toLowerCase();
        fields[field.key] = _sensitiveKeys.contains(keyLower)
            ? _redacted
            : _scrubString(field.value);
      }
      final files = data.files
          .map(
            (f) =>
                '${f.key}: ${f.value.filename ?? 'blob'} '
                '(${f.value.length} bytes)',
          )
          .toList();
      return _encodePrettyJson({'fields': fields, 'files': files});
    }

    if (data is Uint8List) {
      return '<binary ${data.length} bytes>';
    }

    if (data is List<int>) {
      return '<binary ${data.length} bytes>';
    }

    if (data is String) {
      final trimmed = data.trim();
      if ((trimmed.startsWith('{') && trimmed.endsWith('}')) ||
          (trimmed.startsWith('[') && trimmed.endsWith(']'))) {
        try {
          final decoded = jsonDecode(trimmed);
          return _encodePrettyJson(_sanitizeValue(decoded));
        } catch (_) {
          // Fall through to plain string logging when payload is not valid JSON.
        }
      }
      return _truncate(_scrubString(data));
    }

    if (data is Map || data is List) {
      return _encodePrettyJson(_sanitizeValue(data));
    }

    return _truncate(_scrubString(data.toString()));
  }

  Object? _sanitizeValue(Object? value, {String? keyHint}) {
    if (keyHint != null && _sensitiveKeys.contains(keyHint.toLowerCase())) {
      return _redacted;
    }

    if (value is Map) {
      final result = <String, dynamic>{};
      for (final entry in value.entries) {
        final key = entry.key.toString();
        final keyLower = key.toLowerCase();
        if (_sensitiveKeys.contains(keyLower) ||
            _sensitiveHeaders.contains(keyLower)) {
          result[key] = _redacted;
        } else {
          result[key] = _sanitizeValue(entry.value, keyHint: keyLower);
        }
      }
      return result;
    }

    if (value is List) {
      return value.map((item) => _sanitizeValue(item)).toList();
    }

    if (value is String) {
      return _scrubString(value);
    }

    return value;
  }

  String _scrubString(String input) {
    return input.replaceAll(_bearerPattern, _redacted);
  }

  String _encodePrettyJson(Object? value) {
    try {
      const encoder = JsonEncoder.withIndent('  ');
      return _truncate(encoder.convert(value));
    } catch (_) {
      return _truncate(_scrubString(value.toString()));
    }
  }

  String _truncate(String value) {
    if (value.length <= maxBodyCharacters) {
      return value;
    }
    final remaining = value.length - maxBodyCharacters;
    return '${value.substring(0, maxBodyCharacters)}\n'
        '... [truncated $remaining chars]';
  }

  Iterable<String> _formatIndentedLines(String block) {
    return block.split('\n').map((line) => '│   $line');
  }

  void _emitLines(List<String> lines) {
    for (final line in lines) {
      _logSink(line);
    }
  }
}
