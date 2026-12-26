import 'package:flutter/material.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/entities/vision_tool.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Complete 20-tool localized placeholder catalog for AI Vision Studio.
///
/// Every tool defaults to [VisionAvailability.comingSoon] until the server
/// feature registry reports it as `available`.
List<VisionTool> visionCatalog(
  AppLocalizations l10n, {
  Map<String, int> serverCredits = const {},
  Set<String> enabledToolIds = const {},
}) {
  VisionTool build({
    required String id,
    required VisionCategory category,
    required VisionCapability capability,
    required IconData icon,
    required String title,
    required String description,
    required int defaultCredits,
    bool featured = false,
  }) {
    return VisionTool(
      id: id,
      category: category,
      capability: capability,
      icon: icon,
      title: title,
      description: description,
      estimatedCredits: defaultCredits == 0
          ? 0
          : (serverCredits[id] ?? defaultCredits),
      featured: featured,
      availability: enabledToolIds.contains(id)
          ? VisionAvailability.available
          : VisionAvailability.comingSoon,
    );
  }

  return [
    // 1. Image Intelligence (4)
    build(
      id: 'scene_explainer',
      category: VisionCategory.imageIntelligence,
      capability: VisionCapability.analysis,
      icon: Icons.visibility_outlined,
      title: l10n.visionToolSceneTitle,
      description: l10n.visionToolSceneDesc,
      defaultCredits: 2,
      featured: true,
    ),
    build(
      id: 'object_detector',
      category: VisionCategory.imageIntelligence,
      capability: VisionCapability.analysis,
      icon: Icons.center_focus_strong_outlined,
      title: l10n.visionToolObjectTitle,
      description: l10n.visionToolObjectDesc,
      defaultCredits: 2,
    ),
    build(
      id: 'color_palette_extractor',
      category: VisionCategory.imageIntelligence,
      capability: VisionCapability.analysis,
      icon: Icons.palette_outlined,
      title: l10n.visionToolPaletteTitle,
      description: l10n.visionToolPaletteDesc,
      defaultCredits: 0,
    ),
    build(
      id: 'quality_inspector',
      category: VisionCategory.imageIntelligence,
      capability: VisionCapability.analysis,
      icon: Icons.high_quality_outlined,
      title: l10n.visionToolQualityTitle,
      description: l10n.visionToolQualityDesc,
      defaultCredits: 1,
    ),
    // 2. OCR & Text Intelligence (4)
    build(
      id: 'smart_ocr',
      category: VisionCategory.ocrText,
      capability: VisionCapability.ocr,
      icon: Icons.document_scanner_outlined,
      title: l10n.visionToolOcrTitle,
      description: l10n.visionToolOcrDesc,
      defaultCredits: 2,
      featured: true,
    ),
    build(
      id: 'handwriting_reader',
      category: VisionCategory.ocrText,
      capability: VisionCapability.ocr,
      icon: Icons.draw_outlined,
      title: l10n.visionToolHandwritingTitle,
      description: l10n.visionToolHandwritingDesc,
      defaultCredits: 2,
    ),
    build(
      id: 'receipt_scanner',
      category: VisionCategory.ocrText,
      capability: VisionCapability.ocr,
      icon: Icons.receipt_long_outlined,
      title: l10n.visionToolReceiptTitle,
      description: l10n.visionToolReceiptDesc,
      defaultCredits: 2,
    ),
    build(
      id: 'table_extractor',
      category: VisionCategory.ocrText,
      capability: VisionCapability.ocr,
      icon: Icons.table_chart_outlined,
      title: l10n.visionToolTableTitle,
      description: l10n.visionToolTableDesc,
      defaultCredits: 3,
    ),
    // 3. Business & E-commerce (4)
    build(
      id: 'product_photo_enhancer',
      category: VisionCategory.businessEcommerce,
      capability: VisionCapability.transformation,
      icon: Icons.auto_fix_high_outlined,
      title: l10n.visionToolProductEnhanceTitle,
      description: l10n.visionToolProductEnhanceDesc,
      defaultCredits: 0,
      featured: true,
    ),
    build(
      id: 'product_listing_vision',
      category: VisionCategory.businessEcommerce,
      capability: VisionCapability.analysis,
      icon: Icons.storefront_outlined,
      title: l10n.visionToolProductListingTitle,
      description: l10n.visionToolProductListingDesc,
      defaultCredits: 2,
    ),
    build(
      id: 'background_remover',
      category: VisionCategory.businessEcommerce,
      capability: VisionCapability.transformation,
      icon: Icons.layers_clear_outlined,
      title: l10n.visionToolBgRemoveTitle,
      description: l10n.visionToolBgRemoveDesc,
      defaultCredits: 0,
    ),
    build(
      id: 'brand_asset_checker',
      category: VisionCategory.businessEcommerce,
      capability: VisionCapability.analysis,
      icon: Icons.verified_outlined,
      title: l10n.visionToolBrandCheckTitle,
      description: l10n.visionToolBrandCheckDesc,
      defaultCredits: 2,
    ),
    // 4. AI Photo Studio (4)
    build(
      id: 'portrait_retoucher',
      category: VisionCategory.aiPhotoStudio,
      capability: VisionCapability.editing,
      icon: Icons.face_retouching_natural_outlined,
      title: l10n.visionToolPortraitTitle,
      description: l10n.visionToolPortraitDesc,
      defaultCredits: 3,
    ),
    build(
      id: 'lighting_fixer',
      category: VisionCategory.aiPhotoStudio,
      capability: VisionCapability.editing,
      icon: Icons.wb_sunny_outlined,
      title: l10n.visionToolLightingTitle,
      description: l10n.visionToolLightingDesc,
      defaultCredits: 0,
    ),
    build(
      id: 'style_transfer',
      category: VisionCategory.aiPhotoStudio,
      capability: VisionCapability.generation,
      icon: Icons.brush_outlined,
      title: l10n.visionToolStyleTitle,
      description: l10n.visionToolStyleDesc,
      defaultCredits: 4,
    ),
    build(
      id: 'image_upscaler',
      category: VisionCategory.aiPhotoStudio,
      capability: VisionCapability.transformation,
      icon: Icons.photo_size_select_large_outlined,
      title: l10n.visionToolUpscaleTitle,
      description: l10n.visionToolUpscaleDesc,
      defaultCredits: 3,
    ),
    // 5. Creative & Accessibility (4)
    build(
      id: 'alt_text_generator',
      category: VisionCategory.creativeAccessibility,
      capability: VisionCapability.analysis,
      icon: Icons.accessibility_new_outlined,
      title: l10n.visionToolAltTextTitle,
      description: l10n.visionToolAltTextDesc,
      defaultCredits: 1,
      featured: true,
    ),
    build(
      id: 'image_caption_studio',
      category: VisionCategory.creativeAccessibility,
      capability: VisionCapability.analysis,
      icon: Icons.subtitles_outlined,
      title: l10n.visionToolCaptionTitle,
      description: l10n.visionToolCaptionDesc,
      defaultCredits: 1,
    ),
    build(
      id: 'social_crop_advisor',
      category: VisionCategory.creativeAccessibility,
      capability: VisionCapability.analysis,
      icon: Icons.crop_outlined,
      title: l10n.visionToolCropAdvisorTitle,
      description: l10n.visionToolCropAdvisorDesc,
      defaultCredits: 0,
    ),
    build(
      id: 'visual_translator',
      category: VisionCategory.creativeAccessibility,
      capability: VisionCapability.ocr,
      icon: Icons.translate_outlined,
      title: l10n.visionToolTranslatorTitle,
      description: l10n.visionToolTranslatorDesc,
      defaultCredits: 2,
    ),
  ];
}

String visionCategoryLabel(AppLocalizations l10n, VisionCategory category) {
  return switch (category) {
    VisionCategory.imageIntelligence => l10n.visionCatIntelligence,
    VisionCategory.ocrText => l10n.visionCatOcr,
    VisionCategory.businessEcommerce => l10n.visionCatBusiness,
    VisionCategory.aiPhotoStudio => l10n.visionCatPhotoStudio,
    VisionCategory.creativeAccessibility => l10n.visionCatCreative,
  };
}

IconData visionCategoryIcon(VisionCategory category) {
  return switch (category) {
    VisionCategory.imageIntelligence => Icons.visibility_outlined,
    VisionCategory.ocrText => Icons.document_scanner_outlined,
    VisionCategory.businessEcommerce => Icons.storefront_outlined,
    VisionCategory.aiPhotoStudio => Icons.auto_awesome_outlined,
    VisionCategory.creativeAccessibility => Icons.accessibility_new_outlined,
  };
}
