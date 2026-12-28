import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Maps typed [ToolValidationCode] failures into localized user-facing messages.
abstract final class ToolValidationMessageMapper {
  static String resolve(ToolValidationCode code, AppLocalizations l10n) {
    return switch (code) {
      ToolValidationCode.emptyInput => l10n.validationInvalidAmount,
      ToolValidationCode.invalidAmount => l10n.validationInvalidAmount,
      ToolValidationCode.invalidTaxRate => l10n.validationInvalidTaxRate,
      ToolValidationCode.invalidUpiId => l10n.validationInvalidUpiId,
      ToolValidationCode.invalidPayeeName => l10n.validationInvalidPayeeName,
      ToolValidationCode.invalidTransactionNote => l10n.validationInvalidNote,
      ToolValidationCode.invalidTransactionRef =>
        l10n.validationInvalidTransactionRef,
      ToolValidationCode.invalidWifiSsid => l10n.validationInvalidWifiSsid,
      ToolValidationCode.missingWifiPassword =>
        l10n.validationMissingWifiPassword,
      ToolValidationCode.weakWifiPassword => l10n.validationWeakWifiPassword,
      ToolValidationCode.invalidNoteInput => l10n.validationInvalidNoteInput,
      ToolValidationCode.missingFile => l10n.validationMissingFile,
      ToolValidationCode.invalidFileType => l10n.validationInvalidFileType,
      ToolValidationCode.fileTooLarge => l10n.validationFileTooLarge,
      ToolValidationCode.invalidQuality => l10n.validationGenericExecutionError,
      ToolValidationCode.invalidDimensions => l10n.validationInvalidDimensions,
      ToolValidationCode.invalidTargetSize => l10n.validationInvalidTargetSize,
      ToolValidationCode.unreadableImage => l10n.validationUnreadableImage,
      ToolValidationCode.backendOnlyTool ||
      ToolValidationCode.unsupportedTool ||
      ToolValidationCode.executionFailed =>
        l10n.validationGenericExecutionError,
    };
  }
}

