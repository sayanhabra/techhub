import 'dart:async';

import 'package:techhub_app/features/subscriptions/domain/subscription_models.dart';

/// Provider-neutral store adapter ready for Flutter's `in_app_purchase` package.
///
/// SECURITY RULE: Local purchase callbacks NEVER activate Premium directly.
/// Every purchase token must be verified by FastAPI before completing/acknowledging.
abstract class BillingStoreClient {
  Stream<List<BillingPurchaseEvent>> get purchaseUpdates;

  Future<bool> isStoreAvailable();

  Future<Map<String, StoreProductInfo>> queryProducts(
    List<SubscriptionPlanModel> plans,
  );

  Future<void> buySubscription(SubscriptionPlanModel plan);

  Future<void> restorePurchases();

  Future<void> completePurchase(BillingPurchaseEvent event);

  Future<void> dispose();
}

/// Safe fail-closed default used until Google Play Console products are configured.
class UnavailableBillingStoreClient implements BillingStoreClient {
  final _controller = StreamController<List<BillingPurchaseEvent>>.broadcast();

  @override
  Stream<List<BillingPurchaseEvent>> get purchaseUpdates => _controller.stream;

  @override
  Future<bool> isStoreAvailable() async => false;

  @override
  Future<Map<String, StoreProductInfo>> queryProducts(
    List<SubscriptionPlanModel> plans,
  ) async => const {};

  @override
  Future<void> buySubscription(SubscriptionPlanModel plan) async {
    throw UnsupportedError('Google Play Billing is not configured yet.');
  }

  @override
  Future<void> restorePurchases() async {
    throw UnsupportedError('Google Play Billing is not configured yet.');
  }

  @override
  Future<void> completePurchase(BillingPurchaseEvent event) async {}

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}
