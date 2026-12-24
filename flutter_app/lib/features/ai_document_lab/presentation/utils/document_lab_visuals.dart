import 'package:flutter/material.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Pure mapper resolving AI Document Lab localization keys, icons, and accents
/// through the existing TechHub+ design system and [AppLocalizations].
abstract final class DocumentLabVisuals {
  static String resolveText(AppLocalizations l10n, String key) {
    return switch (key) {
      // Categories
      'aiDocLabCatPdfTitle' => l10n.aiDocLabCatPdfTitle,
      'aiDocLabCatPdfDesc' => l10n.aiDocLabCatPdfDesc,
      'aiDocLabCatCareerTitle' => l10n.aiDocLabCatCareerTitle,
      'aiDocLabCatCareerDesc' => l10n.aiDocLabCatCareerDesc,
      'aiDocLabCatStudyTitle' => l10n.aiDocLabCatStudyTitle,
      'aiDocLabCatStudyDesc' => l10n.aiDocLabCatStudyDesc,
      'aiDocLabCatBusinessTitle' => l10n.aiDocLabCatBusinessTitle,
      'aiDocLabCatBusinessDesc' => l10n.aiDocLabCatBusinessDesc,
      // 15 tools
      'aiDocLabToolPdfSummaryTitle' => l10n.aiDocLabToolPdfSummaryTitle,
      'aiDocLabToolPdfSummaryDesc' => l10n.aiDocLabToolPdfSummaryDesc,
      'aiDocLabToolChatPdfTitle' => l10n.aiDocLabToolChatPdfTitle,
      'aiDocLabToolChatPdfDesc' => l10n.aiDocLabToolChatPdfDesc,
      'aiDocLabToolKeyPointsTitle' => l10n.aiDocLabToolKeyPointsTitle,
      'aiDocLabToolKeyPointsDesc' => l10n.aiDocLabToolKeyPointsDesc,
      'aiDocLabToolResumeBuilderTitle' => l10n.aiDocLabToolResumeBuilderTitle,
      'aiDocLabToolResumeBuilderDesc' => l10n.aiDocLabToolResumeBuilderDesc,
      'aiDocLabToolResumeAnalyzerTitle' => l10n.aiDocLabToolResumeAnalyzerTitle,
      'aiDocLabToolResumeAnalyzerDesc' => l10n.aiDocLabToolResumeAnalyzerDesc,
      'aiDocLabToolJobMatcherTitle' => l10n.aiDocLabToolJobMatcherTitle,
      'aiDocLabToolJobMatcherDesc' => l10n.aiDocLabToolJobMatcherDesc,
      'aiDocLabToolCoverLetterTitle' => l10n.aiDocLabToolCoverLetterTitle,
      'aiDocLabToolCoverLetterDesc' => l10n.aiDocLabToolCoverLetterDesc,
      'aiDocLabToolNotesGenTitle' => l10n.aiDocLabToolNotesGenTitle,
      'aiDocLabToolNotesGenDesc' => l10n.aiDocLabToolNotesGenDesc,
      'aiDocLabToolQuizTitle' => l10n.aiDocLabToolQuizTitle,
      'aiDocLabToolQuizDesc' => l10n.aiDocLabToolQuizDesc,
      'aiDocLabToolFlashcardsTitle' => l10n.aiDocLabToolFlashcardsTitle,
      'aiDocLabToolFlashcardsDesc' => l10n.aiDocLabToolFlashcardsDesc,
      'aiDocLabToolAssignmentTitle' => l10n.aiDocLabToolAssignmentTitle,
      'aiDocLabToolAssignmentDesc' => l10n.aiDocLabToolAssignmentDesc,
      'aiDocLabToolTranslatorTitle' => l10n.aiDocLabToolTranslatorTitle,
      'aiDocLabToolTranslatorDesc' => l10n.aiDocLabToolTranslatorDesc,
      'aiDocLabToolMeetingSummaryTitle' => l10n.aiDocLabToolMeetingSummaryTitle,
      'aiDocLabToolMeetingSummaryDesc' => l10n.aiDocLabToolMeetingSummaryDesc,
      'aiDocLabToolSimplifierTitle' => l10n.aiDocLabToolSimplifierTitle,
      'aiDocLabToolSimplifierDesc' => l10n.aiDocLabToolSimplifierDesc,
      'aiDocLabToolInvoiceTitle' => l10n.aiDocLabToolInvoiceTitle,
      'aiDocLabToolInvoiceDesc' => l10n.aiDocLabToolInvoiceDesc,
      _ => key,
    };
  }

  /// Resolves an existing bundled TechHub+ SVG asset when available.
  static String? svgAssetForIcon(String iconName) {
    return switch (iconName) {
      'ai_document_assistant' => AppIcons.aiDocumentAssistant,
      'ai_summarizer' => AppIcons.aiSummarizer,
      'ai_writing' => AppIcons.aiWriting,
      'ai_translation' => AppIcons.aiTranslation,
      'ai_assistant' => AppIcons.aiAssistant,
      'ai_image_tools' => AppIcons.aiImageTools,
      _ => null,
    };
  }

  /// Material icon fallback matching each tool and category.
  static IconData iconForName(String iconName) {
    return switch (iconName) {
      'ai_document_assistant' => Icons.auto_awesome_outlined,
      'ai_summarizer' => Icons.summarize_outlined,
      'ai_writing' => Icons.edit_note_rounded,
      'ai_translation' => Icons.translate_rounded,
      'ai_assistant' => Icons.psychology_outlined,
      'checklist' => Icons.checklist_rounded,
      'work_outline' => Icons.work_outline_rounded,
      'badge_outlined' => Icons.badge_outlined,
      'analytics_outlined' => Icons.analytics_outlined,
      'compare_arrows' => Icons.compare_arrows_rounded,
      'school_outlined' => Icons.school_outlined,
      'edit_note' => Icons.note_alt_outlined,
      'quiz_outlined' => Icons.quiz_outlined,
      'style_outlined' => Icons.style_outlined,
      'business_center_outlined' => Icons.business_center_outlined,
      'groups_outlined' => Icons.groups_outlined,
      'auto_fix_high_outlined' => Icons.auto_fix_high_outlined,
      'receipt_long_outlined' => Icons.receipt_long_outlined,
      _ => Icons.description_outlined,
    };
  }

  static Color parseAccent(String hex, {Color fallback = AppColors.primary}) {
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length != 6 && cleaned.length != 8) return fallback;
    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return fallback;
    return Color(cleaned.length == 6 ? (0xFF000000 | value) : value);
  }
}
