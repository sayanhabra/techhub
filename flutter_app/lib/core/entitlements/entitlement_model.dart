import 'package:flutter/foundation.dart';

/// Server-authoritative access level returned by `GET /api/v1/account/entitlements`.
enum AccessLevel {
  free,
  premium,
  internalTester;

  static AccessLevel fromApi(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'internal_tester' => AccessLevel.internalTester,
      'premium' => AccessLevel.premium,
      _ => AccessLevel.free,
    };
  }
}

/// Centralized immutable entitlement state.
///
/// SECURITY RULE: Never construct `internalTester` or `premium` from local build
/// flags (`INTERNAL_TESTING=true`), package names, or debug mode.
@immutable
class EntitlementModel {
  const EntitlementModel({
    required this.accessLevel,
    required this.isInternalTester,
    required this.premiumEnabled,
    required this.adsEnabled,
    required this.subscriptionRequired,
    required this.localPremiumUnlimited,
    required this.canAccessPremiumTools,
    required this.canAccessPremiumTemplates,
    required this.canAccessPremiumExport,
    required this.canAccessPremiumHistory,
    required this.canUseAdvancedAiTools,
    required this.aiCreditBalance,
    required this.aiCreditLimit,
    this.dailyAiRequestLimit,
    this.testerExpiresAt,
  });

  /// Fail-closed default used while loading, offline, signed out, or on error.
  static const EntitlementModel freeFallback = EntitlementModel(
    accessLevel: AccessLevel.free,
    isInternalTester: false,
    premiumEnabled: false,
    adsEnabled: true,
    subscriptionRequired: true,
    localPremiumUnlimited: false,
    canAccessPremiumTools: false,
    canAccessPremiumTemplates: false,
    canAccessPremiumExport: false,
    canAccessPremiumHistory: false,
    canUseAdvancedAiTools: false,
    aiCreditBalance: 0,
    aiCreditLimit: 0,
  );

  final AccessLevel accessLevel;
  final bool isInternalTester;
  final bool premiumEnabled;
  final bool adsEnabled;
  final bool subscriptionRequired;
  final bool localPremiumUnlimited;
  final bool canAccessPremiumTools;
  final bool canAccessPremiumTemplates;
  final bool canAccessPremiumExport;
  final bool canAccessPremiumHistory;
  final bool canUseAdvancedAiTools;
  final int aiCreditBalance;
  final int aiCreditLimit;
  final int? dailyAiRequestLimit;
  final DateTime? testerExpiresAt;

  bool get shouldShowAds => adsEnabled && !isInternalTester;
  bool get shouldShowPaywalls => subscriptionRequired && !premiumEnabled;

  factory EntitlementModel.fromJson(Map<String, dynamic> json) {
    final level = AccessLevel.fromApi(json['access_level'] as String?);
    final isTester =
        level == AccessLevel.internalTester &&
        json['is_internal_tester'] == true;
    final premium = json['premium_enabled'] == true;
    final rawExpiry = json['tester_expires_at'] as String?;

    return EntitlementModel(
      accessLevel: level,
      isInternalTester: isTester,
      premiumEnabled: premium,
      adsEnabled: json['ads_enabled'] != false && !isTester,
      subscriptionRequired: json['subscription_required'] != false && !premium,
      localPremiumUnlimited: json['local_premium_unlimited'] == true,
      canAccessPremiumTools: json['can_access_premium_tools'] == true,
      canAccessPremiumTemplates: json['can_access_premium_templates'] == true,
      canAccessPremiumExport: json['can_access_premium_export'] == true,
      canAccessPremiumHistory: json['can_access_premium_history'] == true,
      canUseAdvancedAiTools: json['can_use_advanced_ai_tools'] == true,
      aiCreditBalance: (json['ai_credit_balance'] as num?)?.toInt() ?? 0,
      aiCreditLimit: (json['ai_credit_limit'] as num?)?.toInt() ?? 0,
      dailyAiRequestLimit: (json['daily_ai_request_limit'] as num?)?.toInt(),
      testerExpiresAt: rawExpiry == null ? null : DateTime.tryParse(rawExpiry),
    );
  }
}
