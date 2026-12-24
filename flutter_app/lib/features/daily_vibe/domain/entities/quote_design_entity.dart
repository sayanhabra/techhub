import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';

/// Canvas aspect ratios supported by the DailyVibe Status Image Maker.
enum QuoteCanvasFormat {
  story('story', '9:16', 1080, 1920),
  square('square', '1:1', 1080, 1080),
  landscape('landscape', '1.91:1', 1200, 628);

  const QuoteCanvasFormat(
    this.key,
    this.ratioLabel,
    this.widthPx,
    this.heightPx,
  );

  final String key;
  final String ratioLabel;
  final int widthPx;
  final int heightPx;

  double get aspectRatio => widthPx / heightPx;

  static QuoteCanvasFormat fromKey(String? raw) {
    for (final fmt in values) {
      if (fmt.key == raw || fmt.ratioLabel == raw) return fmt;
    }
    return QuoteCanvasFormat.story;
  }
}

enum QuoteBackgroundMode { solid, gradient, pattern, gallery }

enum QuoteBorderStyle { none, thin, doubleLine, rounded }

enum QuoteDecorativeShape { none, quotes, cornerArcs, softOrbs }

enum QuoteExportFormat {
  png('PNG', 'png'),
  jpeg('JPEG', 'jpg');

  const QuoteExportFormat(this.label, this.extension);

  final String label;
  final String extension;
}

/// Curated license-free artistic background presets (procedural colors/gradients).
@immutable
class QuoteBackgroundPreset {
  const QuoteBackgroundPreset({
    required this.id,
    required this.label,
    required this.mode,
    required this.startHex,
    this.endHex,
    required this.textHex,
    this.shape = QuoteDecorativeShape.none,
  });

  final String id;
  final String label;
  final QuoteBackgroundMode mode;
  final String startHex;
  final String? endHex;
  final String textHex;
  final QuoteDecorativeShape shape;

  static const List<QuoteBackgroundPreset> presets = [
    QuoteBackgroundPreset(
      id: 'midnight',
      label: 'Midnight',
      mode: QuoteBackgroundMode.gradient,
      startHex: '#0F172A',
      endHex: '#1E3A8A',
      textHex: '#F8FAFC',
      shape: QuoteDecorativeShape.softOrbs,
    ),
    QuoteBackgroundPreset(
      id: 'sunset',
      label: 'Sunset',
      mode: QuoteBackgroundMode.gradient,
      startHex: '#7C2D12',
      endHex: '#BE185D',
      textHex: '#FFF7ED',
      shape: QuoteDecorativeShape.cornerArcs,
    ),
    QuoteBackgroundPreset(
      id: 'forest',
      label: 'Forest',
      mode: QuoteBackgroundMode.gradient,
      startHex: '#064E3B',
      endHex: '#115E59',
      textHex: '#ECFDF5',
      shape: QuoteDecorativeShape.quotes,
    ),
    QuoteBackgroundPreset(
      id: 'aurora',
      label: 'Aurora',
      mode: QuoteBackgroundMode.pattern,
      startHex: '#1E1B4B',
      endHex: '#312E81',
      textHex: '#EEF2FF',
      shape: QuoteDecorativeShape.softOrbs,
    ),
    QuoteBackgroundPreset(
      id: 'paper',
      label: 'Warm Paper',
      mode: QuoteBackgroundMode.solid,
      startHex: '#FFFBEB',
      textHex: '#1E293B',
      shape: QuoteDecorativeShape.quotes,
    ),
    QuoteBackgroundPreset(
      id: 'slate',
      label: 'Minimal Slate',
      mode: QuoteBackgroundMode.solid,
      startHex: '#111827',
      textHex: '#F9FAFB',
    ),
  ];
}

