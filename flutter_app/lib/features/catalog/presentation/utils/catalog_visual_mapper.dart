import 'package:flutter/material.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Maps backend `slug`, `icon_name`, `accent_hex`, and `execution_mode` metadata
/// into TechHub+ SVG assets, Material fallback icons, theme-safe colors, and badges.
abstract final class CatalogVisualMapper {
  /// Resolves a category `slug` / `iconName` to a verified [AppIcons] SVG asset,
  /// returning `null` if no dedicated custom icon exists.
  static String? svgAssetForCategory({
    String? slug,
    required String iconName,
    bool filled = false,
  }) {
    final normalizedSlug = slug?.trim().toLowerCase() ?? '';
    switch (normalizedSlug) {
      case 'pdf-tools':
        return filled ? AppIcons.pdfToolsFilled : AppIcons.pdfTools;
      case 'image-tools':
        return filled ? AppIcons.imagesFilled : AppIcons.images;
      case 'qr-barcode':
        return filled ? AppIcons.qrGeneratorFilled : AppIcons.qrGenerator;
      case 'everyday-tools':
        return filled ? AppIcons.gstCalculatorFilled : AppIcons.gstCalculator;
      case 'recovery-assistant':
        return filled ? AppIcons.backupRestoreFilled : AppIcons.backupRestore;
      case 'entertainment':
        return filled ? AppIcons.musicLicensedFilled : AppIcons.musicLicensed;
      case 'offers-recharge':
        return filled ? AppIcons.offersFilled : AppIcons.offers;
      case 'ai-utilities':
        return filled ? AppIcons.aiAssistantFilled : AppIcons.aiAssistant;
    }
    return _svgFromIconName(iconName, filled: filled);
  }

  /// Resolves a category `slug` to a verified [AppIllustrations] SVG asset,
  /// returning `null` if no dedicated illustration exists.
  static String? illustrationForCategory(String? slug) {
    final normalizedSlug = slug?.trim().toLowerCase() ?? '';
    return switch (normalizedSlug) {
      'pdf-tools' => AppIllustrations.featurePdf,
      'image-tools' => AppIllustrations.featureImage,
      'qr-barcode' => AppIllustrations.featureQr,
      'everyday-tools' => AppIllustrations.featureCalculators,
      'recovery-assistant' => AppIllustrations.featureRecovery,
      'entertainment' => AppIllustrations.featureMedia,
      'offers-recharge' => AppIllustrations.featureOffers,
      'ai-utilities' => AppIllustrations.featureAi,
      _ => null,
    };
  }

