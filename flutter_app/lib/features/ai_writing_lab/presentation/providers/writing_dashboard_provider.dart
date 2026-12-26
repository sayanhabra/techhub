import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/network_providers.dart';

typedef WritingFeatures = ({Map<String, int> costs, Set<String> enabled, Map<String,Map<String,dynamic>> rules,Set<String> premium,int maxInput,String? upgrade,String? packs});
final writingDashboardProvider = FutureProvider.autoDispose<WritingFeatures>((
  ref,
) async {
  final dio = ref.watch(dioProvider);
  final cancel = CancelToken();
  ref.onDispose(() => cancel.cancel());
  final response = await dio.get<Map<String, dynamic>>(
    ApiEndpoints.aiWritingFeatures,
    cancelToken: cancel,
  );
  final tools = response.data?['tools'];
  if (tools is! List) throw const FormatException();
  final data=response.data!;
  final rules=<String,Map<String,dynamic>>{};
  final enabled = <String>{};
  final costs = <String, int>{};
  for (final row in tools) {
    if (row case {
      'id': String id,
      'availability': String status,
      'estimated_credits': int cost,
    } when cost >= 0) {
      rules[id] = Map<String, dynamic>.from(row);
      costs[id] = cost;
      if (status == 'available') enabled.add(id);
    }
  }
  return (costs: costs, enabled: enabled, rules:rules,
      premium:Set<String>.from(data['premium_options'] as List),maxInput:data['max_input_chars'] as int,
      upgrade:data['upgrade_url'] as String?,packs:data['credit_packs_url'] as String?);
});
