import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/dio_logger.dart';
import 'package:techhub_app/core/network/retry_interceptor.dart';
import '../domain/productivity.dart';

class ProductivityDatasource {
  const ProductivityDatasource(this.dio);
  final Dio dio;

  Future<Map<String, dynamic>> features() async =>
      (await dio.get<Map<String, dynamic>>(
        ApiEndpoints.productivityFeatures,
      )).data ??
      (throw const FormatException());

  Future<List<dynamic>> recent() async =>
      (await dio.get<List<dynamic>>(
        ApiEndpoints.productivityRecent,
        options: Options(extra: const {DioLogger.privatePayload: true}),
      )).data ??
      (throw const FormatException());

  Future<Map<String, dynamic>> generate(ProductivityRequest body) async {
    final response = await dio.post<Map<String, dynamic>>(
      ApiEndpoints.productivityGenerate,
      data: body.toJson(),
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

class RemoteProductivityRepository implements ProductivityRepository {
  const RemoteProductivityRepository(this.source);
  final ProductivityDatasource source;

  @override
  Future<ProductivityCatalog> catalog() async =>
      ProductivityCatalog.fromJson(await source.features());

  @override
  Future<List<ProductivityActivity>> recent() async {
    final rows = await source.recent();
    return [
      for (final row in rows.take(5))
        if (ProductivityTool.byId[row['tool_id']] case final tool?)
          (
            tool: tool,
            createdAt: DateTime.parse(row['created_at'] as String).toLocal(),
          ),
    ];
  }

  @override
  Future<ProductivityResult> generate(ProductivityRequest request) async =>
      ProductivityResult.parse(request, await source.generate(request));
}
