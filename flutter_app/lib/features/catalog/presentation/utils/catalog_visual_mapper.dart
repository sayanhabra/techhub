import 'package:flutter/material.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Maps backend `icon_name`, `accent_hex`, and `execution_mode` metadata
/// into Material icons, theme-safe colors, and localized UI badges.
abstract final class CatalogVisualMapper {
  static IconData iconFromName(String iconName) {
    return switch (iconName.trim().toLowerCase()) {
      'picture_as_pdf' || 'pdf' => Icons.picture_as_pdf_rounded,
      'call_merge' || 'merge' || 'merge_type' => Icons.call_merge_rounded,
      'content_cut' || 'split' => Icons.content_cut_rounded,
      'compress' => Icons.compress_rounded,
      'image' || 'photo' => Icons.image_outlined,
      'photo_size_select_large' ||
      'resize' => Icons.photo_size_select_large_rounded,
      'crop' => Icons.crop_rounded,
      'swap_horiz' || 'convert' => Icons.swap_horiz_rounded,
      'qr_code' || 'qr_code_2' || 'qr' => Icons.qr_code_2_rounded,
      'qr_code_scanner' || 'scanner' => Icons.qr_code_scanner_rounded,
      'calculate' || 'calculator' => Icons.calculate_outlined,
      'percent' => Icons.percent_rounded,
      'straighten' || 'unit' => Icons.straighten_rounded,
      'menu_book' || 'guide' || 'restore' => Icons.menu_book_outlined,
      'auto_awesome' || 'ai' => Icons.auto_awesome_outlined,
      'music_note' || 'ringtone' => Icons.music_note_outlined,
      'wallpaper' => Icons.wallpaper_outlined,
      'local_offer' || 'offer' => Icons.local_offer_outlined,
      'apps' => Icons.apps_rounded,
      _ => Icons.build_outlined,
    };
  }

  static Color parseAccentColor(
    String hex, {
    Color fallback = AppColors.primary,
  }) {
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length != 6 && cleaned.length != 8) {
      return fallback;
    }
    final normalized = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
    final parsed = int.tryParse(normalized, radix: 16);
    if (parsed == null) return fallback;
    return Color(parsed);
  }

  static String executionModeLabel(
    ToolExecutionMode mode,
    AppLocalizations l10n,
  ) {
    return switch (mode) {
      ToolExecutionMode.offline => l10n.offlineReady,
      ToolExecutionMode.online => l10n.onlineRequired,
      ToolExecutionMode.hybrid => l10n.hybridMode,
    };
  }
}
