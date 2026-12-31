import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';

@immutable
class RewardPolicyModel {
  const RewardPolicyModel({
    required this.enabled,
    required this.rewardCreditAmount,
    required this.dailyLimit,
    required this.dailyCreditCap,
    required this.usedToday,
    required this.remainingToday,
  });

  factory RewardPolicyModel.fromJson(Map<String, dynamic> json) {
    return RewardPolicyModel(
      enabled: json['enabled'] as bool? ?? false,
      rewardCreditAmount: (json['reward_credit_amount'] as num?)?.toInt() ?? 0,
      dailyLimit: (json['daily_limit'] as num?)?.toInt() ?? 0,
      dailyCreditCap: (json['daily_credit_cap'] as num?)?.toInt() ?? 0,
      usedToday: (json['used_today'] as num?)?.toInt() ?? 0,
      remainingToday: (json['remaining_today'] as num?)?.toInt() ?? 0,
    );
  }

  final bool enabled;
  final int rewardCreditAmount;
  final int dailyLimit;
  final int dailyCreditCap;
  final int usedToday;
  final int remainingToday;
}

@immutable
class RewardAttemptModel {
  const RewardAttemptModel({
    required this.id,
    required this.rewardType,
    required this.expectedCreditAmount,
    required this.status,
  });

  factory RewardAttemptModel.fromJson(Map<String, dynamic> json) {
    return RewardAttemptModel(
      id: json['id'] as String? ?? '',
      rewardType: json['reward_type'] as String? ?? 'bonus_credits',
      expectedCreditAmount:
          (json['expected_credit_amount'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'pending',
    );
  }

  final String id;
  final String rewardType;
  final int expectedCreditAmount;
  final String status;
}

/// Server-authoritative rewarded ad API repository.
///
/// SECURITY: The client never grants credits. It only creates a server-bound
/// attempt ID (attached to AdMob SSV `customData`) and polls attempt status
/// until the backend confirms ECDSA-verified settlement into `bonus_credits`.
class RewardedAdRepository {
  const RewardedAdRepository(this._dio);

  final Dio _dio;

  Future<RewardPolicyModel> fetchPolicy({CancelToken? cancelToken}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.adsRewardPolicy,
      cancelToken: cancelToken,
    );
    final data = res.data;
    if (data == null) {
      throw const FormatException('Empty reward policy response');
    }
    return RewardPolicyModel.fromJson(data);
  }

  Future<RewardAttemptModel> createAttempt({CancelToken? cancelToken}) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.adsRewardAttempts,
      cancelToken: cancelToken,
    );
    final data = res.data;
    if (data == null) {
      throw const FormatException('Empty reward attempt response');
    }
    return RewardAttemptModel.fromJson(data);
  }

  Future<RewardAttemptModel> fetchAttemptStatus(
    String attemptId, {
    CancelToken? cancelToken,
  }) async {
    final path = ApiEndpoints.adsRewardStatus.replaceFirst(
      '{attempt_id}',
      Uri.encodeComponent(attemptId),
    );
    final res = await _dio.get<Map<String, dynamic>>(
      path,
      cancelToken: cancelToken,
    );
    final data = res.data;
    if (data == null) {
      throw const FormatException('Empty reward status response');
    }
    return RewardAttemptModel.fromJson(data);
  }
}