/// Curated high-contrast foreground/background color pairs for reliable QR scanning.
@immutable
class QrColorSchemeOption {
  const QrColorSchemeOption({
    required this.id,
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String id;
  final String label;
  final Color foreground;
  final Color background;

  static const QrColorSchemeOption classic = QrColorSchemeOption(
    id: 'classic',
    label: 'Classic Ink',
    foreground: Color(0xFF000000),
    background: Color(0xFFFFFFFF),
  );

  static const QrColorSchemeOption brandBlue = QrColorSchemeOption(
    id: 'brand',
    label: 'TechHub Navy',
    foreground: AppColors.primary,
    background: Color(0xFFFFFFFF),
  );

  static const QrColorSchemeOption deepTeal = QrColorSchemeOption(
    id: 'teal',
    label: 'Deep Teal',
    foreground: Color(0xFF0F766E),
    background: Color(0xFFF8FAFC),
  );

  static const QrColorSchemeOption slateDark = QrColorSchemeOption(
    id: 'slate',
    label: 'Slate',
    foreground: Color(0xFF0F172A),
    background: Color(0xFFF1F5F9),
  );

  static const List<QrColorSchemeOption> presets = [
    classic,
    brandBlue,
    deepTeal,
    slateDark,
  ];
}

/// Shared QR visual & export configuration supported by UPI and Wi-Fi QR tools.
@immutable
class QrRenderConfig {
  const QrRenderConfig({
    this.errorCorrectLevel = QrErrorCorrectLevel.M,
    this.exportDimensionPx = 512,
    this.marginPx = 16,
    this.colorOption = QrColorSchemeOption.classic,
  });

  final int errorCorrectLevel;
  final int exportDimensionPx;
  final int marginPx;
  final QrColorSchemeOption colorOption;

  QrRenderConfig copyWith({
    int? errorCorrectLevel,
    int? exportDimensionPx,
    int? marginPx,
    QrColorSchemeOption? colorOption,
  }) {
    return QrRenderConfig(
      errorCorrectLevel: errorCorrectLevel ?? this.errorCorrectLevel,
      exportDimensionPx: exportDimensionPx ?? this.exportDimensionPx,
      marginPx: marginPx ?? this.marginPx,
      colorOption: colorOption ?? this.colorOption,
    );
  }
}

/// Shared Advanced Options panel for QR error correction, size, margin, and color contrast.
class QrStyleOptionsPanel extends StatelessWidget {
  const QrStyleOptionsPanel({
    super.key,
    required this.config,
    required this.onChanged,
  });

  final QrRenderConfig config;
  final ValueChanged<QrRenderConfig> onChanged;

  static const List<int> _sizes = [256, 512, 1024];
  static const List<int> _margins = [8, 16, 24];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.qrErrorCorrectionLabel,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final entry in const [
              (QrErrorCorrectLevel.L, 'L (7%)'),
              (QrErrorCorrectLevel.M, 'M (15%)'),
              (QrErrorCorrectLevel.Q, 'Q (25%)'),
              (QrErrorCorrectLevel.H, 'H (30%)'),
            ])
              ChoiceChip(
                label: Text(entry.$2),
                selected: config.errorCorrectLevel == entry.$1,
                onSelected: (_) =>
                    onChanged(config.copyWith(errorCorrectLevel: entry.$1)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.qrDimensionLabel,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final dim in _sizes)
              ChoiceChip(
                label: Text('${dim}px'),
                selected: config.exportDimensionPx == dim,
                onSelected: (_) =>
                    onChanged(config.copyWith(exportDimensionPx: dim)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.qrMarginLabel,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final m in _margins)
              ChoiceChip(
                label: Text('${m}px'),
                selected: config.marginPx == m,
                onSelected: (_) => onChanged(config.copyWith(marginPx: m)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.qrColorsLabel,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final preset in QrColorSchemeOption.presets)
              ChoiceChip(
                avatar: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: preset.foreground,
                    shape: BoxShape.circle,
                    border: Border.all(color: preset.background, width: 1.5),
                  ),
                ),
                label: Text(preset.label),
                selected: config.colorOption.id == preset.id,
                onSelected: (_) =>
                    onChanged(config.copyWith(colorOption: preset)),
              ),
          ],
        ),
      ],
    );
  }
}

/// Copies [text] to clipboard and displays a localized feedback SnackBar.
Future<void> copyToolResult(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l10n.copiedToClipboard)));
}

/// Live-region validation/execution error banner for tool workspaces.
class ToolInlineError extends StatelessWidget {
  const ToolInlineError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: errorColor.withValues(alpha: 0.1),
          borderRadius: AppRadii.input,
          border: Border.all(color: errorColor.withValues(alpha: 0.4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TechHubIcon(AppIcons.error, color: errorColor, size: 20),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(color: errorColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Primary execute + secondary reset action bar shared across tool workspaces.
class ToolActionButtons extends StatelessWidget {
  const ToolActionButtons({
    super.key,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    required this.onResetPressed,
    this.primaryIcon,
    this.primarySvgIcon,
    this.resetSvgIcon = AppIcons.refresh,
    this.isLoading = false,
  });

  final String primaryLabel;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onResetPressed;
  final IconData? primaryIcon;
  final String? primarySvgIcon;
  final String? resetSvgIcon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primaryButton = TechHubPrimaryButton(
      label: primaryLabel,
      icon: primaryIcon,
      svgIcon: primarySvgIcon,
      isLoading: isLoading,
      isExpanded: true,
      onPressed: onPrimaryPressed,
    );
    final resetButton = TechHubSecondaryButton(
      label: l10n.resetAction,
      svgIcon: resetSvgIcon,
      isExpanded: true,
      onPressed: isLoading ? null : onResetPressed,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 360) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              primaryButton,
              const SizedBox(height: AppSpacing.xs),
              resetButton,
            ],
          );
        }
        return Row(
          children: [
            Expanded(flex: 2, child: primaryButton),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: resetButton),
          ],
        );
      },
    );
  }
}

