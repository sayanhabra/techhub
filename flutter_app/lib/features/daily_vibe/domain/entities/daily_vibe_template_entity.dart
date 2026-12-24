import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';

/// Template taxonomy categories for DailyVibe status image packs.
enum DailyVibeTemplateCategory {
  minimal('minimal', 'Minimal'),
  motivational('motivational', 'Motivational'),
  warm('warm', 'Warm & Love'),
  dark('dark', 'Dark Studio'),
  classic('classic', 'Classic Serif'),
  nature('nature', 'Calm Nature');

  const DailyVibeTemplateCategory(this.key, this.label);

  final String key;
  final String label;
}

/// Asset origin descriptor for local procedural/bundled or verified remote assets.
enum TemplateAssetSource { procedural, bundledLocal, licensedRemote }

/// Reusable background asset metadata with explicit license tracking.
@immutable
class BackgroundAsset {
  const BackgroundAsset({
    required this.id,
    required this.source,
    required this.reference,
    required this.licenseName,
    required this.isPremium,
    this.secondaryHex,
  });

  final String id;
  final TemplateAssetSource source;
  final String reference;
  final String licenseName;
  final bool isPremium;
  final String? secondaryHex;
}

/// Reusable typography asset metadata (all current fonts are SIL-OFL-1.1).
@immutable
class FontAsset {
  const FontAsset({
    required this.id,
    required this.displayName,
    required this.supportedLanguages,
    required this.licenseName,
    required this.isPremium,
  });

  final String id;
  final String displayName;
  final List<QuoteLanguage> supportedLanguages;
  final String licenseName;
  final bool isPremium;

  static const List<FontAsset> catalog = [
    FontAsset(
      id: 'default',
      displayName: 'Inter',
      supportedLanguages: [QuoteLanguage.en],
      licenseName: 'SIL-OFL-1.1',
      isPremium: false,
    ),
    FontAsset(
      id: 'lora',
      displayName: 'Lora',
      supportedLanguages: [QuoteLanguage.en],
      licenseName: 'SIL-OFL-1.1',
      isPremium: false,
    ),
    FontAsset(
      id: 'poppins',
      displayName: 'Poppins',
      supportedLanguages: [QuoteLanguage.en],
      licenseName: 'SIL-OFL-1.1',
      isPremium: true,
    ),
    FontAsset(
      id: 'playfair',
      displayName: 'Playfair Display',
      supportedLanguages: [QuoteLanguage.en],
      licenseName: 'SIL-OFL-1.1',
      isPremium: true,
    ),
    FontAsset(
      id: 'bn_sans',
      displayName: 'Noto Sans Bengali',
      supportedLanguages: [QuoteLanguage.bn],
      licenseName: 'SIL-OFL-1.1',
      isPremium: false,
    ),
    FontAsset(
      id: 'bn_serif',
      displayName: 'Noto Serif Bengali',
      supportedLanguages: [QuoteLanguage.bn],
      licenseName: 'SIL-OFL-1.1',
      isPremium: true,
    ),
    FontAsset(
      id: 'hi_sans',
      displayName: 'Noto Sans Devanagari',
      supportedLanguages: [QuoteLanguage.hi],
      licenseName: 'SIL-OFL-1.1',
      isPremium: false,
    ),
    FontAsset(
      id: 'hi_serif',
      displayName: 'Noto Serif Devanagari',
      supportedLanguages: [QuoteLanguage.hi],
      licenseName: 'SIL-OFL-1.1',
      isPremium: true,
    ),
  ];
}

/// Entitlement snapshot computed strictly from existing backend `isPremium`
/// status and remote `FeatureFlag` configuration. Zero hardcoded prices.
@immutable
class DailyVibePremiumEntitlement {
  const DailyVibePremiumEntitlement({
    required this.isPremiumUser,
    required this.subscriptionFlowReady,
    required this.adsFlagEnabled,
    required this.dailyVibeFlagEnabled,
  });

  final bool isPremiumUser;
  final bool subscriptionFlowReady;
  final bool adsFlagEnabled;
  final bool dailyVibeFlagEnabled;