  /// Resolves a tool `slug` / `iconName` to a verified [AppIcons] SVG asset,
  /// returning `null` if no dedicated custom icon exists.
  static String? svgAssetForTool({
    String? slug,
    required String iconName,
    bool filled = false,
  }) {
    final normalizedSlug = slug?.trim().toLowerCase() ?? '';
    switch (normalizedSlug) {
      // PDF tools
      case 'image-to-pdf':
        return filled ? AppIcons.imageToPdfFilled : AppIcons.imageToPdf;
      case 'pdf-merge':
      case 'merge-pdf':
        return filled ? AppIcons.pdfMergeFilled : AppIcons.pdfMerge;
      case 'pdf-split':
      case 'split-pdf':
        return filled ? AppIcons.pdfSplitFilled : AppIcons.pdfSplit;
      case 'pdf-compress':
      case 'compress-pdf':
        return filled ? AppIcons.pdfCompressFilled : AppIcons.pdfCompress;
      case 'pdf-to-image':
        return filled ? AppIcons.pdfToImageFilled : AppIcons.pdfToImage;
      case 'document-scanner':
        return filled
            ? AppIcons.documentScannerFilled
            : AppIcons.documentScanner;
      case 'document-converter':
        return filled
            ? AppIcons.documentConverterFilled
            : AppIcons.documentConverter;

      // Image tools
      case 'image-compress':
      case 'compress-image':
        return filled
            ? AppIcons.imageCompressorFilled
            : AppIcons.imageCompressor;
      case 'image-resizer':
      case 'resize-image':
        return filled ? AppIcons.imageResizerFilled : AppIcons.imageResizer;
      case 'image-crop':
      case 'crop-image':
        return filled ? AppIcons.imageCropFilled : AppIcons.imageCrop;
      case 'image-converter':
      case 'convert-image':
        return filled ? AppIcons.imageConverterFilled : AppIcons.imageConverter;
      case 'background-remover':
        return filled
            ? AppIcons.backgroundRemoverFilled
            : AppIcons.backgroundRemover;
      case 'passport-photo':
        return filled ? AppIcons.passportPhotoFilled : AppIcons.passportPhoto;
      case 'image-editor':
        return filled ? AppIcons.imageEditorFilled : AppIcons.imageEditor;
      case 'image-enhancer':
        return filled ? AppIcons.imageEnhancerFilled : AppIcons.imageEnhancer;

      // QR & Barcode tools
      case 'qr-generator':
        return filled ? AppIcons.qrGeneratorFilled : AppIcons.qrGenerator;
      case 'qr-scanner':
        return filled ? AppIcons.qrScannerFilled : AppIcons.qrScanner;
      case 'upi-qr-generator':
        return filled ? AppIcons.upiQrFilled : AppIcons.upiQr;
      case 'wifi-qr-generator':
        return filled ? AppIcons.wifiQrFilled : AppIcons.wifiQr;
      case 'barcode-generator':
        return filled
            ? AppIcons.barcodeGeneratorFilled
            : AppIcons.barcodeGenerator;
      case 'barcode-scanner':
        return filled ? AppIcons.barcodeScannerFilled : AppIcons.barcodeScanner;

      // Calculators & Productivity
      case 'gst-calculator':
        return filled ? AppIcons.gstCalculatorFilled : AppIcons.gstCalculator;
      case 'percentage-calculator':
        return filled
            ? AppIcons.percentageCalculatorFilled
            : AppIcons.percentageCalculator;
      case 'emi-calculator':
        return filled ? AppIcons.emiCalculatorFilled : AppIcons.emiCalculator;
      case 'age-calculator':
        return filled ? AppIcons.ageCalculatorFilled : AppIcons.ageCalculator;
      case 'bmi-calculator':
        return filled ? AppIcons.bmiCalculatorFilled : AppIcons.bmiCalculator;
      case 'unit-converter':
        return filled ? AppIcons.unitConverterFilled : AppIcons.unitConverter;
      case 'date-calculator':
      case 'date-difference':
        return filled ? AppIcons.dateCalculatorFilled : AppIcons.dateCalculator;
      case 'digital-notes':
        return filled ? AppIcons.digitalNotesFilled : AppIcons.digitalNotes;
      case 'todo-list':
        return filled ? AppIcons.todoListFilled : AppIcons.todoList;
      case 'reminder':
        return filled ? AppIcons.reminderFilled : AppIcons.reminder;
      case 'password-generator':
        return filled
            ? AppIcons.passwordGeneratorFilled
            : AppIcons.passwordGenerator;
      case 'text-utilities':
        return filled ? AppIcons.textUtilitiesFilled : AppIcons.textUtilities;
      case 'file-manager':
        return filled ? AppIcons.fileManagerFilled : AppIcons.fileManager;
      case 'clipboard-tools':
        return filled ? AppIcons.clipboardToolsFilled : AppIcons.clipboardTools;

      // AI tools
      case 'ai-assistant':
        return filled ? AppIcons.aiAssistantFilled : AppIcons.aiAssistant;
      case 'ai-summarizer':
        return filled ? AppIcons.aiSummarizerFilled : AppIcons.aiSummarizer;
      case 'ai-writing':
      case 'ai-grammar':
      case 'ai-email-writer':
        return filled ? AppIcons.aiWritingFilled : AppIcons.aiWriting;
      case 'ai-translation':
      case 'ai-translate':
        return filled ? AppIcons.aiTranslationFilled : AppIcons.aiTranslation;
      case 'ai-image-tools':
        return filled ? AppIcons.aiImageToolsFilled : AppIcons.aiImageTools;
      case 'ai-document-assistant':
        return filled
            ? AppIcons.aiDocumentAssistantFilled
            : AppIcons.aiDocumentAssistant;

      // Recovery
      case 'whatsapp-recovery':
        return filled
            ? AppIcons.whatsappRecoveryFilled
            : AppIcons.whatsappRecovery;
      case 'google-drive-recovery':
        return filled
            ? AppIcons.googleDriveRecoveryFilled
            : AppIcons.googleDriveRecovery;
      case 'photo-recovery':
        return filled ? AppIcons.photoRecoveryFilled : AppIcons.photoRecovery;
      case 'file-recovery':
        return filled ? AppIcons.fileRecoveryFilled : AppIcons.fileRecovery;
      case 'account-recovery':
        return filled
            ? AppIcons.accountRecoveryFilled
            : AppIcons.accountRecovery;
      case 'backup-restore':
        return filled ? AppIcons.backupRestoreFilled : AppIcons.backupRestore;
    }
    return _svgFromIconName(iconName, filled: filled);
  }

