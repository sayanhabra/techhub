import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/daily_vibe/data/services/daily_vibe_analytics.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_entitlement_provider.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_notification_provider.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/quote_editor_provider.dart';
import 'package:techhub_app/features/daily_vibe/presentation/utils/daily_vibe_strings.dart';
import 'package:techhub_app/features/daily_vibe/presentation/utils/quote_designer_strings.dart';
import 'package:techhub_app/features/daily_vibe/presentation/widgets/quote_canvas_widget.dart';
import 'package:techhub_app/features/image_tools/presentation/providers/image_tools_providers.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';

/// Professional offline DailyVibe Quote Designer & Status Image Maker.
///
/// Captures the exact same [QuoteCanvasWidget] via [RepaintBoundary] at target
/// resolution (1080×1920, 1080×1080, 1200×628) so export matches preview.
class QuoteDesignerScreen extends ConsumerStatefulWidget {
  const QuoteDesignerScreen({super.key, this.initialQuote});

  final Quote? initialQuote;

  @override
  ConsumerState<QuoteDesignerScreen> createState() =>
      _QuoteDesignerScreenState();
}

class _QuoteDesignerScreenState extends ConsumerState<QuoteDesignerScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  late final TextEditingController _textController;
  int _selectedTab = 0;

  static const List<String> _solidColors = [
    '#0F172A',
    '#1E3A8A',
    '#064E3B',
    '#7C2D12',
    '#581C87',
    '#991B1B',
    '#FFFBEB',
    '#FFFFFF',
  ];

  static const List<String> _textColors = [
    '#F8FAFC',
    '#FFFBEB',
    '#E0F2FE',
    '#FDE68A',
    '#0F172A',
    '#1E293B',
  ];

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctrl = ref.read(quoteEditorControllerProvider.notifier);
      if (widget.initialQuote != null) {
        ctrl.loadFromQuote(widget.initialQuote);
      }
      ref
          .read(dailyVibeAnalyticsServiceProvider)
          .record(DailyVibeAnalyticsEvent.designCreated);
      _textController.text = ref
          .read(quoteEditorControllerProvider)
          .design
          .text;
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<bool> _confirmDiscardIfDirty() async {
    final editor = ref.read(quoteEditorControllerProvider);
    if (!editor.isDirty) return true;
    final s = QuoteDesignerStrings.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.discardTitle),
        content: Text(s.discardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.keepEditingAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.discardAction),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _pickGalleryPhoto() async {
    try {
      final picked = await ref
          .read(imageFileServiceProvider)
          .pickSingleImage(
            allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
          );
      if (picked == null || !mounted) return;
      final ctrl = ref.read(quoteEditorControllerProvider.notifier);
      final current = ref.read(quoteEditorControllerProvider).design;
      ctrl.applyChange(
        current.copyWith(
          backgroundMode: QuoteBackgroundMode.gallery,
          localBackgroundImagePath: picked.path,
          backgroundScale: 1.0,
          backgroundOffsetX: 0.0,
          backgroundOffsetY: 0.0,
        ),
      );
    } catch (_) {
      // Keep current background unchanged on cancel or error.
    }
  }

  Future<Uint8List?> _captureCanvasPng(QuoteDesign design) async {
    final boundary =
        _canvasKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final width = boundary.size.width;
    if (width <= 0) return null;
    final pixelRatio = (design.canvasFormat.widthPx / width).clamp(1.0, 6.0);
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return byteData?.buffer.asUint8List();
  }

  Future<void> _exportSave() async {
    final s = QuoteDesignerStrings.of(context);
    final ctrl = ref.read(quoteEditorControllerProvider.notifier);
    final state = ref.read(quoteEditorControllerProvider);
    if (state.isExporting) return;

    ctrl.setExporting(true);
    try {
      final png = await _captureCanvasPng(state.design);
      if (png == null) {
        _snack(s.imageSaveFailed, isError: true);
        return;
      }
      final exporter = ref.read(quoteImageExportServiceProvider);
      final outBytes = await exporter.encodeOutput(
        pngBytes: png,
        format: state.design.exportFormat,
      );
      final res = await exporter.saveToGallery(
        bytes: outBytes,
        format: state.design.exportFormat,
      );
      if (!mounted) return;
      if (res is ImageSaveSuccess) {
        ref
            .read(dailyVibeAnalyticsServiceProvider)
            .record(
              DailyVibeAnalyticsEvent.exportCompleted,
              safeAttributes: {
                'format': state.design.exportFormat.name,
                'ratio': state.design.aspectRatioKey,
              },
            );
        _snack(s.imageSavedFeedback, isSuccess: true);
      } else {
        _snack(s.imageSaveFailed, isError: true);
      }
    } catch (_) {
      _snack(s.imageSaveFailed, isError: true);
    } finally {
      ctrl.setExporting(false);
    }
  }

  Future<void> _exportShare() async {
    final s = QuoteDesignerStrings.of(context);
    final ctrl = ref.read(quoteEditorControllerProvider.notifier);
    final state = ref.read(quoteEditorControllerProvider);
    if (state.isExporting) return;

    ctrl.setExporting(true);
    try {
      final png = await _captureCanvasPng(state.design);
      if (png == null) {
        _snack(s.shareFailed, isError: true);
        return;
      }
      final exporter = ref.read(quoteImageExportServiceProvider);
      final outBytes = await exporter.encodeOutput(
        pngBytes: png,
        format: state.design.exportFormat,
      );
      final res = await exporter.shareImage(
        bytes: outBytes,
        format: state.design.exportFormat,
        text: state.design.text,
      );
      if (!mounted) return;
      if (res is ImageShareFailure) {
        _snack(s.shareFailed, isError: true);
      }
    } catch (_) {
      _snack(s.shareFailed, isError: true);
    } finally {
      ctrl.setExporting(false);
    }
  }

  void _snack(String msg, {bool isError = false, bool isSuccess = false}) {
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
          content: Text(msg),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final s = QuoteDesignerStrings.of(context);
    final editor = ref.watch(quoteEditorControllerProvider);
    final ctrl = ref.read(quoteEditorControllerProvider.notifier);
    final entitlement = ref.watch(dailyVibeEntitlementProvider);
    final isPremium = entitlement.canRemoveWatermark;
    final design = editor.design;

    return PopScope(
      canPop: !editor.isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscardIfDirty();
        if (discard && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.title),
          actions: [
            IconButton(
              tooltip: DailyVibeStrings.of(context).templatesAction,
              onPressed: () => context.push(AppRoutes.dailyVibeTemplates),
              icon: const Icon(Icons.style_outlined),
            ),
            IconButton(
              tooltip: s.undoTooltip,
              onPressed: editor.canUndo ? ctrl.undo : null,
              icon: const Icon(Icons.undo_rounded),
            ),
            IconButton(
              tooltip: s.redoTooltip,
              onPressed: editor.canRedo ? ctrl.redo : null,
              icon: const Icon(Icons.redo_rounded),
            ),
            IconButton(
              tooltip: s.saveDraftTooltip,
              onPressed: () async {
                await ctrl.saveDraft();
                _snack(s.draftSavedFeedback, isSuccess: true);
              },
              icon: const Icon(Icons.bookmark_add_outlined),
            ),
            IconButton(
              tooltip: s.resetAction,
              onPressed: () {
                ctrl.resetDesign();
                _textController.text = ref
                    .read(quoteEditorControllerProvider)
                    .design
                    .text;
              },
              icon: const Icon(Icons.restart_alt_rounded),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          children: [
            // Live Unified Preview & Export Target
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 380,
                  maxWidth: 360,
                ),
                child: RepaintBoundary(
                  key: _canvasKey,
                  child: QuoteCanvasWidget(
                    design: design,
                    enforceWatermark: !isPremium,
                    onTextDragDelta: (delta) => ctrl.applyChange(
                      design.copyWith(
                        textOffsetX: design.textOffsetX + delta.dx,
                        textOffsetY: design.textOffsetY + delta.dy,
                      ),
                      recordUndo: false,
                    ),
                    onBackgroundDragDelta: (delta) => ctrl.applyChange(
                      design.copyWith(
                        backgroundOffsetX: design.backgroundOffsetX + delta.dx,
                        backgroundOffsetY: design.backgroundOffsetY + delta.dy,
                      ),
                      recordUndo: false,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              s.dragHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _textController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: s.quoteTextLabel,
                border: OutlineInputBorder(borderRadius: AppRadii.input),
              ),
              onChanged: (v) =>
                  ctrl.applyChange(design.copyWith(text: v), recordUndo: false),
            ),
            const SizedBox(height: AppSpacing.md),
            // Control category selector
            SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 0, label: Text(s.canvasTab)),
                ButtonSegment(value: 1, label: Text(s.backgroundTab)),
                ButtonSegment(value: 2, label: Text(s.typographyTab)),
                ButtonSegment(value: 3, label: Text(s.decorTab)),
              ],
              selected: {_selectedTab},
              onSelectionChanged: (sel) =>
                  setState(() => _selectedTab = sel.first),
            ),
            const SizedBox(height: AppSpacing.md),
            _buildControlSection(s, design, ctrl, isPremium),
            const SizedBox(height: AppSpacing.md),
            // Export bar
            Row(
              children: [
                Text(s.exportFormatLabel, style: theme.textTheme.bodySmall),
                const SizedBox(width: AppSpacing.sm),
                for (final fmt in QuoteExportFormat.values) ...[
                  ChoiceChip(
                    label: Text(fmt.label),
                    selected: design.exportFormat == fmt,
                    onSelected: (_) =>
                        ctrl.applyChange(design.copyWith(exportFormat: fmt)),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: editor.isExporting ? null : _exportSave,
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: Text(s.saveGalleryAction),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: editor.isExporting ? null : _exportShare,
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: Text(s.shareImageAction),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: design.text));
                    _snack(s.copiedFeedback);
                  },
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: Text(s.copyTextAction),
                ),
                TextButton.icon(
                  onPressed: () =>
                      SharePlus.instance.share(ShareParams(text: design.text)),
                  icon: const Icon(Icons.text_snippet_outlined, size: 16),
                  label: Text(s.shareTextAction),
                ),
              ],
            ),
            Text(
              s.shareSheetNote,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _buildControlSection(
    QuoteDesignerStrings s,
    QuoteDesign design,
    QuoteEditorController ctrl,
    bool isPremium,
  ) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return switch (_selectedTab) {
      // 0: Canvas format
      0 => Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final fmt in QuoteCanvasFormat.values)
            ChoiceChip(
              label: Text('${fmt.ratioLabel} (${fmt.widthPx}×${fmt.heightPx})'),
              selected: design.canvasFormat == fmt,
              onSelected: (_) =>
                  ctrl.applyChange(design.copyWith(aspectRatioKey: fmt.key)),
            ),
        ],
      ),

      // 1: Background controls
      1 => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final preset in QuoteBackgroundPreset.presets)
                ChoiceChip(
                  label: Text(preset.label),
                  avatar: CircleAvatar(
                    backgroundColor: QuoteCanvasStyleHelper.parseHex(
                      preset.startHex,
                    ),
                    radius: 8,
                  ),
                  selected:
                      design.backgroundMode == preset.mode &&
                      design.backgroundColorHex == preset.startHex &&
                      design.gradientEndHex == preset.endHex,
                  onSelected: (_) => ctrl.applyPreset(preset),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(s.solidColorLabel, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final hex in _solidColors)
                GestureDetector(
                  onTap: () => ctrl.applyChange(
                    design.copyWith(
                      backgroundMode: QuoteBackgroundMode.solid,
                      backgroundColorHex: hex,
                      clearGradientEnd: true,
                      clearLocalBackground: true,
                    ),
                  ),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: QuoteCanvasStyleHelper.parseHex(hex),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: design.backgroundColorHex == hex
                            ? theme.colorScheme.primary
                            : colors.border,
                        width: design.backgroundColorHex == hex ? 2.5 : 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              OutlinedButton.icon(
                onPressed: _pickGalleryPhoto,
                icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                label: Text(s.pickGalleryPhoto),
              ),
              if (design.localBackgroundImagePath != null)
                TextButton(
                  onPressed: () => ctrl.applyChange(
                    design.copyWith(
                      backgroundMode: QuoteBackgroundMode.gradient,
                      clearLocalBackground: true,
                    ),
                  ),
                  child: Text(s.removePhoto),
                ),
            ],
          ),
          if (design.backgroundMode == QuoteBackgroundMode.gallery &&
              design.localBackgroundImagePath != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(s.zoomLabel, style: theme.textTheme.bodySmall),
            Slider(
              value: design.backgroundScale,
              min: 1.0,
              max: 3.0,
              onChanged: (v) => ctrl.applyChange(
                design.copyWith(backgroundScale: v),
                recordUndo: false,
              ),
            ),
            Text(s.overlayDarknessLabel, style: theme.textTheme.bodySmall),
            Slider(
              value: design.backgroundScrimOpacity,
              min: 0.0,
              max: 0.8,
              onChanged: (v) => ctrl.applyChange(
                design.copyWith(backgroundScrimOpacity: v),
                recordUndo: false,
              ),
            ),
          ],
          Text(
            s.privacyHint,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),

      // 2: Typography controls
      2 => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.fontLabel, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final f in QuoteCanvasStyleHelper.fontOptions)
                ChoiceChip(
                  label: Text(f.label),
                  selected: design.fontFamily == f.id,
                  onSelected: (_) =>
                      ctrl.applyChange(design.copyWith(fontFamily: f.id)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${s.fontSizeLabel}: ${design.fontSize.round()}',
            style: theme.textTheme.bodySmall,
          ),
          Slider(
            value: design.fontSize,
            min: 14.0,
            max: 44.0,
            onChanged: (v) => ctrl.applyChange(
              design.copyWith(fontSize: v),
              recordUndo: false,
            ),
          ),
          Text(
            '${s.lineSpacingLabel}: ${design.lineHeight.toStringAsFixed(2)}',
            style: theme.textTheme.bodySmall,
          ),
          Slider(
            value: design.lineHeight,
            min: 1.1,
            max: 2.0,
            onChanged: (v) => ctrl.applyChange(
              design.copyWith(lineHeight: v),
              recordUndo: false,
            ),
          ),
          Row(
            children: [
              for (final entry in const [
                ('left', Icons.format_align_left_rounded),
                ('center', Icons.format_align_center_rounded),
                ('right', Icons.format_align_right_rounded),
              ])
                IconButton(
                  isSelected: design.textAlignKey == entry.$1,
                  onPressed: () =>
                      ctrl.applyChange(design.copyWith(textAlignKey: entry.$1)),
                  icon: Icon(entry.$2),
                ),
              const Spacer(),
              Text(s.shadowLabel, style: theme.textTheme.bodySmall),
              Switch.adaptive(
                value: design.hasTextShadow,
                onChanged: (v) =>
                    ctrl.applyChange(design.copyWith(hasTextShadow: v)),
              ),
            ],
          ),
          Text(s.textColorLabel, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 8,
            children: [
              for (final hex in _textColors)
                GestureDetector(
                  onTap: () =>
                      ctrl.applyChange(design.copyWith(textColorHex: hex)),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: QuoteCanvasStyleHelper.parseHex(hex),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: design.textColorHex == hex
                            ? theme.colorScheme.primary
                            : colors.border,
                        width: design.textColorHex == hex ? 2.5 : 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),

      // 3: Decor, Attribution & Watermark
      _ => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.borderLabel, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final b in QuoteBorderStyle.values)
                ChoiceChip(
                  label: Text(b.name),
                  selected: design.borderStyle == b,
                  onSelected: (_) =>
                      ctrl.applyChange(design.copyWith(borderStyle: b)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(s.shapesLabel, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final sh in QuoteDecorativeShape.values)
                ChoiceChip(
                  label: Text(sh.name),
                  selected: design.decorativeShape == sh,
                  onSelected: (_) =>
                      ctrl.applyChange(design.copyWith(decorativeShape: sh)),
                ),
            ],
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: design.showDate,
            onChanged: (v) => ctrl.applyChange(design.copyWith(showDate: v)),
            title: Text(s.showDateLabel),
          ),
          if (design.hasVerifiedAuthor)
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: design.showAuthor,
              onChanged: (v) =>
                  ctrl.applyChange(design.copyWith(showAuthor: v)),
              title: Text(s.showAuthorLabel),
            ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: isPremium ? design.showWatermark : true,
            onChanged: isPremium
                ? (v) => ctrl.applyChange(design.copyWith(showWatermark: v))
                : null,
            title: Text(s.watermarkLabel),
            subtitle: isPremium
                ? null
                : Text(
                    s.watermarkPremiumNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
          ),
        ],
      ),
    };
  }
}