/// Consistent key-value metric row inside tool output cards.
class ToolMetricRow extends StatelessWidget {
  const ToolMetricRow({
    super.key,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: highlight
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style:
                  (highlight
                          ? theme.textTheme.titleLarge
                          : theme.textTheme.bodyLarge)
                      ?.copyWith(
                        fontWeight: highlight
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: highlight
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                      ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Standardized result card with optional copy and share actions.
class ToolResultCard extends StatelessWidget {
  const ToolResultCard({
    super.key,
    required this.child,
    this.onCopy,
    this.onShare,
  });

  final Widget child;
  final VoidCallback? onCopy;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(theme.brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.border,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.resultLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onCopy != null)
                  TextButton.icon(
                    onPressed: onCopy,
                    icon: const TechHubIcon(AppIcons.copy, size: 18),
                    label: Text(l10n.copyAction),
                  ),
                if (onShare != null)
                  TextButton.icon(
                    onPressed: onShare,
                    icon: const TechHubIcon(AppIcons.share, size: 18),
                    label: Text(l10n.shareAction),
                  ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            child,
          ],
        ),
      ),
    );
  }
}

/// Offline QR code renderer + Copy payload + Save PNG + Share PNG helper.
class QrCodeResultCard extends ConsumerStatefulWidget {
  const QrCodeResultCard({
    super.key,
    required this.payload,
    required this.title,
    required this.subtitle,
    required this.payloadLabel,
    this.config = const QrRenderConfig(),
    this.saveFilePrefix = 'techhub_qr',
    this.warningBanner,
    this.showPayload = true,
  });

  final String payload;
  final String title;
  final String subtitle;
  final String payloadLabel;
  final QrRenderConfig config;
  final String saveFilePrefix;
  final String? warningBanner;
  final bool showPayload;

  @override
  ConsumerState<QrCodeResultCard> createState() => _QrCodeResultCardState();
}

class _QrCodeResultCardState extends ConsumerState<QrCodeResultCard> {
  bool _isSaving = false;
  bool _isSharing = false;

