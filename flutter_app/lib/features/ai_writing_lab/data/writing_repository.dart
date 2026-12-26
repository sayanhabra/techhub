import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/dio_logger.dart';
import 'package:techhub_app/core/network/retry_interceptor.dart';
import '../domain/entities/writing_generation.dart';

class WritingRemoteDatasource {
  const WritingRemoteDatasource(this.dio);
  final Dio dio;
  Future<Map<String, dynamic>> generate(WritingRequest request) async {
    final response = await dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiWritingGenerate,
      data: request.toJson(),
      options: Options(
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 45),
        extra: const {
          RetryInterceptor.disableRetryExtra: true,
          DioLogger.privatePayload: true,
        },
      ),
    );
    return response.data ?? (throw const FormatException());
  }
}

class WritingRepositoryImpl implements WritingRepository {
  const WritingRepositoryImpl(this.remote);
  final WritingRemoteDatasource remote;
  @override
  Future<WritingResult> generate(WritingRequest request) async {
    try {
      final result = WritingResult.fromJson(await remote.generate(request));
      if (result.toolId != request.toolId) throw const FormatException();
      return result;
    } on DioException catch (e) {
      if (e.response?.data case {'error': {'code': String code}}) {
        final reason=switch(code){
          'SAME_LANGUAGE'=>WritingFailure.sameLanguage,
          'QUOTA_EXCEEDED'=>WritingFailure.insufficient,
          'PRICE_CHANGED'=>WritingFailure.priceChanged,
          'PREMIUM_REQUIRED'=>WritingFailure.premium,
          'GENERATION_LIMIT'||'REGENERATION_LIMIT'=>WritingFailure.dailyLimit,
          _=>null,
        };
        if(reason!=null) throw reason;
      }
      throw switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.transformTimeout => WritingFailure.timeout,
        DioExceptionType.connectionError => WritingFailure.offline,
        DioExceptionType.cancel => WritingFailure.cancelled,
        _ => switch (e.response?.statusCode) {
          401 => WritingFailure.unauthorized,
          403 => WritingFailure.unavailable,
          409 => WritingFailure.duplicate,
          400 || 422 => WritingFailure.invalid,
          429 => WritingFailure.limit,
          _ => WritingFailure.failed,
        },
      };
    } catch (_) {
      throw WritingFailure.failed;
    }
  }
}