  // Individual capability gates
  bool get canUsePremiumBackgroundPacks => isPremiumUser;
  bool get canUseExclusiveTypography => isPremiumUser;
  bool get canUseAdvancedDecor => isPremiumUser;
  bool get canUsePremiumLayouts => isPremiumUser;
  bool get canRemoveWatermark => isPremiumUser;
  bool get canUseBonusAiAllowance => isPremiumUser;
  bool get shouldShowFeedAds => adsFlagEnabled && !isPremiumUser;
}

/// Reusable DailyVibe template item with license and compatibility metadata.
@immutable
class TemplateItem {
  const TemplateItem({
    required this.id,
    required this.packId,
    required this.title,
    required this.category,
    required this.supportedLanguages,
    required this.aspectRatio,
    required this.isPremium,
    required this.backgroundAsset,
    required this.fontId,
    required this.textColorHex,
    this.backgroundMode = QuoteBackgroundMode.gradient,
    this.borderStyle = QuoteBorderStyle.none,
    this.decorativeShape = QuoteDecorativeShape.none,
    required this.previewSubtitle,
    required this.licenseMetadata,
  });

  final String id;
  final String packId;
  final String title;
  final DailyVibeTemplateCategory category;
  final List<QuoteLanguage> supportedLanguages;
  final QuoteCanvasFormat aspectRatio;
  final bool isPremium;
  final BackgroundAsset backgroundAsset;
  final String fontId;
  final String textColorHex;
  final QuoteBackgroundMode backgroundMode;
  final QuoteBorderStyle borderStyle;
  final QuoteDecorativeShape decorativeShape;
  final String previewSubtitle;
  final String licenseMetadata;

  QuoteDesign applyToDesign(QuoteDesign base) {
    return base.copyWith(
      backgroundMode: backgroundMode,
      backgroundColorHex: backgroundAsset.reference,
      gradientEndHex: backgroundAsset.secondaryHex,
      clearGradientEnd: backgroundAsset.secondaryHex == null,
      clearLocalBackground: true,
      textColorHex: textColorHex,
      fontFamily: fontId,
      borderStyle: borderStyle,
      decorativeShape: decorativeShape,
      aspectRatioKey: aspectRatio.key,
    );
  }
}

/// Grouped pack of original, license-documented DailyVibe templates.
@immutable
class TemplatePack {
  const TemplatePack({
    required this.id,
    required this.title,
    required this.description,
    required this.isPremium,
    required this.licenseSummary,
    required this.items,
  });

  final String id;
  final String title;
  final String description;
  final bool isPremium;
  final String licenseSummary;
  final List<TemplateItem> items;