  Future<Uint8List?> _renderConfiguredPng() async {
    final dim = widget.config.exportDimensionPx.toDouble();
    final marginRatio = (widget.config.marginPx / 200).clamp(0.02, 0.2);
    final pad = dim * marginRatio;
    final innerSize = (dim - (pad * 2)).clamp(64.0, dim);

    final painter = QrPainter(
      data: widget.payload,
      version: QrVersions.auto,
      errorCorrectionLevel: widget.config.errorCorrectLevel,
      gapless: true,
      eyeStyle: QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: widget.config.colorOption.foreground,
      ),
      dataModuleStyle: QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: widget.config.colorOption.foreground,
      ),
    );

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, dim, dim));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, dim, dim),
      Paint()..color = widget.config.colorOption.background,
    );
    canvas.save();
    canvas.translate(pad, pad);
    painter.paint(canvas, Size(innerSize, innerSize));
    canvas.restore();

    final picture = recorder.endRecording();
    final image = await picture.toImage(dim.round(), dim.round());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return byteData?.buffer.asUint8List();
  }

  Future<void> _saveQrPng() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    File? tempFile;
    try {
      final bytes = await _renderConfiguredPng();
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (bytes == null) {
        _showSnack(l10n.imageSaveFailed, isError: true);
        return;
      }

      final tempDir = await getTemporaryDirectory();
      tempFile = File(
        '${tempDir.path}${Platform.pathSeparator}${widget.saveFilePrefix}_${DateTime.now().microsecondsSinceEpoch}.png',
      );
      await tempFile.writeAsBytes(bytes, flush: true);

      final res = await ref
          .read(imageExportServiceProvider)
          .saveCompressedImage(
            filePath: tempFile.path,
            suggestedFileName: '${widget.saveFilePrefix}.png',
          );
      if (!mounted) return;

      switch (res) {
        case ImageSaveSuccess():
          _showSnack(l10n.qrSavedSuccess, isSuccess: true);
        case ImageSaveFailure(:final type):
          final msg = switch (type) {
            ImageSaveErrorType.permissionDenied =>
              l10n.imageSavePermissionDenied,
            ImageSaveErrorType.notEnoughSpace => l10n.imageSaveNotEnoughSpace,
            ImageSaveErrorType.missingFile => l10n.validationMissingFile,
            ImageSaveErrorType.unsupportedFormat =>
              l10n.validationInvalidFileType,
            ImageSaveErrorType.saveFailed => l10n.imageSaveFailed,
          };
          _showSnack(msg, isError: true);
      }
    } catch (_) {
      if (mounted) {
        _showSnack(AppLocalizations.of(context).imageSaveFailed, isError: true);
      }
    } finally {
      if (tempFile != null) {
        try {
          if (await tempFile.exists()) {
            await tempFile.delete();
          }
        } catch (_) {}
      }
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _shareQrPng() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    File? tempFile;
    try {
      final bytes = await _renderConfiguredPng();
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (bytes != null) {
        final tempDir = await getTemporaryDirectory();
        tempFile = File(
          '${tempDir.path}${Platform.pathSeparator}${widget.saveFilePrefix}_share_${DateTime.now().microsecondsSinceEpoch}.png',
        );
        await tempFile.writeAsBytes(bytes, flush: true);
        final res = await ref
            .read(imageExportServiceProvider)
            .shareCompressedImage(
              filePath: tempFile.path,
              text: '${widget.title} (${widget.subtitle})',
            );
        if (!mounted) return;
        if (res is ImageShareCancelled) {
          _showSnack(l10n.imageShareCancelled);
        } else if (res is ImageShareFailure) {
          _showSnack(l10n.imageShareFailed, isError: true);
        }
        return;
      }
      await SharePlus.instance.share(ShareParams(text: widget.payload));
    } catch (_) {
      if (mounted) {
        _showSnack(
          AppLocalizations.of(context).imageShareFailed,
          isError: true,
        );
      }
    } finally {
      if (tempFile != null) {
        try {
          if (await tempFile.exists()) {
            await tempFile.delete();
          }
        } catch (_) {}
      }
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  void _showSnack(String msg, {bool isError = false, bool isSuccess = false}) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError
              ? theme.colorScheme.error
              : isSuccess
              ? colors.success
              : null,
          content: Text(
            msg,
            style: isError
                ? TextStyle(color: theme.colorScheme.onError)
                : isSuccess
                ? TextStyle(color: theme.colorScheme.onPrimary)
                : null,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final colors = context.techHubColors;

    return ToolResultCard(
      onCopy: () => copyToolResult(context, widget.payload),
      onShare: _isSharing ? null : _shareQrPng,
      child: Column(
        children: [
          if (widget.warningBanner != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.14),
                borderRadius: AppRadii.input,
                border: Border.all(color: colors.accent.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  TechHubIcon(AppIcons.warning, color: colors.accent, size: 18),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      widget.warningBanner!,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
          Container(
            padding: EdgeInsets.all(widget.config.marginPx.toDouble()),
            decoration: BoxDecoration(
              color: widget.config.colorOption.background,
              borderRadius: AppRadii.card,
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
              ),
              boxShadow: AppShadows.card(theme.brightness),
            ),
            child: Semantics(
              label: '${widget.title} QR code',
              child: QrImageView(
                data: widget.payload,
                version: QrVersions.auto,
                errorCorrectionLevel: widget.config.errorCorrectLevel,
                size: 200,
                backgroundColor: widget.config.colorOption.background,
                eyeStyle: QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: widget.config.colorOption.foreground,
                ),
                dataModuleStyle: QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: widget.config.colorOption.foreground,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(widget.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(widget.subtitle, style: theme.textTheme.bodyMedium),
          if (widget.showPayload) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${widget.payloadLabel}: ${widget.payload}',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: TechHubPrimaryButton(
                  label: _isSaving
                      ? l10n.savingToDeviceLabel
                      : l10n.qrSavePngAction,
                  svgIcon: AppIcons.download,
                  isLoading: _isSaving,
                  isExpanded: true,
                  onPressed: _isSaving ? null : _saveQrPng,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TechHubSecondaryButton(
                  label: l10n.qrSharePngAction,
                  svgIcon: AppIcons.share,
                  isExpanded: true,
                  onPressed: _isSharing ? null : _shareQrPng,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