/// Immutable draft configuration for the DailyVibe status image designer.
///
/// NOTE: Gallery photo paths (`localBackgroundImagePath`) remain strictly local
/// on the device, are never uploaded to the backend, and are never copied into
/// permanent app storage.
@immutable
class QuoteDesign {
  const QuoteDesign({
    required this.id,
    this.quoteId,
    required this.text,
    this.authorName,
    this.backgroundMode = QuoteBackgroundMode.gradient,
    this.backgroundColorHex = '#0F172A',
    this.gradientEndHex = '#1E3A8A',
    this.localBackgroundImagePath,
    this.backgroundScale = 1.0,
    this.backgroundOffsetX = 0.0,
    this.backgroundOffsetY = 0.0,
    this.backgroundScrimOpacity = 0.35,
    this.textColorHex = '#F8FAFC',
    this.fontFamily = 'default',
    this.fontSize = 24.0,
    this.lineHeight = 1.45,
    this.textAlignKey = 'center',
    this.hasTextShadow = false,
    this.textOffsetX = 0.0,
    this.textOffsetY = 0.0,
    this.borderStyle = QuoteBorderStyle.none,
    this.decorativeShape = QuoteDecorativeShape.softOrbs,
    this.showDate = false,
    this.showAuthor = true,
    this.aspectRatioKey = 'story',
    this.showWatermark = true,
    this.exportFormat = QuoteExportFormat.png,
    required this.updatedAt,
  });

  final String id;
  final String? quoteId;
  final String text;
  final String? authorName;
  final QuoteBackgroundMode backgroundMode;
  final String backgroundColorHex;
  final String? gradientEndHex;
  final String? localBackgroundImagePath;
  final double backgroundScale;
  final double backgroundOffsetX;
  final double backgroundOffsetY;
  final double backgroundScrimOpacity;
  final String textColorHex;
  final String fontFamily;
  final double fontSize;
  final double lineHeight;
  final String textAlignKey;
  final bool hasTextShadow;
  final double textOffsetX;
  final double textOffsetY;
  final QuoteBorderStyle borderStyle;
  final QuoteDecorativeShape decorativeShape;
  final bool showDate;
  final bool showAuthor;
  final String aspectRatioKey;
  final bool showWatermark;
  final QuoteExportFormat exportFormat;
  final DateTime updatedAt;

  QuoteCanvasFormat get canvasFormat =>
      QuoteCanvasFormat.fromKey(aspectRatioKey);

  bool get hasVerifiedAuthor =>
      authorName != null && authorName!.trim().isNotEmpty;

