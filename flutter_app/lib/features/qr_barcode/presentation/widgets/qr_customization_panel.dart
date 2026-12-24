import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/presentation/providers/image_tools_providers.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_customization_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_customization_enums.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_generator_provider.dart';
import 'package:techhub_app/features/qr_barcode/presentation/utils/qr_generator_strings.dart';
import 'package:techhub_app/features/qr_barcode/presentation/widgets/qr_business_utility_forms.dart';

/// Efficient live QR preview with optional checkerboard backdrop (for transparent
/// PNG export), proportional quiet zone, eye colors, and live center logo overlay.
class QrPreviewCanvas extends StatelessWidget {
  const QrPreviewCanvas({
    super.key,
    required this.payload,
    required this.customization,
    this.size = 220,
  });

  final String payload;
  final QrCustomizationEntity customization;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.techHubColors;
    final useTransparent = customization.effectiveTransparentBackground;
    final scaleFactor = size / customization.outputDimensionPx;
    final visualPad = (customization.marginPx * scaleFactor).clamp(
      0.0,
      size * 0.22,
    );
    final innerSize = (size - visualPad * 2).clamp(64.0, size);
    final logoSize = innerSize * customization.logoSizeRatio;
    final logoPad = customization.logoBackgroundPadding ? logoSize * 0.16 : 0.0;

