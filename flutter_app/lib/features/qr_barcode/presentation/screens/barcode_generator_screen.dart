import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_generator_service.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/barcode_format.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/barcode_generator_provider.dart';
import 'package:techhub_app/features/qr_barcode/presentation/utils/barcode_generator_strings.dart';
import 'package:techhub_app/features/qr_barcode/presentation/utils/qr_history_strings.dart';
import 'package:techhub_app/features/qr_barcode/presentation/widgets/qr_business_utility_forms.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Unified offline 1D Barcode Generator supporting all 8 formats backed by
/// `package:barcode` (`^2.2.9`): Code 128, Code 39, EAN-13, EAN-8, UPC-A,
/// UPC-E, ITF, and Codabar.
class BarcodeGeneratorScreen extends ConsumerStatefulWidget {
  const BarcodeGeneratorScreen({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<BarcodeGeneratorScreen> createState() =>
      _BarcodeGeneratorScreenState();
}

class _BarcodeGeneratorScreenState
    extends ConsumerState<BarcodeGeneratorScreen> {
  final TextEditingController _valueController = TextEditingController();

  static const List<Color> _fgSwatches = [
    Color(0xFF000000),
    Color(0xFF0F172A),
    Color(0xFF1E3A8A),
    Color(0xFF065F46),
    Color(0xFF991B1B),
    Color(0xFF431407),
  ];

  static const List<Color> _bgSwatches = [
    Color(0xFFFFFFFF),
    Color(0xFFF8FAFC),
    Color(0xFFFFFBEB),
    Color(0xFFF0FDFA),
    Color(0xFFEEF2FF),
  ];

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  void _showSnack(
    String message, {
    bool isError = false,
    bool isSuccess = false,
  }) {
    if (!mounted) return;
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError
              ? theme.colorScheme.error
              : (isSuccess ? colors.success : null),
          content: Text(
            message,
            style: isError
                ? TextStyle(color: theme.colorScheme.onError)
                : (isSuccess
                      ? TextStyle(color: theme.colorScheme.onPrimary)
                      : null),
          ),
        ),
      );
  }

  Future<void> _savePng(BarcodeGeneratorStrings s) async {
    final result = await ref
        .read(barcodeGeneratorControllerProvider.notifier)
        .saveAsPng();
    if (!mounted) return;
    switch (result) {
      case ImageSaveSuccess():
        _showSnack(s.savedFeedback, isSuccess: true);
      case ImageSaveFailure():
        _showSnack(s.saveFailedFeedback, isError: true);
    }
  }

