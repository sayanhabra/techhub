import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/features/subscriptions/domain/subscription_models.dart';

/// Backend-authoritative subscription API client.
class SubscriptionRepository {
  const SubscriptionRepository(this._dio);

  final Dio _dio;

  Future<List<SubscriptionPlanModel>> fetchPlans({
    CancelToken? cancelToken,
  }) async {
    final res = await _dio.get<List<dynamic>>(
      ApiEndpoints.subscriptionPlans,
      cancelToken: cancelToken,
    );
    final raw = res.data ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(SubscriptionPlanModel.fromJson)
        .toList(growable: false);
  }

  Future<CurrentSubscriptionModel> fetchCurrent({
    CancelToken? cancelToken,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.subscriptionCurrent,
      cancelToken: cancelToken,
    );
    final data = res.data;
    if (data == null) {
      throw const FormatException('Empty current subscription response');
    }
    return CurrentSubscriptionModel.fromJson(data);
  }

  Future<SubscriptionVerifyResult> verifyGooglePlayPurchase({
    required String purchaseToken,
    required String productId,
    String? basePlanId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.subscriptionGooglePlayVerify,
      data: {
        'purchase_token': purchaseToken,
        'product_id': productId,
        'base_plan_id': ?basePlanId,
        'platform': 'android',
      },
    );
    final data = res.data;
    if (data == null) {
      throw const FormatException('Empty verification response');
    }
    return SubscriptionVerifyResult.fromJson(data);
  }

  Future<SubscriptionVerifyResult> restoreGooglePlayPurchase({
    required String purchaseToken,
    required String productId,
    String? basePlanId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.subscriptionGooglePlayRestore,
      data: {
        'purchase_token': purchaseToken,
        'product_id': productId,
        'base_plan_id': ?basePlanId,
        'platform': 'android',
      },
    );
    final data = res.data;
    if (data == null) {
      throw const FormatException('Empty restore response');
    }
    return SubscriptionVerifyResult.fromJson(data);
  }
}
