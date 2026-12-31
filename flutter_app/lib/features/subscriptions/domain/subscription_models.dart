import 'package:flutter/foundation.dart';

/// Backend-configured subscription plan metadata (no hardcoded commercial prices).
@immutable
class SubscriptionPlanModel {
  const SubscriptionPlanModel({
    required this.id,
    required this.code,
    required this.displayName,
    required this.description,
    required this.monthlyAiCredits,
    required this.billingPeriod,
    required this.googlePlayProductId,
    required this.basePlanId,
    required this.active,
    required this.configured,
  });

  final String id;
  final String code;
  final String displayName;
  final String description;
  final int monthlyAiCredits;
  final String billingPeriod;
  final String? googlePlayProductId;
  final String? basePlanId;
  final bool active;
  final bool configured;

  bool get isYearly => billingPeriod.toLowerCase() == 'yearly';

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanModel(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      displayName: (json['display_name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      monthlyAiCredits: (json['monthly_ai_credits'] as num?)?.toInt() ?? 0,
      billingPeriod: (json['billing_period'] ?? 'monthly').toString(),
      googlePlayProductId: json['google_play_product_id'] as String?,
      basePlanId: json['base_plan_id'] as String?,
      active: json['active'] != false,
      configured: json['configured'] == true,
    );
  }
}

/// Verified server-side user subscription record.
@immutable
class UserSubscriptionModel {
  const UserSubscriptionModel({
    required this.id,
    required this.planId,
    required this.status,
    required this.provider,
    required this.autoRenewing,
    this.googlePlayProductId,
    this.basePlanId,
    this.acknowledgementState = 'unknown',
    this.currentPeriodStart,
    this.currentPeriodEnd,
    this.cancelledAt,
    this.lastVerifiedAt,
  });

  final String id;
  final String planId;
  final String status;
  final String provider;
  final String? googlePlayProductId;
  final String? basePlanId;
  final String acknowledgementState;
  final DateTime? currentPeriodStart;
  final DateTime? currentPeriodEnd;
  final bool autoRenewing;
  final DateTime? cancelledAt;
  final DateTime? lastVerifiedAt;

  factory UserSubscriptionModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDt(Object? raw) =>
        raw is String ? DateTime.tryParse(raw) : null;
    return UserSubscriptionModel(
      id: (json['id'] ?? '').toString(),
      planId: (json['plan_id'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      provider: (json['provider'] ?? 'google_play').toString(),
      googlePlayProductId: json['google_play_product_id'] as String?,
      basePlanId: json['base_plan_id'] as String?,
      acknowledgementState:
          (json['acknowledgement_state'] ?? 'unknown').toString(),
      currentPeriodStart: parseDt(json['current_period_start']),
      currentPeriodEnd: parseDt(json['current_period_end']),
      autoRenewing: json['auto_renewing'] == true,
      cancelledAt: parseDt(json['cancelled_at']),
      lastVerifiedAt: parseDt(json['last_verified_at']),
    );
  }
}

/// Response from `GET /api/v1/subscriptions/current`.
@immutable
class CurrentSubscriptionModel {
  const CurrentSubscriptionModel({
    required this.hasActiveSubscription,
    required this.effectiveAccessLevel,
    required this.premiumEnabled,
    required this.monthlyAiCreditAllowance,
    required this.totalAvailableCredits,
    required this.reservedCredits,
    this.subscription,
  });

  final bool hasActiveSubscription;
  final String effectiveAccessLevel;
  final bool premiumEnabled;
  final int monthlyAiCreditAllowance;
  final int totalAvailableCredits;
  final int reservedCredits;
  final UserSubscriptionModel? subscription;

  factory CurrentSubscriptionModel.fromJson(Map<String, dynamic> json) {
    final rawSub = json['subscription'];
    final rawWallet = json['wallet'];
    final walletMap = rawWallet is Map<String, dynamic> ? rawWallet : const {};
    return CurrentSubscriptionModel(
      hasActiveSubscription: json['has_active_subscription'] == true,
      effectiveAccessLevel:
          (json['effective_access_level'] ?? 'free').toString(),
      premiumEnabled: json['premium_enabled'] == true,
      monthlyAiCreditAllowance:
          (json['monthly_ai_credit_allowance'] as num?)?.toInt() ?? 0,
      totalAvailableCredits:
          (walletMap['total_available'] as num?)?.toInt() ?? 0,
      reservedCredits: (walletMap['reserved_credits'] as num?)?.toInt() ?? 0,
      subscription: rawSub is Map<String, dynamic>
          ? UserSubscriptionModel.fromJson(rawSub)
          : null,
    );
  }
}

/// Response from `POST /api/v1/subscriptions/google-play/verify|restore`.
@immutable
class SubscriptionVerifyResult {
  const SubscriptionVerifyResult({
    required this.subscription,
    required this.effectiveAccessLevel,
    required this.premiumEnabled,
    required this.creditsGranted,
    required this.alreadyGranted,
    required this.aiCreditBalance,
    required this.needsAcknowledgement,
  });

  final UserSubscriptionModel subscription;
  final String effectiveAccessLevel;
  final bool premiumEnabled;
  final int creditsGranted;
  final bool alreadyGranted;
  final int aiCreditBalance;
  final bool needsAcknowledgement;

  factory SubscriptionVerifyResult.fromJson(Map<String, dynamic> json) {
    return SubscriptionVerifyResult(
      subscription: UserSubscriptionModel.fromJson(
        (json['subscription'] as Map<String, dynamic>? ?? const {}),
      ),
      effectiveAccessLevel:
          (json['effective_access_level'] ?? 'free').toString(),
      premiumEnabled: json['premium_enabled'] == true,
      creditsGranted: (json['credits_granted'] as num?)?.toInt() ?? 0,
      alreadyGranted: json['already_granted'] == true,
      aiCreditBalance: (json['ai_credit_balance'] as num?)?.toInt() ?? 0,
      needsAcknowledgement: json['needs_acknowledgement'] == true,
    );
  }
}

/// Store-provided product details (prices always originate from Google Play).
@immutable
class StoreProductInfo {
  const StoreProductInfo({
    required this.productId,
    required this.basePlanId,
    required this.formattedPrice,
    required this.currencyCode,
    required this.rawPrice,
  });

  final String productId;
  final String basePlanId;
  final String formattedPrice;
  final String currencyCode;
  final double rawPrice;
}

enum BillingPurchaseStatus {
  pending,
  purchased,
  restored,
  canceled,
  error,
}

@immutable
class BillingPurchaseEvent {
  const BillingPurchaseEvent({
    required this.status,
    required this.productId,
    this.basePlanId,
    this.purchaseToken,
    this.errorMessage,
    this.purchaseHandle,
  });

  final BillingPurchaseStatus status;
  final String productId;
  final String? basePlanId;
  final String? purchaseToken;
  final String? errorMessage;
  final Object? purchaseHandle;
}
