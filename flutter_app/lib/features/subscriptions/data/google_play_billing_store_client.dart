import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:techhub_app/features/subscriptions/data/billing_store_client.dart';
import 'package:techhub_app/features/subscriptions/domain/subscription_models.dart';

/// Real Google Play Billing adapter backed by Flutter's `in_app_purchase`.
///
/// SECURITY RULE: Never activates Premium locally; every purchase token is
/// forwarded to FastAPI for server-side `purchases.subscriptionsv2.get`
/// verification before `completePurchase()` is called.
class GooglePlayBillingStoreClient implements BillingStoreClient {
  GooglePlayBillingStoreClient({InAppPurchase? store})
    : _store = store ?? InAppPurchase.instance {
    _nativeSub = _store.purchaseStream.listen(_handlePurchaseUpdates);
  }

  final InAppPurchase _store;
  final _controller = StreamController<List<BillingPurchaseEvent>>.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _nativeSub;
  final Map<String, _ResolvedOffer> _offersByPlanKey = {};

  @override
  Stream<List<BillingPurchaseEvent>> get purchaseUpdates => _controller.stream;

  @override
  Future<bool> isStoreAvailable() => _store.isAvailable();

  @override
  Future<Map<String, StoreProductInfo>> queryProducts(
    List<SubscriptionPlanModel> plans,
  ) async {
    _offersByPlanKey.clear();
    final productIds = plans
        .map((p) => p.googlePlayProductId)
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet();
    if (productIds.isEmpty) return const {};

    final response = await _store.queryProductDetails(productIds);
    final result = <String, StoreProductInfo>{};

    for (final details in response.productDetails) {
      if (details is GooglePlayProductDetails) {
        final offers = details.productDetails.subscriptionOfferDetails;
        if (offers != null && offers.isNotEmpty) {
          for (final offer in offers) {
            final basePlanId = offer.basePlanId;
            final key = '${details.id}:$basePlanId';
            if (result.containsKey(key)) continue;
            final phases = offer.pricingPhases;
            final phase = phases.isNotEmpty ? phases.last : null;
            _offersByPlanKey[key] = _ResolvedOffer(
              details: details,
              offerToken: offer.offerIdToken,
            );
            result[key] = StoreProductInfo(
              productId: details.id,
              basePlanId: basePlanId,
              formattedPrice: phase?.formattedPrice ?? details.price,
              currencyCode: phase?.priceCurrencyCode ?? details.currencyCode,
              rawPrice: phase != null
                  ? phase.priceAmountMicros / 1000000.0
                  : details.rawPrice,
            );
          }
          continue;
        }
      }

      // Fallback for non-Android or single-offer product entries.
      for (final plan in plans.where((p) => p.googlePlayProductId == details.id)) {
        final basePlanId = plan.basePlanId ?? '';
        final key = '${details.id}:$basePlanId';
        _offersByPlanKey[key] = _ResolvedOffer(details: details);
        result[key] = StoreProductInfo(
          productId: details.id,
          basePlanId: basePlanId,
          formattedPrice: details.price,
          currencyCode: details.currencyCode,
          rawPrice: details.rawPrice,
        );
      }
    }

    return result;
  }

  @override
  Future<void> buySubscription(SubscriptionPlanModel plan) async {
    final key = '${plan.googlePlayProductId ?? ''}:${plan.basePlanId ?? ''}';
    final resolved = _offersByPlanKey[key];
    if (resolved == null) {
      throw StateError('Google Play offer not loaded for $key.');
    }

    final details = resolved.details;
    final param = details is GooglePlayProductDetails
        ? GooglePlayPurchaseParam(
            productDetails: details,
            offerToken: resolved.offerToken,
          )
        : PurchaseParam(productDetails: details);

    final started = await _store.buyNonConsumable(purchaseParam: param);
    if (!started) {
      throw StateError('Google Play could not launch the subscription sheet.');
    }
  }

  @override
  Future<void> restorePurchases() => _store.restorePurchases();

  @override
  Future<void> completePurchase(BillingPurchaseEvent event) async {
    final handle = event.purchaseHandle;
    if (handle is PurchaseDetails && handle.pendingCompletePurchase) {
      await _store.completePurchase(handle);
    }
  }

  void _handlePurchaseUpdates(List<PurchaseDetails> updates) {
    final mapped = <BillingPurchaseEvent>[];
    for (final details in updates) {
      final status = switch (details.status) {
        PurchaseStatus.pending => BillingPurchaseStatus.pending,
        PurchaseStatus.purchased => BillingPurchaseStatus.purchased,
        PurchaseStatus.restored => BillingPurchaseStatus.restored,
        PurchaseStatus.canceled => BillingPurchaseStatus.canceled,
        PurchaseStatus.error => BillingPurchaseStatus.error,
      };
      mapped.add(
        BillingPurchaseEvent(
          status: status,
          productId: details.productID,
          purchaseToken: details.verificationData.serverVerificationData,
          errorMessage: details.error?.message,
          purchaseHandle: details,
        ),
      );
    }
    if (!_controller.isClosed) {
      _controller.add(mapped);
    }
  }

  @override
  Future<void> dispose() async {
    await _nativeSub?.cancel();
    _nativeSub = null;
    await _controller.close();
  }
}

class _ResolvedOffer {
  const _ResolvedOffer({required this.details, this.offerToken});

  final ProductDetails details;
  final String? offerToken;
}