  static String? _svgFromIconName(String iconName, {bool filled = false}) {
    return switch (iconName.trim().toLowerCase()) {
      'picture_as_pdf' ||
      'pdf' => filled ? AppIcons.pdfToolsFilled : AppIcons.pdfTools,
      'call_merge' ||
      'merge' ||
      'merge_type' => filled ? AppIcons.pdfMergeFilled : AppIcons.pdfMerge,
      'content_cut' ||
      'split' => filled ? AppIcons.pdfSplitFilled : AppIcons.pdfSplit,
      'compress' =>
        filled ? AppIcons.imageCompressorFilled : AppIcons.imageCompressor,
      'image' || 'photo' => filled ? AppIcons.imagesFilled : AppIcons.images,
      'photo_size_select_large' ||
      'resize' => filled ? AppIcons.imageResizerFilled : AppIcons.imageResizer,
      'crop' => filled ? AppIcons.imageCropFilled : AppIcons.imageCrop,
      'swap_horiz' || 'convert' =>
        filled ? AppIcons.imageConverterFilled : AppIcons.imageConverter,
      'qr_code' ||
      'qr_code_2' ||
      'qr' => filled ? AppIcons.qrGeneratorFilled : AppIcons.qrGenerator,
      'qr_code_scanner' ||
      'scanner' => filled ? AppIcons.qrScannerFilled : AppIcons.qrScanner,
      'calculate' || 'calculator' =>
        filled ? AppIcons.gstCalculatorFilled : AppIcons.gstCalculator,
      'percent' =>
        filled
            ? AppIcons.percentageCalculatorFilled
            : AppIcons.percentageCalculator,
      'straighten' ||
      'unit' => filled ? AppIcons.unitConverterFilled : AppIcons.unitConverter,
      'menu_book' || 'guide' || 'restore' =>
        filled ? AppIcons.backupRestoreFilled : AppIcons.backupRestore,
      'auto_awesome' ||
      'ai' => filled ? AppIcons.aiAssistantFilled : AppIcons.aiAssistant,
      'music_note' || 'ringtone' =>
        filled ? AppIcons.musicLicensedFilled : AppIcons.musicLicensed,
      'wallpaper' => filled ? AppIcons.wallpapersFilled : AppIcons.wallpapers,
      'local_offer' ||
      'offer' => filled ? AppIcons.offersFilled : AppIcons.offers,
      _ => null,
    };
  }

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