  QuoteDesign copyWith({
    String? id,
    String? quoteId,
    String? text,
    String? authorName,
    bool clearAuthor = false,
    QuoteBackgroundMode? backgroundMode,
    String? backgroundColorHex,
    String? gradientEndHex,
    bool clearGradientEnd = false,
    String? localBackgroundImagePath,
    bool clearLocalBackground = false,
    double? backgroundScale,
    double? backgroundOffsetX,
    double? backgroundOffsetY,
    double? backgroundScrimOpacity,
    String? textColorHex,
    String? fontFamily,
    double? fontSize,
    double? lineHeight,
    String? textAlignKey,
    bool? hasTextShadow,
    double? textOffsetX,
    double? textOffsetY,
    QuoteBorderStyle? borderStyle,
    QuoteDecorativeShape? decorativeShape,
    bool? showDate,
    bool? showAuthor,
    String? aspectRatioKey,
    bool? showWatermark,
    QuoteExportFormat? exportFormat,
    DateTime? updatedAt,
  }) {
    return QuoteDesign(
      id: id ?? this.id,
      quoteId: quoteId ?? this.quoteId,
      text: text ?? this.text,
      authorName: clearAuthor ? null : (authorName ?? this.authorName),
      backgroundMode: backgroundMode ?? this.backgroundMode,
      backgroundColorHex: backgroundColorHex ?? this.backgroundColorHex,
      gradientEndHex: clearGradientEnd
          ? null
          : (gradientEndHex ?? this.gradientEndHex),
      localBackgroundImagePath: clearLocalBackground
          ? null
          : (localBackgroundImagePath ?? this.localBackgroundImagePath),
      backgroundScale: (backgroundScale ?? this.backgroundScale).clamp(
        1.0,
        3.0,
      ),
      backgroundOffsetX: (backgroundOffsetX ?? this.backgroundOffsetX).clamp(
        -1.0,
        1.0,
      ),
      backgroundOffsetY: (backgroundOffsetY ?? this.backgroundOffsetY).clamp(
        -1.0,
        1.0,
      ),
      backgroundScrimOpacity:
          (backgroundScrimOpacity ?? this.backgroundScrimOpacity).clamp(
            0.0,
            0.8,
          ),
      textColorHex: textColorHex ?? this.textColorHex,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: (fontSize ?? this.fontSize).clamp(14.0, 48.0),
      lineHeight: (lineHeight ?? this.lineHeight).clamp(1.1, 2.2),
      textAlignKey: textAlignKey ?? this.textAlignKey,
      hasTextShadow: hasTextShadow ?? this.hasTextShadow,
      textOffsetX: (textOffsetX ?? this.textOffsetX).clamp(-0.6, 0.6),
      textOffsetY: (textOffsetY ?? this.textOffsetY).clamp(-0.6, 0.6),
      borderStyle: borderStyle ?? this.borderStyle,
      decorativeShape: decorativeShape ?? this.decorativeShape,
      showDate: showDate ?? this.showDate,
      showAuthor: showAuthor ?? this.showAuthor,
      aspectRatioKey: aspectRatioKey ?? this.aspectRatioKey,
      showWatermark: showWatermark ?? this.showWatermark,
      exportFormat: exportFormat ?? this.exportFormat,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    if (quoteId != null) 'quote_id': quoteId,
    'text': text,
    if (authorName != null) 'author_name': authorName,
    'background_mode': backgroundMode.name,
    'background_color_hex': backgroundColorHex,
    if (gradientEndHex != null) 'gradient_end_hex': gradientEndHex,
    if (localBackgroundImagePath != null)
      'local_background_image_path': localBackgroundImagePath,
    'background_scale': backgroundScale,
    'background_offset_x': backgroundOffsetX,
    'background_offset_y': backgroundOffsetY,
    'background_scrim_opacity': backgroundScrimOpacity,
    'text_color_hex': textColorHex,
    'font_family': fontFamily,
    'font_size': fontSize,
    'line_height': lineHeight,
    'text_align_key': textAlignKey,
    'has_text_shadow': hasTextShadow,
    'text_offset_x': textOffsetX,
    'text_offset_y': textOffsetY,
    'border_style': borderStyle.name,
    'decorative_shape': decorativeShape.name,
    'show_date': showDate,
    'show_author': showAuthor,
    'aspect_ratio_key': aspectRatioKey,
    'show_watermark': showWatermark,
    'export_format': exportFormat.name,
    'updated_at': updatedAt.toUtc().toIso8601String(),
  };

  factory QuoteDesign.fromJson(Map<String, dynamic> json) {
    T enumByName<T extends Enum>(List<T> values, String? raw, T fallback) {
      if (raw == null) return fallback;
      for (final v in values) {
        if (v.name == raw) return v;
      }
      return fallback;
    }

    return QuoteDesign(
      id: json['id'] as String? ?? '',
      quoteId: json['quote_id'] as String?,
      text: json['text'] as String? ?? '',
      authorName: json['author_name'] as String?,
      backgroundMode: enumByName(
        QuoteBackgroundMode.values,
        json['background_mode'] as String?,
        QuoteBackgroundMode.gradient,
      ),
      backgroundColorHex: json['background_color_hex'] as String? ?? '#0F172A',
      gradientEndHex: json['gradient_end_hex'] as String?,
      localBackgroundImagePath: json['local_background_image_path'] as String?,
      backgroundScale: (json['background_scale'] as num?)?.toDouble() ?? 1.0,
      backgroundOffsetX:
          (json['background_offset_x'] as num?)?.toDouble() ?? 0.0,
      backgroundOffsetY:
          (json['background_offset_y'] as num?)?.toDouble() ?? 0.0,
      backgroundScrimOpacity:
          (json['background_scrim_opacity'] as num?)?.toDouble() ?? 0.35,
      textColorHex: json['text_color_hex'] as String? ?? '#F8FAFC',
      fontFamily: json['font_family'] as String? ?? 'default',
      fontSize: (json['font_size'] as num?)?.toDouble() ?? 24.0,
      lineHeight: (json['line_height'] as num?)?.toDouble() ?? 1.45,
      textAlignKey: json['text_align_key'] as String? ?? 'center',
      hasTextShadow: json['has_text_shadow'] as bool? ?? false,
      textOffsetX: (json['text_offset_x'] as num?)?.toDouble() ?? 0.0,
      textOffsetY: (json['text_offset_y'] as num?)?.toDouble() ?? 0.0,
      borderStyle: enumByName(
        QuoteBorderStyle.values,
        json['border_style'] as String?,
        QuoteBorderStyle.none,
      ),
      decorativeShape: enumByName(
        QuoteDecorativeShape.values,
        json['decorative_shape'] as String?,
        QuoteDecorativeShape.softOrbs,
      ),
      showDate: json['show_date'] as bool? ?? false,
      showAuthor: json['show_author'] as bool? ?? true,
      aspectRatioKey: json['aspect_ratio_key'] as String? ?? 'story',
      showWatermark: json['show_watermark'] as bool? ?? true,
      exportFormat: enumByName(
        QuoteExportFormat.values,
        json['export_format'] as String?,
        QuoteExportFormat.png,
      ),
      updatedAt:
          DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

/// Local-first DailyVibe user preferences (MVP disables cloud sync).
@immutable
class QuotePreferences {
  const QuotePreferences({
    this.selectedLanguage = QuoteLanguage.en,
    this.selectedCategories = const [],
    this.dailyNotificationEnabled = false,
    this.notificationHour = 8,
    this.notificationMinute = 0,
    this.quietHoursEnabled = true,
    this.quietStartHour = 22,
    this.quietStartMinute = 0,
    this.quietEndHour = 7,
    this.quietEndMinute = 0,
    this.hasCompletedOnboarding = false,
  });

  final QuoteLanguage selectedLanguage;
  final List<String> selectedCategories;
  final bool dailyNotificationEnabled;
  final int notificationHour;
  final int notificationMinute;
  final bool quietHoursEnabled;
  final int quietStartHour;
  final int quietStartMinute;
  final int quietEndHour;
  final int quietEndMinute;
  final bool hasCompletedOnboarding;

  QuotePreferences copyWith({
    QuoteLanguage? selectedLanguage,
    List<String>? selectedCategories,
    bool? dailyNotificationEnabled,
    int? notificationHour,
    int? notificationMinute,
    bool? quietHoursEnabled,
    int? quietStartHour,
    int? quietStartMinute,
    int? quietEndHour,
    int? quietEndMinute,
    bool? hasCompletedOnboarding,
  }) {
    return QuotePreferences(
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      dailyNotificationEnabled:
          dailyNotificationEnabled ?? this.dailyNotificationEnabled,
      notificationHour: (notificationHour ?? this.notificationHour).clamp(
        0,
        23,
      ),
      notificationMinute: (notificationMinute ?? this.notificationMinute).clamp(
        0,
        59,
      ),
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartHour: (quietStartHour ?? this.quietStartHour).clamp(0, 23),
      quietStartMinute: (quietStartMinute ?? this.quietStartMinute).clamp(
        0,
        59,
      ),
      quietEndHour: (quietEndHour ?? this.quietEndHour).clamp(0, 23),
      quietEndMinute: (quietEndMinute ?? this.quietEndMinute).clamp(0, 59),
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }

  Map<String, dynamic> toJson() => {
    'selected_language': selectedLanguage.code,
    'selected_categories': selectedCategories,
    'daily_notification_enabled': dailyNotificationEnabled,
    'notification_hour': notificationHour,
    'notification_minute': notificationMinute,
    'quiet_hours_enabled': quietHoursEnabled,
    'quiet_start_hour': quietStartHour,
    'quiet_start_minute': quietStartMinute,
    'quiet_end_hour': quietEndHour,
    'quiet_end_minute': quietEndMinute,
    'has_completed_onboarding': hasCompletedOnboarding,
  };

  factory QuotePreferences.fromJson(Map<String, dynamic> json) {
    final rawCats = json['selected_categories'];
    return QuotePreferences(
      selectedLanguage: QuoteLanguage.fromCode(
        json['selected_language'] as String?,
      ),
      selectedCategories: rawCats is List
          ? rawCats.map((e) => e.toString()).toList(growable: false)
          : const [],
      dailyNotificationEnabled:
          json['daily_notification_enabled'] as bool? ?? false,
      notificationHour: (json['notification_hour'] as num?)?.toInt() ?? 8,
      notificationMinute: (json['notification_minute'] as num?)?.toInt() ?? 0,
      quietHoursEnabled: json['quiet_hours_enabled'] as bool? ?? true,
      quietStartHour: (json['quiet_start_hour'] as num?)?.toInt() ?? 22,
      quietStartMinute: (json['quiet_start_minute'] as num?)?.toInt() ?? 0,
      quietEndHour: (json['quiet_end_hour'] as num?)?.toInt() ?? 7,
      quietEndMinute: (json['quiet_end_minute'] as num?)?.toInt() ?? 0,
      hasCompletedOnboarding:
          json['has_completed_onboarding'] as bool? ?? false,
    );
  }
}
