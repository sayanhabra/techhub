import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/features/credit_recharge/domain/credit_pack_models.dart';

/// Backend-authoritative AI credit recharge API repository.
class CreditRechargeRepository {
  const CreditRechargeRepository(this._dio);

  final Dio _dio;

  Future<List<CreditPackModel>> fetchPacks({CancelToken? cancelToken}) async {
    final res = await _dio.get<List<dynamic>>(
      ApiEndpoints.creditPacks,
      cancelToken: cancelToken,
    );
    return (res.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(CreditPackModel.fromJson)
        .toList(growable: false);
  }

  Future<CreditVerifyResult> verifyPurchase({
    required String purchaseToken,
    required String productId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.creditGooglePlayVerify,
      data: {
        'purchase_token': purchaseToken,
        'product_id': productId,
        'platform': 'android',
      },
    );
    final data = res.data;
    if (data == null) {
      throw const FormatException('Empty credit verification response');
    }
    return CreditVerifyResult.fromJson(data);
  }

  Future<List<CreditPurchaseModel>> fetchPurchaseHistory({
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.creditPurchases,
      queryParameters: {'limit': limit, 'offset': offset},
    );
    final items = (res.data?['items'] as List<dynamic>?) ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(CreditPurchaseModel.fromJson)
        .toList(growable: false);
  }

  Future<List<CreditHistoryItem>> fetchCreditHistory({
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.creditHistory,
      queryParameters: {'limit': limit, 'offset': offset},
    );
    final items = (res.data?['items'] as List<dynamic>?) ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(CreditHistoryItem.fromJson)
        .toList(growable: false);
  }
}
