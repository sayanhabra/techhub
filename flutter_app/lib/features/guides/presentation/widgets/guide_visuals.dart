import 'package:flutter/material.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Visual tokens and localized labels for recovery guide platforms and difficulty.
abstract final class GuideVisuals {
  static String platformLabel(GuidePlatform platform, AppLocalizations l10n) {
    return switch (platform) {
      GuidePlatform.whatsapp => l10n.platformWhatsapp,
      GuidePlatform.googleDrive => 'Google Drive',
      GuidePlatform.photos => 'Photos',
      GuidePlatform.instagram => l10n.platformInstagram,
      GuidePlatform.snapchat => l10n.platformSnapchat,
      GuidePlatform.android => l10n.platformAndroid,
      GuidePlatform.account => 'Account',
      GuidePlatform.files => 'Files',
      GuidePlatform.backup => 'Backup',
      GuidePlatform.privacy => 'Privacy',
    };
  }

  /// Resolves a [GuidePlatform] to a verified [AppIcons] SVG asset, returning
  /// `null` where no dedicated custom icon exists (e.g. Android robot/social).
  static String? platformSvgAsset(
    GuidePlatform platform, {
    bool filled = false,
  }) {
    return switch (platform) {
      GuidePlatform.whatsapp =>
        filled ? AppIcons.whatsappRecoveryFilled : AppIcons.whatsappRecovery,
      GuidePlatform.googleDrive =>
        filled
            ? AppIcons.googleDriveRecoveryFilled
            : AppIcons.googleDriveRecovery,
      GuidePlatform.photos =>
        filled ? AppIcons.photoRecoveryFilled : AppIcons.photoRecovery,
      GuidePlatform.files =>
        filled ? AppIcons.fileRecoveryFilled : AppIcons.fileRecovery,
      GuidePlatform.account =>
        filled ? AppIcons.accountRecoveryFilled : AppIcons.accountRecovery,
      GuidePlatform.backup =>
        filled ? AppIcons.backupRestoreFilled : AppIcons.backupRestore,
      GuidePlatform.privacy =>
        filled ? AppIcons.privacyFilled : AppIcons.privacy,
      GuidePlatform.instagram ||
      GuidePlatform.snapchat ||
      GuidePlatform.android => null,
    };
  }

  /// Resolves a seeded or dynamic guide category slug to a verified [AppIcons]
  /// SVG asset for FilterChips and category cards.
  static String? categorySvgAsset(String slug, {bool filled = false}) {
    return switch (slug.trim().toLowerCase()) {
      'whatsapp-recovery' =>
        filled ? AppIcons.whatsappRecoveryFilled : AppIcons.whatsappRecovery,
      'google-drive-recovery' =>
        filled
            ? AppIcons.googleDriveRecoveryFilled
            : AppIcons.googleDriveRecovery,
      'photos-gallery-recovery' =>
        filled ? AppIcons.photoRecoveryFilled : AppIcons.photoRecovery,
      'android-data-recovery' =>
        filled ? AppIcons.fileRecoveryFilled : AppIcons.fileRecovery,
      'account-recovery' =>
        filled ? AppIcons.accountRecoveryFilled : AppIcons.accountRecovery,
      'file-management' =>
        filled ? AppIcons.fileManagerFilled : AppIcons.fileManager,
      'device-backup' =>
        filled ? AppIcons.backupRestoreFilled : AppIcons.backupRestore,
      'privacy-security' => filled ? AppIcons.privacyFilled : AppIcons.privacy,
      _ => null,
    };
  }

  static String? platformIllustration(GuidePlatform platform) {
    return switch (platform) {
      GuidePlatform.whatsapp => AppIllustrations.whatsappRecovery,
      GuidePlatform.googleDrive => AppIllustrations.googleDriveRecovery,
      GuidePlatform.photos => AppIllustrations.photoRecovery,
      GuidePlatform.files => AppIllustrations.fileRecovery,
      GuidePlatform.account => AppIllustrations.accountRecovery,
      GuidePlatform.backup => AppIllustrations.backupRestore,
      _ => AppIllustrations.featureRecovery,
    };
  }

  static IconData platformIcon(GuidePlatform platform) {
    return switch (platform) {
      GuidePlatform.whatsapp => Icons.chat_bubble_outline_rounded,
      GuidePlatform.googleDrive => Icons.add_to_drive_rounded,
      GuidePlatform.photos => Icons.photo_library_outlined,
      GuidePlatform.instagram => Icons.photo_camera_outlined,
      GuidePlatform.snapchat => Icons.bolt_outlined,
      GuidePlatform.android => Icons.android_rounded,
      GuidePlatform.account => Icons.manage_accounts_outlined,
      GuidePlatform.files => Icons.folder_open_rounded,
      GuidePlatform.backup => Icons.backup_outlined,
      GuidePlatform.privacy => Icons.shield_outlined,
    };
  }

  static Color platformColor(GuidePlatform platform) {
    return switch (platform) {
      GuidePlatform.whatsapp => AppColors.success,
      GuidePlatform.googleDrive => AppColors.primaryLight,
      GuidePlatform.photos => AppColors.secondary,
      GuidePlatform.instagram => AppColors.primaryLight,
      GuidePlatform.snapchat => AppColors.accent,
      GuidePlatform.android => AppColors.secondary,
      GuidePlatform.account => AppColors.primary,
      GuidePlatform.files => AppColors.secondary,
      GuidePlatform.backup => AppColors.primaryLight,
      GuidePlatform.privacy => AppColors.error,
    };
  }

  static String difficultyLabel(
    GuideDifficulty difficulty,
    AppLocalizations l10n,
  ) {
    return switch (difficulty) {
      GuideDifficulty.beginner => l10n.guideDifficultyBeginner,
      GuideDifficulty.intermediate => l10n.guideDifficultyIntermediate,
      GuideDifficulty.advanced => l10n.guideDifficultyAdvanced,
    };
  }

  static String languageDisplayName(String code, AppLocalizations l10n) {
    return switch (code.trim().toLowerCase()) {
      'bn' => l10n.bengali,
      'hi' => l10n.hindi,
      'en' => l10n.english,
      _ => code.toUpperCase(),
    };
  }
}
