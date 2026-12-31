import 'package:flutter/foundation.dart';

/// Server-authoritative AI credit pack catalog item (no hardcoded prices).
@immutable
class CreditPackModel {
  const CreditPackModel({
    required this.id,
    required this.code,
    required this.googlePlayProductId,
    required this.displayName,
    required this.description,
    required this.credits,
    required this.active,
    required this.configured,
  });

  final String id;
  final String code;
  final String googlePlayProductId;
  final String displayName;
  final String description;
  final int credits;
  final bool active;
  final bool configured;

  factory CreditPackModel.fromJson(Map<String, dynamic> json) {
    return CreditPackModel(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      googlePlayProductId: (json['google_play_product_id'] ?? '').toString(),
      displayName: (json['display_name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      credits: (json['credits'] as num?)?.toInt() ?? 0,
      active: json['active'] != false,
      configured: json['configured'] == true,
    );
  }
}

/// Verified consumable credit purchase summary (raw tokens never exposed).
@immutable
class CreditPurchaseModel {
  const CreditPurchaseModel({
    required this.id,
    required this.googlePlayProductId,
    required this.purchaseState,
    required this.consumptionState,
    required this.grantedCredits,
    this.externalOrderId,
    this.lastError,
  });

  final String id;
  final String googlePlayProductId;
  final String purchaseState;
  final String consumptionState;
  final int grantedCredits;
  final String? externalOrderId;
  final String? lastError;

  factory CreditPurchaseModel.fromJson(Map<String, dynamic> json) {
    return CreditPurchaseModel(
      id: (json['id'] ?? '').toString(),
      googlePlayProductId: (json['google_play_product_id'] ?? '').toString(),
      purchaseState: (json['purchase_state'] ?? 'pending').toString(),
      consumptionState: (json['consumption_state'] ?? 'not_consumed')
          .toString(),
      grantedCredits: (json['granted_credits'] as num?)?.toInt() ?? 0,
      externalOrderId: json['external_order_id'] as String?,
      lastError: json['last_error'] as String?,
    );
  }
}

@immutable
class CreditVerifyResult {
  const CreditVerifyResult({
    required this.purchase,
    required this.creditsGranted,
    required this.alreadyGranted,
    required this.purchasedCreditsBalance,
    required this.totalAvailableCredits,
    required this.needsConsumeRetry,
  });

  final CreditPurchaseModel purchase;
  final int creditsGranted;
  final bool alreadyGranted;
  final int purchasedCreditsBalance;
  final int totalAvailableCredits;
  final bool needsConsumeRetry;

  factory CreditVerifyResult.fromJson(Map<String, dynamic> json) {
    return CreditVerifyResult(
      purchase: CreditPurchaseModel.fromJson(
        (json['purchase'] as Map<String, dynamic>? ?? const {}),
      ),
      creditsGranted: (json['credits_granted'] as num?)?.toInt() ?? 0,
      alreadyGranted: json['already_granted'] == true,
      purchasedCreditsBalance:
          (json['purchased_credits_balance'] as num?)?.toInt() ?? 0,
      totalAvailableCredits:
          (json['total_available_credits'] as num?)?.toInt() ?? 0,
      needsConsumeRetry: json['needs_consume_retry'] == true,
    );
  }
}

@immutable
class CreditHistoryItem {
  const CreditHistoryItem({
    required this.id,
    required this.transactionType,
    required this.creditSource,
    required this.amount,
    required this.status,
    required this.reason,
  });

  final String id;
  final String transactionType;
  final String creditSource;
  final int amount;
  final String status;
  final String reason;

  factory CreditHistoryItem.fromJson(Map<String, dynamic> json) {
    return CreditHistoryItem(
      id: (json['id'] ?? '').toString(),
      transactionType: (json['transaction_type'] ?? '').toString(),
      creditSource: (json['credit_source'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      status: (json['status'] ?? '').toString(),
      reason: (json['reason'] ?? '').toString(),
    );
  }
}
