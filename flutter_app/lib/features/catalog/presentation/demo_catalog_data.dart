import 'package:flutter/material.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Phase 3 local presentation identifiers for demo categories.
enum DemoToolCategoryId {
  pdf,
  image,
  qr,
  everyday,
  guides,
  ai,
}

/// Presentation-only category model for the Phase 3 UI shell.
///
/// Replaced by API-backed catalog models in Phase 6.
@immutable
class DemoCategory {
  const DemoCategory({
    required this.id,
    required this.icon,
    required this.accentColor,
    required this.toolCount,
  });

  final DemoToolCategoryId id;
  final IconData icon;
  final Color accentColor;
  final int toolCount;

  String localizedTitle(AppLocalizations l10n) {
    return switch (id) {
      DemoToolCategoryId.pdf => l10n.catPdf,
      DemoToolCategoryId.image => l10n.catImage,
      DemoToolCategoryId.qr => l10n.catQr,
      DemoToolCategoryId.everyday => l10n.catEveryday,
      DemoToolCategoryId.guides => l10n.catGuides,
      DemoToolCategoryId.ai => l10n.catAi,
    };
  }
}

/// Presentation-only tool model for the Phase 3 UI shell.
///
/// Replaced by API-backed catalog models and local execution handlers in Phases 6-7.
@immutable
class DemoTool {
  const DemoTool({
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.categoryId,
    required this.icon,
    this.isOfflineCapable = true,
    this.isPopular = false,
    this.isRecentlyAdded = false,
    this.isPremium = false,
  });

  final String slug;
  final String title;
  final String subtitle;
  final DemoToolCategoryId categoryId;
  final IconData icon;
  final bool isOfflineCapable;
  final bool isPopular;
  final bool isRecentlyAdded;
  final bool isPremium;
}

/// Static Phase 3 presentation fixtures strictly separated from backend API data.
abstract final class DemoCatalogData {
  static const List<DemoCategory> categories = [
    DemoCategory(
      id: DemoToolCategoryId.pdf,
      icon: Icons.picture_as_pdf_rounded,
      accentColor: AppColors.primary,
      toolCount: 3,
    ),
    DemoCategory(
      id: DemoToolCategoryId.image,
      icon: Icons.image_outlined,
      accentColor: AppColors.secondary,
      toolCount: 2,
    ),
    DemoCategory(
      id: DemoToolCategoryId.qr,
      icon: Icons.qr_code_2_rounded,
      accentColor: AppColors.primaryLight,
      toolCount: 2,
    ),
    DemoCategory(
      id: DemoToolCategoryId.everyday,
      icon: Icons.calculate_outlined,
      accentColor: AppColors.accent,
      toolCount: 2,
    ),
    DemoCategory(
      id: DemoToolCategoryId.guides,
      icon: Icons.menu_book_outlined,
      accentColor: AppColors.success,
      toolCount: 1,
    ),
    DemoCategory(
      id: DemoToolCategoryId.ai,
      icon: Icons.auto_awesome_outlined,
      accentColor: Color(0xFF7C3AED),
      toolCount: 1,
    ),
  ];

  static const List<DemoTool> tools = [
    DemoTool(
      slug: 'merge-pdf',
      title: 'Merge PDF',
      subtitle: 'Combine multiple PDF documents into one clean file on-device.',
      categoryId: DemoToolCategoryId.pdf,
      icon: Icons.call_merge_rounded,
      isOfflineCapable: true,
      isPopular: true,
    ),
    DemoTool(
      slug: 'compress-pdf',
      title: 'Compress PDF',
      subtitle: 'Reduce PDF size for fast sharing without uploading documents.',
      categoryId: DemoToolCategoryId.pdf,
      icon: Icons.compress_rounded,
      isOfflineCapable: true,
      isPopular: true,
    ),
    DemoTool(
      slug: 'image-to-pdf',
      title: 'Image to PDF',
      subtitle: 'Convert photos and scanned receipts into a crisp PDF.',
      categoryId: DemoToolCategoryId.pdf,
      icon: Icons.picture_as_pdf_outlined,
      isOfflineCapable: true,
      isRecentlyAdded: true,
    ),
    DemoTool(
      slug: 'image-compressor',
      title: 'Image Compressor',
      subtitle: 'Shrink JPG, PNG, and WebP photos while preserving clarity.',
      categoryId: DemoToolCategoryId.image,
      icon: Icons.photo_size_select_large_rounded,
      isOfflineCapable: true,
      isPopular: true,
    ),
    DemoTool(
      slug: 'image-converter',
      title: 'Format Converter',
      subtitle: 'Convert between JPG, PNG, and WebP formats locally.',
      categoryId: DemoToolCategoryId.image,
      icon: Icons.swap_horiz_rounded,
      isOfflineCapable: true,
      isRecentlyAdded: true,
    ),
    DemoTool(
      slug: 'qr-generator',
      title: 'QR Code Generator',
      subtitle: 'Create Wi-Fi, UPI, URL, contact, and text QR codes offline.',
      categoryId: DemoToolCategoryId.qr,
      icon: Icons.qr_code_rounded,
      isOfflineCapable: true,
      isPopular: true,
    ),
    DemoTool(
      slug: 'qr-scanner',
      title: 'QR & Barcode Scanner',
      subtitle: 'Scan product barcodes and QR links with camera preview.',
      categoryId: DemoToolCategoryId.qr,
      icon: Icons.qr_code_scanner_rounded,
      isOfflineCapable: true,
      isRecentlyAdded: true,
    ),
    DemoTool(
      slug: 'gst-calculator',
      title: 'GST & Tax Calculator',
      subtitle: 'Instant inclusive and exclusive GST breakdowns offline.',
      categoryId: DemoToolCategoryId.everyday,
      icon: Icons.percent_rounded,
      isOfflineCapable: true,
      isPopular: true,
    ),
    DemoTool(
      slug: 'unit-converter',
      title: 'Unit Converter',
      subtitle: 'Convert length, weight, storage, temperature, and area.',
      categoryId: DemoToolCategoryId.everyday,
      icon: Icons.straighten_rounded,
      isOfflineCapable: true,
    ),
    DemoTool(
      slug: 'whatsapp-backup-guide',
      title: 'WhatsApp Backup Guide',
      subtitle: 'Step-by-step official restore guide respecting Android storage.',
      categoryId: DemoToolCategoryId.guides,
      icon: Icons.restore_page_outlined,
      isOfflineCapable: false,
      isRecentlyAdded: true,
    ),
    DemoTool(
      slug: 'ai-summarizer',
      title: 'AI Text Summarizer',
      subtitle: 'Concise summaries powered by backend AI credits when online.',
      categoryId: DemoToolCategoryId.ai,
      icon: Icons.auto_awesome_rounded,
      isOfflineCapable: false,
      isRecentlyAdded: true,
      isPremium: true,
    ),
  ];

  static DemoTool? findBySlug(String slug) {
    for (final tool in tools) {
      if (tool.slug == slug) return tool;
    }
    return null;
  }

  static DemoCategory categoryById(DemoToolCategoryId id) {
    return categories.firstWhere((c) => c.id == id);
  }
}
