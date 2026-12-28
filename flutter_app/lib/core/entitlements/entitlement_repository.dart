import 'package:dio/dio.dart';
import 'package:techhub_app/core/entitlements/entitlement_model.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';

/// Fetches server-authoritative entitlements for the authenticated session.
class EntitlementRepository {
  const EntitlementRepository(this._dio);

  final Dio _dio;

  Future<EntitlementModel> fetchCurrentEntitlements({
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.accountEntitlements,
      cancelToken: cancelToken,
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Empty entitlement response');
    }
    return EntitlementModel.fromJson(data);
  }
}
