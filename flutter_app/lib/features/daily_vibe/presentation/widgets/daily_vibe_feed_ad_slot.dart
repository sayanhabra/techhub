import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/advertising/presentation/widgets/techhub_native_ad.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_entitlement_provider.dart';

/// Non-intrusive, feed-only native ad slot gated by existing `ads_enabled`
/// remote flag, UMP consent, and server entitlement (suppressed automatically
/// for Premium users and Internal Testers).
///
/// Never rendered inside the Quote Designer, export flow, or share controls.
/// No production ad unit IDs are included.
class DailyVibeFeedAdSlot extends ConsumerWidget {
  const DailyVibeFeedAdSlot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entitlement = ref.watch(dailyVibeEntitlementProvider);
    if (!entitlement.shouldShowFeedAds) {
      return const SizedBox.shrink();
    }

    return const TechHubNativeAd();
  }
}
