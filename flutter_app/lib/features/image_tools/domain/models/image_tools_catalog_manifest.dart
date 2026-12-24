import 'package:flutter/foundation.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Availability status reported for an Image Tools catalog entry.
enum ImageToolAvailability {
  available('Available offline'),
  modelUnavailable('Model unavailable');

  const ImageToolAvailability(this.label);

  final String label;

  bool get isReady => this == ImageToolAvailability.available;
}

/// Configurable access classification metadata prepared for future product configuration.
///
/// NOTE: Does NOT enforce artificial restrictions, subscriptions, or payment
/// flows during Phase 11.9.
enum ImageToolAccessTier {
  free('Free'),
  configurablePro('Configurable');

  const ImageToolAccessTier(this.label);

  final String label;
}

/// Feature capability tags for future monetization/config mapping.
enum ImageToolFeatureKey {
  basicImageTools,
  batchProcessing,
  advancedImageEditing,
  backgroundRemoval,
  passportPhotoSheet,
}

/// Canonical metadata entry for one Phase 11 Image Tool.
@immutable
class ImageToolCatalogEntry {
  const ImageToolCatalogEntry({
    required this.slug,
    required this.displayName,
    required this.description,
    required this.iconAsset,
    required this.categorySlug,
    required this.availability,
    required this.accessTier,
    required this.featureKeys,
  });

  final String slug;
  final String displayName;
  final String description;
  final String iconAsset;
  final String categorySlug;
  final ImageToolAvailability availability;
  final ImageToolAccessTier accessTier;
  final Set<ImageToolFeatureKey> featureKeys;

  String get route => AppRoutes.toolDetailPath(slug);
}

/// Single source of truth describing all 7 Phase 11 Image Tools.
abstract final class ImageToolsCatalogManifest {
  static const String categorySlug = 'image-tools';

  static const List<ImageToolCatalogEntry> all = [
    ImageToolCatalogEntry(
      slug: 'image-compress',
      displayName: 'Image Compressor',
      description:
          'Reduce image file size offline with presets, quality tuning, optional downscaling, and batch support.',
      iconAsset: AppIcons.imageCompressor,
      categorySlug: categorySlug,
      availability: ImageToolAvailability.available,
      accessTier: ImageToolAccessTier.free,
      featureKeys: {
        ImageToolFeatureKey.basicImageTools,
        ImageToolFeatureKey.batchProcessing,
      },
    ),
    ImageToolCatalogEntry(
      slug: 'image-resizer',
      displayName: 'Image Resizer',
      description:
          'Resize single or batch images by exact pixels, percentage, or common reference presets.',
      iconAsset: AppIcons.imageResizer,
      categorySlug: categorySlug,
      availability: ImageToolAvailability.available,
      accessTier: ImageToolAccessTier.free,
      featureKeys: {
        ImageToolFeatureKey.basicImageTools,
        ImageToolFeatureKey.batchProcessing,
      },
    ),
    ImageToolCatalogEntry(
      slug: 'image-converter',
      displayName: 'Image Converter',
      description:
          'Convert between JPEG, PNG, WebP, and BMP offline with transparent background handling and retry.',
      iconAsset: AppIcons.imageConverter,
      categorySlug: categorySlug,
      availability: ImageToolAvailability.available,
      accessTier: ImageToolAccessTier.free,
      featureKeys: {
        ImageToolFeatureKey.basicImageTools,
        ImageToolFeatureKey.batchProcessing,
      },
    ),
    ImageToolCatalogEntry(
      slug: 'image-crop',
      displayName: 'Image Crop & Rotate',
      description:
          'Interactive offline cropping, aspect ratio presets, 90° rotation, and horizontal/vertical flipping.',
      iconAsset: AppIcons.imageCrop,
      categorySlug: categorySlug,
      availability: ImageToolAvailability.available,
      accessTier: ImageToolAccessTier.free,
      featureKeys: {ImageToolFeatureKey.basicImageTools},
    ),
    ImageToolCatalogEntry(
      slug: 'background-remover',
      displayName: 'AI Background Remover',
      description:
          'On-device background removal architecture (currently disabled until a verified model is bundled).',
      iconAsset: AppIcons.backgroundRemover,
      categorySlug: categorySlug,
      availability: ImageToolAvailability.modelUnavailable,
      accessTier: ImageToolAccessTier.configurablePro,
      featureKeys: {ImageToolFeatureKey.backgroundRemoval},
    ),
    ImageToolCatalogEntry(
      slug: 'image-editor',
      displayName: 'Image Editor',
      description:
          'Non-destructive adjustments, preset filters, blur, sharpen, vignette, crop, undo/redo, and full-res export.',
      iconAsset: AppIcons.imageEditor,
      categorySlug: categorySlug,
      availability: ImageToolAvailability.available,
      accessTier: ImageToolAccessTier.configurablePro,
      featureKeys: {
        ImageToolFeatureKey.basicImageTools,
        ImageToolFeatureKey.advancedImageEditing,
      },
    ),
    ImageToolCatalogEntry(
      slug: 'passport-photo',
      displayName: 'Passport Size Photo Maker',
      description:
          'Offline passport photo cropping, DPI pixel calculation, and printable multi-copy sheets.',
      iconAsset: AppIcons.passportPhoto,
      categorySlug: categorySlug,
      availability: ImageToolAvailability.available,
      accessTier: ImageToolAccessTier.configurablePro,
      featureKeys: {
        ImageToolFeatureKey.basicImageTools,
        ImageToolFeatureKey.passportPhotoSheet,
      },
    ),
  ];

  static List<ImageToolCatalogEntry> get availableTools =>
      List.unmodifiable(all.where((e) => e.availability.isReady));

  static ImageToolCatalogEntry? bySlug(String slug) {
    final normalized = slug.trim().toLowerCase();
    for (final entry in all) {
      if (entry.slug == normalized) return entry;
    }
    return null;
  }
}