  /// Original procedural template packs (zero third-party stock downloads).
  static const List<TemplatePack> bundledPacks = [
    TemplatePack(
      id: 'essentials_free',
      title: 'Essentials',
      description: 'Clean everyday layouts for English, Bengali, and Hindi.',
      isPremium: false,
      licenseSummary: 'TechHub+ Original Procedural Assets + SIL-OFL-1.1 Fonts',
      items: [
        TemplateItem(
          id: 'tpl_midnight_story',
          packId: 'essentials_free',
          title: 'Midnight Reflection',
          category: DailyVibeTemplateCategory.dark,
          supportedLanguages: QuoteLanguage.values,
          aspectRatio: QuoteCanvasFormat.story,
          isPremium: false,
          backgroundAsset: BackgroundAsset(
            id: 'bg_midnight',
            source: TemplateAssetSource.procedural,
            reference: '#0F172A',
            secondaryHex: '#1E3A8A',
            licenseName: 'TechHub+ Original',
            isPremium: false,
          ),
          fontId: 'default',
          textColorHex: '#F8FAFC',
          backgroundMode: QuoteBackgroundMode.gradient,
          decorativeShape: QuoteDecorativeShape.softOrbs,
          previewSubtitle: 'Story • 9:16',
          licenseMetadata: 'Procedural gradient • SIL-OFL-1.1',
        ),
        TemplateItem(
          id: 'tpl_warm_paper',
          packId: 'essentials_free',
          title: 'Warm Paper',
          category: DailyVibeTemplateCategory.minimal,
          supportedLanguages: QuoteLanguage.values,
          aspectRatio: QuoteCanvasFormat.square,
          isPremium: false,
          backgroundAsset: BackgroundAsset(
            id: 'bg_paper',
            source: TemplateAssetSource.procedural,
            reference: '#FFFBEB',
            licenseName: 'TechHub+ Original',
            isPremium: false,
          ),
          fontId: 'lora',
          textColorHex: '#1E293B',
          backgroundMode: QuoteBackgroundMode.solid,
          borderStyle: QuoteBorderStyle.thin,
          decorativeShape: QuoteDecorativeShape.quotes,
          previewSubtitle: 'Square • 1:1',
          licenseMetadata: 'Procedural solid • SIL-OFL-1.1',
        ),
        TemplateItem(
          id: 'tpl_forest_calm',
          packId: 'essentials_free',
          title: 'Calm Forest',
          category: DailyVibeTemplateCategory.nature,
          supportedLanguages: QuoteLanguage.values,
          aspectRatio: QuoteCanvasFormat.landscape,
          isPremium: false,
          backgroundAsset: BackgroundAsset(
            id: 'bg_forest',
            source: TemplateAssetSource.procedural,
            reference: '#064E3B',
            secondaryHex: '#115E59',
            licenseName: 'TechHub+ Original',
            isPremium: false,
          ),
          fontId: 'default',
          textColorHex: '#ECFDF5',
          backgroundMode: QuoteBackgroundMode.gradient,
          decorativeShape: QuoteDecorativeShape.cornerArcs,
          previewSubtitle: 'Landscape • 1.91:1',
          licenseMetadata: 'Procedural gradient • SIL-OFL-1.1',
        ),
      ],
    ),
    TemplatePack(
      id: 'editorial_premium',
      title: 'Editorial Studio',
      description: 'Double-framed serif compositions and rich dusk palettes.',
      isPremium: true,
      licenseSummary: 'TechHub+ Original Procedural Assets + SIL-OFL-1.1 Fonts',
      items: [
        TemplateItem(
          id: 'tpl_sunset_editorial',
          packId: 'editorial_premium',
          title: 'Crimson Dusk',
          category: DailyVibeTemplateCategory.warm,
          supportedLanguages: QuoteLanguage.values,
          aspectRatio: QuoteCanvasFormat.story,
          isPremium: true,
          backgroundAsset: BackgroundAsset(
            id: 'bg_crimson_dusk',
            source: TemplateAssetSource.procedural,
            reference: '#7C2D12',
            secondaryHex: '#BE185D',
            licenseName: 'TechHub+ Original',
            isPremium: true,
          ),
          fontId: 'playfair',
          textColorHex: '#FFF7ED',
          backgroundMode: QuoteBackgroundMode.gradient,
          borderStyle: QuoteBorderStyle.doubleLine,
          decorativeShape: QuoteDecorativeShape.cornerArcs,
          previewSubtitle: 'Story • 9:16 • Premium',
          licenseMetadata: 'Procedural gradient • SIL-OFL-1.1',
        ),
        TemplateItem(
          id: 'tpl_aurora_pattern',
          packId: 'editorial_premium',
          title: 'Aurora Dot Grid',
          category: DailyVibeTemplateCategory.motivational,
          supportedLanguages: QuoteLanguage.values,
          aspectRatio: QuoteCanvasFormat.square,
          isPremium: true,
          backgroundAsset: BackgroundAsset(
            id: 'bg_aurora_dots',
            source: TemplateAssetSource.procedural,
            reference: '#1E1B4B',
            secondaryHex: '#4C1D95',
            licenseName: 'TechHub+ Original',
            isPremium: true,
          ),
          fontId: 'poppins',
          textColorHex: '#EEF2FF',
          backgroundMode: QuoteBackgroundMode.pattern,
          borderStyle: QuoteBorderStyle.rounded,
          decorativeShape: QuoteDecorativeShape.softOrbs,
          previewSubtitle: 'Square • 1:1 • Premium',
          licenseMetadata: 'Procedural pattern • SIL-OFL-1.1',
        ),
      ],
    ),
  ];
}
