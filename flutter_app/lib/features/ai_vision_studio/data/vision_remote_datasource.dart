import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_catalog_state.dart';

/// Remote datasource reusing TechHub+'s shared authenticated [Dio] client.
class VisionRemoteDatasource {
  const VisionRemoteDatasource(this._dio);

  final Dio _dio;

  Future<VisionRemoteCatalog> fetchFeatures({CancelToken? cancelToken}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.aiVisionFeatures,
      cancelToken: cancelToken,
    );
    final data = response.data;
    if (data == null) throw const FormatException('Empty vision catalog');

    final constraintsJson = data['upload_constraints'];
    final constraints = constraintsJson is Map<String, dynamic>
        ? VisionUploadConstraints.fromJson(constraintsJson)
        : const VisionUploadConstraints();

    final credits = <String, int>{};
    final enabled = <String>{};
    final tools = data['tools'];
    if (tools is List) {
      for (final row in tools) {
        if (row case {
          'id': final String id,
          'estimated_credits': final int cost,
          'availability': final String status,
        } when cost >= 0) {
          credits[id] = cost;
          if (status == 'available') {
            enabled.add(id);
          }
        }
      }
    }

    return VisionRemoteCatalog(
      uploadConstraints: constraints,
      creditsByToolId: Map<String, int>.unmodifiable(credits),
      enabledToolIds: Set<String>.unmodifiable(enabled),
    );
  }
}