    return RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: useTransparent
              ? Colors.transparent
              : customization.backgroundColor,
          borderRadius: AppRadii.card,
          border: Border.all(color: colors.border),
        ),
        child: ClipRRect(
          borderRadius: AppRadii.card,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (useTransparent)
                CustomPaint(
                  size: Size(size, size),
                  painter: _CheckerboardPainter(
                    lightColor: const Color(0xFFF1F5F9),
                    darkColor: const Color(0xFFCBD5E1),
                  ),
                ),
              Padding(
                padding: EdgeInsets.all(visualPad),
                child: QrImageView(
                  data: payload,
                  version: QrVersions.auto,
                  gapless: true,
                  errorCorrectionLevel:
                      customization.effectiveErrorCorrection.qrFlutterLevel,
                  size: innerSize,
                  backgroundColor: useTransparent
                      ? Colors.transparent
                      : customization.backgroundColor,
                  eyeStyle: QrEyeStyle(
                    eyeShape: customization.eyeShape.shape,
                    color: customization.effectiveEyeColor,
                  ),
                  dataModuleStyle: QrDataModuleStyle(
                    dataModuleShape: customization.patternStyle.shape,
                    color: customization.foregroundColor,
                  ),
                  errorStateBuilder: (context, error) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Text(
                        'QR data exceeds capacity at current error correction.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (customization.hasLogo)
                Container(
                  width: logoSize + logoPad * 2,
                  height: logoSize + logoPad * 2,
                  padding: EdgeInsets.all(logoPad),
                  decoration: customization.logoBackgroundPadding
                      ? BoxDecoration(
                          color: useTransparent
                              ? const Color(0xFFFFFFFF)
                              : customization.backgroundColor,
                          borderRadius: BorderRadius.circular(
                            logoPad * 0.8 + 4,
                          ),
                        )
                      : null,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.file(
                      File(customization.logoPath!),
                      width: logoSize,
                      height: logoSize,
                      fit: BoxFit.contain,
                      cacheWidth: 160,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.broken_image_outlined,
                        size: logoSize * 0.7,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckerboardPainter extends CustomPainter {
  const _CheckerboardPainter({
    required this.lightColor,
    required this.darkColor,
  });

  final Color lightColor;
  final Color darkColor;

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 12.0;
    final lightPaint = Paint()..color = lightColor;
    final darkPaint = Paint()..color = darkColor;
    canvas.drawRect(Offset.zero & size, lightPaint);
    for (double y = 0; y < size.height; y += cell) {
      for (double x = 0; x < size.width; x += cell) {
        final isDark = ((x ~/ cell) + (y ~/ cell)).isOdd;
        if (isDark) {
          canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), darkPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CheckerboardPainter oldDelegate) =>
      oldDelegate.lightColor != lightColor ||
      oldDelegate.darkColor != darkColor;
}

/// Collapsible Design Studio panel scoped via Riverpod `.select` so text input
/// edits do not trigger unnecessary customization panel rebuilds.
class QrCustomizationPanel extends ConsumerWidget {
  const QrCustomizationPanel({super.key, required this.strings});

  final QrGeneratorStrings strings;

  static const List<int> _outputSizes = [256, 512, 768, 1024, 1536, 2048];

  Future<void> _pickColor(
    BuildContext context, {
    required Color initialColor,
    required ValueChanged<Color> onPicked,
  }) async {
    final chosen = await showDialog<Color>(
      context: context,
      builder: (_) =>
          _QrColorPickerDialog(initialColor: initialColor, strings: strings),
    );
    if (chosen != null) {
      onPicked(chosen);
    }
  }

  Future<void> _pickLogo(BuildContext context, WidgetRef ref) async {
    try {
      final fileService = ref.read(imageFileServiceProvider);
      final picked = await fileService.pickSingleImage(
        allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
      );
      if (picked != null) {
        ref
            .read(qrGeneratorControllerProvider.notifier)
            .setLogoPath(picked.path);
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Unable to pick logo image: $error')),
        );
    }
  }

  String _basename(String path) {
    final normalized = path.replaceAll('\\', '/');
    final idx = normalized.lastIndexOf('/');
    return idx >= 0 ? normalized.substring(idx + 1) : normalized;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final customization = ref.watch(
      qrGeneratorControllerProvider.select((s) => s.customization),
    );
    final controller = ref.read(qrGeneratorControllerProvider.notifier);

    final contrastText = customization.worstContrastRatio.toStringAsFixed(1);
    final contrastColor = customization.hasLowContrast
        ? theme.colorScheme.error
        : (customization.hasModerateContrast ? colors.warning : colors.success);

    return TechHubCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.studioTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.contrastRatioLabel(contrastText),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: contrastColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: controller.resetDesign,
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: Text(strings.resetDesignAction),
              ),
            ],
          ),
          if (customization.hasLowContrast) ...[
            const SizedBox(height: AppSpacing.xs),
            QrNoticeBanner(
              icon: Icons.warning_amber_rounded,
              message: strings.lowContrastWarning,
              isWarning: true,
            ),
          ] else if (customization.hasModerateContrast) ...[
            const SizedBox(height: AppSpacing.xs),
            QrNoticeBanner(
              icon: Icons.info_outline_rounded,
              message: strings.moderateContrastWarning,
              isWarning: true,
            ),
          ],
          if (customization.isInvertedPalette) ...[
            const SizedBox(height: AppSpacing.xs),
            QrNoticeBanner(
              icon: Icons.invert_colors_rounded,
              message: strings.invertedContrastNote,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Theme(
            data: theme.copyWith(dividerColor: Colors.transparent),
            child: Column(
              children: [
                // 1. Colors & Presets
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  initiallyExpanded: true,
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(
                    strings.colorsSectionTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        strings.presetsLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final preset in QrColorPalettePreset.presets)
                            ChoiceChip(
                              avatar: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: preset.foregroundColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: preset.backgroundColor,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              label: Text(preset.label),
                              selected: customization.matchesPreset(preset),
                              onSelected: (_) =>
                                  controller.applyColorPreset(preset),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _ColorSelectorRow(
                      label: strings.foregroundColorLabel,
                      color: customization.foregroundColor,
                      onTap: () => _pickColor(
                        context,
                        initialColor: customization.foregroundColor,
                        onPicked: controller.setForegroundColor,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _ColorSelectorRow(
                      label: strings.backgroundColorLabel,
                      color: customization.backgroundColor,
                      onTap: () => _pickColor(
                        context,
                        initialColor: customization.backgroundColor,
                        onPicked: controller.setBackgroundColor,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: customization.transparentBackground,
                      onChanged: customization.exportFormat.supportsTransparency
                          ? controller.setTransparentBackground
                          : null,
                      title: Text(
                        strings.transparentBgLabel,
                        style: theme.textTheme.bodyMedium,
                      ),
                      subtitle: customization.exportFormat.supportsTransparency
                          ? null
                          : Text(
                              strings.transparentBgJpegHint,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                    ),
                  ],
                ),

                // 2. Pattern & Eyes
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  leading: const Icon(Icons.grid_view_rounded),
                  title: Text(
                    strings.patternEyesSectionTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        strings.modulePatternLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          for (final style in QrPatternStyle.values)
                            ChoiceChip(
                              label: Text(
                                style == QrPatternStyle.square
                                    ? strings.squareLabel
                                    : strings.circleLabel,
                              ),
                              selected: customization.patternStyle == style,
                              onSelected: (_) =>
                                  controller.setPatternStyle(style),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        strings.eyeShapeLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          for (final shape in QrEyeShapeStyle.values)
                            ChoiceChip(
                              label: Text(
                                shape == QrEyeShapeStyle.square
                                    ? strings.squareLabel
                                    : strings.circleLabel,
                              ),
                              selected: customization.eyeShape == shape,
                              onSelected: (_) => controller.setEyeShape(shape),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: customization.eyeColor != null,
                      onChanged: (enabled) => controller.setEyeColor(
                        enabled ? customization.foregroundColor : null,
                      ),
                      title: Text(
                        strings.separateEyeColorLabel,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    if (customization.eyeColor != null)
                      _ColorSelectorRow(
                        label: strings.eyeColorLabel,
                        color: customization.effectiveEyeColor,
                        onTap: () => _pickColor(
                          context,
                          initialColor: customization.effectiveEyeColor,
                          onPicked: controller.setEyeColor,
                        ),
                      ),
                  ],
                ),

                // 3. Center Logo
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  leading: const Icon(Icons.image_outlined),
                  title: Text(
                    strings.logoSectionTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                  children: [
                    if (!customization.hasLogo)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: () => _pickLogo(context, ref),
                          icon: const Icon(Icons.add_photo_alternate_outlined),
                          label: Text(strings.pickLogoAction),
                        ),
                      )
                    else ...[
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: AppRadii.input,
                            child: Image.file(
                              File(customization.logoPath!),
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                              cacheWidth: 96,
                              errorBuilder: (_, _, _) =>
                                  const Icon(Icons.broken_image_outlined),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              _basename(customization.logoPath!),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          TextButton(
                            onPressed: () => controller.setLogoPath(null),
                            child: Text(strings.removeLogoAction),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              strings.logoSizeLabel,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${(customization.logoSizeRatio * 100).round()}%',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                      Slider(
                        value: customization.logoSizeRatio,
                        min: QrCustomizationEntity.minLogoSizeRatio,
                        max: QrCustomizationEntity.maxLogoSizeRatio,
                        divisions: 7,
                        onChanged: controller.setLogoSizeRatio,
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        value: customization.logoBackgroundPadding,
                        onChanged: controller.setLogoBackgroundPadding,
                        title: Text(
                          strings.logoPaddingLabel,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      QrNoticeBanner(
                        icon: Icons.shield_outlined,
                        message: strings.logoEcAutoRaisedNote,
                      ),
                    ],
                  ],
                ),

                // 4. Output & Export
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  leading: const Icon(Icons.tune_rounded),
                  title: Text(
                    strings.outputSectionTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        strings.errorCorrectionLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final ec in QrErrorCorrectionOption.values)
                            ChoiceChip(
                              label: Text(ec.label),
                              selected:
                                  customization.effectiveErrorCorrection == ec,
                              onSelected:
                                  (customization.hasLogo &&
                                      ec.index <
                                          QrErrorCorrectionOption
                                              .quartile
                                              .index)
                                  ? null
                                  : (_) => controller.setErrorCorrection(ec),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        strings.outputDimensionLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final dim in _outputSizes)
                            ChoiceChip(
                              label: Text('${dim}px'),
                              selected: customization.outputDimensionPx == dim,
                              onSelected: (_) =>
                                  controller.setOutputDimension(dim),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.marginLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${customization.marginPx}px',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                    Slider(
                      value: customization.marginPx.toDouble(),
                      min: QrCustomizationEntity.minMarginPx.toDouble(),
                      max: QrCustomizationEntity.maxMarginPx.toDouble(),
                      divisions: 12,
                      onChanged: (v) => controller.setMargin(v.round()),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        strings.exportFormatLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          for (final fmt in QrExportFormat.values)
                            ChoiceChip(
                              label: Text(fmt.label),
                              selected: customization.exportFormat == fmt,
                              onSelected: (_) =>
                                  controller.setExportFormat(fmt),
                            ),
                        ],
                      ),
                    ),
                    if (!customization.exportFormat.supportsTransparency &&
                        customization.transparentBackground) ...[
                      const SizedBox(height: AppSpacing.xs),
                      QrNoticeBanner(
                        icon: Icons.info_outline_rounded,
                        message: strings.transparentBgJpegHint,
                        isWarning: true,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            strings.customScanDisclaimer,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorSelectorRow extends StatelessWidget {
  const _ColorSelectorRow({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  String _hex(Color c) {
    final rgb = c.toARGB32() & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.input,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          borderRadius: AppRadii.input,
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: colors.border),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            Text(
              _hex(color),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.edit_outlined, size: 16, color: colors.textSecondary),
          ],
        ),
      ),
    );
  }
}

/// Built-in offline color picker dialog with swatches, RGB sliders, and hex input.
class _QrColorPickerDialog extends StatefulWidget {
  const _QrColorPickerDialog({
    required this.initialColor,
    required this.strings,
  });

  final Color initialColor;
  final QrGeneratorStrings strings;

  @override
  State<_QrColorPickerDialog> createState() => _QrColorPickerDialogState();
}

class _QrColorPickerDialogState extends State<_QrColorPickerDialog> {
  static const List<Color> _swatches = [
    Color(0xFF000000),
    Color(0xFF0F172A),
    Color(0xFF1E3A8A),
    Color(0xFF2563EB),
    Color(0xFF065F46),
    Color(0xFF115E59),
    Color(0xFF991B1B),
    Color(0xFF7C2D12),
    Color(0xFF581C87),
    Color(0xFF475569),
    Color(0xFFF8FAFC),
    Color(0xFFFFFFFF),
    Color(0xFFFFFBEB),
    Color(0xFFF0FDFA),
    Color(0xFFEEF2FF),
  ];

  late int _r;
  late int _g;
  late int _b;
  late final TextEditingController _hexController;

  Color get _current => Color.fromARGB(0xFF, _r, _g, _b);

  @override
  void initState() {
    super.initState();
    final argb = widget.initialColor.toARGB32();
    _r = (argb >> 16) & 0xFF;
    _g = (argb >> 8) & 0xFF;
    _b = argb & 0xFF;
    _hexController = TextEditingController(text: _formatHex(_current));
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  String _formatHex(Color c) {
    final rgb = c.toARGB32() & 0x00FFFFFF;
    return rgb.toRadixString(16).padLeft(6, '0').toUpperCase();
  }

  void _syncHex() {
    _hexController.text = _formatHex(_current);
  }

  void _applyColor(Color c) {
    final argb = c.toARGB32();
    setState(() {
      _r = (argb >> 16) & 0xFF;
      _g = (argb >> 8) & 0xFF;
      _b = argb & 0xFF;
      _syncHex();
    });
  }

  void _onHexChanged(String raw) {
    final cleaned = raw.trim().replaceAll('#', '');
    if (cleaned.length != 6) return;
    final parsed = int.tryParse(cleaned, radix: 16);
    if (parsed == null) return;
    setState(() {
      _r = (parsed >> 16) & 0xFF;
      _g = (parsed >> 8) & 0xFF;
      _b = parsed & 0xFF;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.techHubColors;
    return AlertDialog(
      title: Text(widget.strings.pickColorTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: _current,
                borderRadius: AppRadii.input,
                border: Border.all(color: colors.border),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final swatch in _swatches)
                  GestureDetector(
                    onTap: () => _applyColor(swatch),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: swatch,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _current == swatch
                              ? Theme.of(context).colorScheme.primary
                              : colors.border,
                          width: _current == swatch ? 2.5 : 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _hexController,
              decoration: const InputDecoration(
                labelText: 'Hex',
                prefixText: '#',
              ),
              maxLength: 6,
              onChanged: _onHexChanged,
            ),
            _ChannelSlider(
              label: 'R',
              value: _r,
              activeColor: const Color(0xFFDC2626),
              onChanged: (v) {
                setState(() {
                  _r = v;
                  _syncHex();
                });
              },
            ),
            _ChannelSlider(
              label: 'G',
              value: _g,
              activeColor: const Color(0xFF16A34A),
              onChanged: (v) {
                setState(() {
                  _g = v;
                  _syncHex();
                });
              },
            ),
            _ChannelSlider(
              label: 'B',
              value: _b,
              activeColor: const Color(0xFF2563EB),
              onChanged: (v) {
                setState(() {
                  _b = v;
                  _syncHex();
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.strings.cancelAction),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_current),
          child: Text(widget.strings.applyColorAction),
        ),
      ],
    );
  }
}

class _ChannelSlider extends StatelessWidget {
  const _ChannelSlider({
    required this.label,
    required this.value,
    required this.activeColor,
    required this.onChanged,
  });

  final String label;
  final int value;
  final Color activeColor;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 18,
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 255,
            activeColor: activeColor,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        SizedBox(
          width: 30,
          child: Text(
            '$value',
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
      ],
    );
  }
}