  Future<void> _sharePng(BarcodeGeneratorStrings s) async {
    final result = await ref
        .read(barcodeGeneratorControllerProvider.notifier)
        .shareAsPng();
    if (!mounted) return;
    if (result is ImageShareFailure) {
      _showSnack(s.shareFailedFeedback, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final s = BarcodeGeneratorStrings.of(context);
    final state = ref.watch(barcodeGeneratorControllerProvider);
    final controller = ref.read(barcodeGeneratorControllerProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QrNoticeBanner(
          icon: Icons.privacy_tip_outlined,
          message: s.offlineBanner,
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.selectFormatLabel, style: theme.textTheme.titleMedium),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => context.push(AppRoutes.qrHistory),
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: Text(QrHistoryStrings.of(context).historyTooltip),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final fmt in BarcodeFormatType.values)
                    ChoiceChip(
                      label: Text(fmt.label),
                      selected: state.format == fmt,
                      onSelected: (_) {
                        if (state.format == fmt) return;
                        _valueController.clear();
                        controller.selectFormat(fmt);
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TechHubTextField(
                controller: _valueController,
                label: s.valueLabel,
                hintText: s.valueHint,
                helperText: s.formatHelper(state.format),
                errorText: state.validationError,
                keyboardType: state.format.numericOnly
                    ? TextInputType.number
                    : TextInputType.text,
                textInputAction: TextInputAction.done,
                onChanged: controller.updateInput,
              ),
              if (state.generatedCheckDigit != null &&
                  state.resolvedValue != null) ...[
                const SizedBox(height: AppSpacing.sm),
                QrNoticeBanner(
                  icon: Icons.auto_fix_high_outlined,
                  message: s.checkDigitNotice(
                    state.generatedCheckDigit!,
                    state.resolvedValue!,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final genBtn = TechHubPrimaryButton(
                    label: s.generateAction,
                    icon: Icons.view_week_rounded,
                    isLoading: state.isGenerating,
                    isExpanded: true,
                    onPressed: state.isGenerating
                        ? null
                        : () {
                            FocusScope.of(context).unfocus();
                            controller.generate(toolName: widget.toolName);
                          },
                  );
                  final resetBtn = TechHubSecondaryButton(
                    label: s.resetAction,
                    svgIcon: AppIcons.refresh,
                    isExpanded: true,
                    onPressed: state.isGenerating
                        ? null
                        : () {
                            _valueController.clear();
                            controller.reset();
                          },
                  );
                  if (constraints.maxWidth < 340) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        genBtn,
                        const SizedBox(height: AppSpacing.xs),
                        resetBtn,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(flex: 2, child: genBtn),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: resetBtn),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.previewLabel,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (state.resolvedValue != null)
                    TextButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: state.resolvedValue!),
                        );
                        _showSnack(s.copiedFeedback);
                      },
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: Text(s.copyValueAction),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (state.previewSvg == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Column(
                    children: [
                      Icon(
                        Icons.view_week_outlined,
                        size: 52,
                        color: colors.textSecondary.withValues(alpha: 0.45),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        s.emptyPreviewHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else ...[
                RepaintBoundary(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: state.options.backgroundColor,
                      borderRadius: AppRadii.card,
                      border: Border.all(color: colors.border),
                    ),
                    child: SvgPicture.string(
                      state.previewSvg!,
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                if (state.resolvedValue != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${s.resolvedValueLabel}: ${state.resolvedValue}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TechHubPrimaryButton(
                        label: s.saveImageAction,
                        svgIcon: AppIcons.download,
                        isLoading: state.isExporting,
                        isExpanded: true,
                        onPressed: state.isExporting ? null : () => _savePng(s),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TechHubSecondaryButton(
                        label: s.shareImageAction,
                        svgIcon: AppIcons.share,
                        isExpanded: true,
                        onPressed: state.isExporting
                            ? null
                            : () => _sharePng(s),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Theme(
            data: theme.copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
              leading: const Icon(Icons.tune_rounded),
              title: Text(s.appearanceTitle, style: theme.textTheme.titleSmall),
              children: [
                if (state.hasLowContrast) ...[
                  QrNoticeBanner(
                    icon: Icons.warning_amber_rounded,
                    message: s.lowContrastWarning,
                    isWarning: true,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.widthLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${state.options.widthPx}px',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
                Slider(
                  value: state.options.widthPx.toDouble(),
                  min: BarcodeRenderOptions.minWidthPx.toDouble(),
                  max: BarcodeRenderOptions.maxWidthPx.toDouble(),
                  divisions: 18,
                  onChanged: (v) => controller.updateOptions(
                    state.options.copyWith(widthPx: v.round()),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.heightLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${state.options.heightPx}px',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
                Slider(
                  value: state.options.heightPx.toDouble(),
                  min: BarcodeRenderOptions.minHeightPx.toDouble(),
                  max: BarcodeRenderOptions.maxHeightPx.toDouble(),
                  divisions: 18,
                  onChanged: (v) => controller.updateOptions(
                    state.options.copyWith(heightPx: v.round()),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: state.options.drawText,
                  onChanged: (val) => controller.updateOptions(
                    state.options.copyWith(drawText: val),
                  ),
                  title: Text(
                    s.showTextLabel,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    s.fgColorLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final c in _fgSwatches)
                        GestureDetector(
                          onTap: () => controller.updateOptions(
                            state.options.copyWith(foregroundColor: c),
                          ),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: state.options.foregroundColor == c
                                    ? theme.colorScheme.primary
                                    : colors.border,
                                width: state.options.foregroundColor == c
                                    ? 2.5
                                    : 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    s.bgColorLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final c in _bgSwatches)
                        GestureDetector(
                          onTap: () => controller.updateOptions(
                            state.options.copyWith(backgroundColor: c),
                          ),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: state.options.backgroundColor == c
                                    ? theme.colorScheme.primary
                                    : colors.border,
                                width: state.options.backgroundColor == c
                                    ? 2.5
                                    : 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
      ],
    );
  }
}
