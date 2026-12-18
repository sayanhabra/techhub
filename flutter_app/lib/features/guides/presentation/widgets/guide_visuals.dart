import 'package:flutter/material.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Visual tokens and localized labels for recovery guide platforms.
abstract final class GuideVisuals {
  static String platformLabel(GuidePlatform platform, AppLocalizations l10n) {
    return switch (platform) {
      GuidePlatform.whatsapp => l10n.platformWhatsapp,
      GuidePlatform.instagram => l10n.platformInstagram,
      GuidePlatform.snapchat => l10n.platformSnapchat,
      GuidePlatform.android => l10n.platformAndroid,
    };
  }

  static IconData platformIcon(GuidePlatform platform) {
    return switch (platform) {
      GuidePlatform.whatsapp => Icons.chat_bubble_outline_rounded,
      GuidePlatform.instagram => Icons.photo_camera_outlined,
      GuidePlatform.snapchat => Icons.bolt_outlined,
      GuidePlatform.android => Icons.android_rounded,
    };
  }

  static Color platformColor(GuidePlatform platform) {
    return switch (platform) {
      GuidePlatform.whatsapp => AppColors.success,
      GuidePlatform.instagram => AppColors.primaryLight,
      GuidePlatform.snapchat => AppColors.accent,
      GuidePlatform.android => AppColors.secondary,
    };
  }
}
