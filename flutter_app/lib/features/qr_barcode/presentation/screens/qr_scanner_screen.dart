import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/presentation/providers/image_tools_providers.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/barcode_format.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_scanner_provider.dart';
import 'package:techhub_app/features/qr_barcode/presentation/utils/barcode_generator_strings.dart';
import 'package:techhub_app/features/qr_barcode/presentation/utils/qr_history_strings.dart';
import 'package:techhub_app/features/qr_barcode/presentation/utils/qr_scanner_strings.dart';
import 'package:techhub_app/features/qr_barcode/presentation/widgets/qr_business_utility_forms.dart';
import 'package:techhub_app/features/qr_barcode/presentation/widgets/qr_scan_result_sheet.dart';

/// Lifecycle-aware QR & Barcode Scanner workspace.
///
/// Checks camera plugin availability only when opened (never requests camera
/// permissions ahead of time) and presents honest unavailable/permission states
/// rather than fake camera previews or placeholder scans.
class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({
    super.key,
    required this.toolName,
    this.isBarcodeMode = false,
  });

  final String toolName;
  final bool isBarcodeMode;

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(qrScannerControllerProvider.notifier).initialize();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref.read(qrScannerControllerProvider.notifier).onLifecycleChanged(state);
  }

  Future<void> _pickGalleryImage() async {
    final s = QrScannerStrings.of(context);
    try {
      final fileService = ref.read(imageFileServiceProvider);
      final picked = await fileService.pickSingleImage(
        allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
      );
      if (picked == null || !mounted) return;
      await ref
          .read(qrScannerControllerProvider.notifier)
          .scanGalleryImage(picked.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(s.invalidImageError)));
    }
  }

  Future<void> _openSettings() async {
    final s = QrScannerStrings.of(context);
    final opened = await ref
        .read(qrScannerControllerProvider.notifier)
        .openAppSettings();
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(s.settingsUnavailable)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final s = QrScannerStrings.of(context);
    final state = ref.watch(qrScannerControllerProvider);
    final controller = ref.read(qrScannerControllerProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QrNoticeBanner(
          icon: Icons.privacy_tip_outlined,
          message: s.offlineBanner,
        ),
        const SizedBox(height: AppSpacing.md),
        // Responsive viewfinder frame card with scan brackets
        Container(
          constraints: const BoxConstraints(minHeight: 280),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: AppRadii.card,
            border: Border.all(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Subtle scan frame overlay
              Positioned.fill(
                child: CustomPaint(
                  painter: _ScanFramePainter(
                    bracketColor: state.phase == QrScannerPhase.scanning
                        ? const Color(0xFF14B8A6)
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _buildViewfinderBody(context, state, s, controller),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // Controls toolbar
        TechHubCard(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Wrap(
            alignment: WrapAlignment.spaceEvenly,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              FilledButton.icon(
                onPressed: state.isBusy ? null : _pickGalleryImage,
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: Text(s.pickFromGalleryAction),
              ),
              IconButton.outlined(
                tooltip: s.flashTooltip,
                onPressed: state.availability.supportsFlashlight
                    ? controller.toggleFlashlight
                    : null,
                icon: Icon(
                  state.flashlightEnabled
                      ? Icons.flash_on_rounded
                      : Icons.flash_off_rounded,
                ),
              ),
              IconButton.outlined(
                tooltip: s.switchCameraTooltip,
                onPressed: state.availability.supportsCameraSwitch
                    ? controller.switchCamera
                    : null,
                icon: const Icon(Icons.cameraswitch_outlined),
              ),
              IconButton.outlined(
                tooltip: QrHistoryStrings.of(context).historyTooltip,
                onPressed: () => context.push(AppRoutes.qrHistory),
                icon: const Icon(Icons.history_rounded),
              ),
              if (state.availability.supportsLiveCamera)
                OutlinedButton.icon(
                  onPressed: state.phase == QrScannerPhase.scanning
                      ? controller.pauseScanning
                      : controller.resumeScanning,
                  icon: Icon(
                    state.phase == QrScannerPhase.scanning
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 18,
                  ),
                  label: Text(
                    state.phase == QrScannerPhase.scanning
                        ? s.pauseAction
                        : s.resumeAction,
                  ),
                ),
            ],
          ),
        ),
        if (widget.isBarcodeMode) ...[
          const SizedBox(height: AppSpacing.md),
          TechHubCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  BarcodeGeneratorStrings.of(context).supportedSymbologiesLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final fmt in BarcodeFormatType.values)
                      Chip(
                        label: Text(fmt.label),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (state.errorMessage != null &&
            state.phase == QrScannerPhase.error) ...[
          const SizedBox(height: AppSpacing.md),
          QrNoticeBanner(
            icon: Icons.error_outline_rounded,
            message: state.errorMessage!,
            isWarning: true,
          ),
        ],
        if (state.selectedResult != null) ...[
          const SizedBox(height: AppSpacing.md),
          QrScanResultSheet(
            result: state.selectedResult!,
            allResults: state.detectedResults,
            strings: s,
            onSelectResult: controller.selectDetectedResult,
            onToggleFavorite: controller.toggleFavoriteSelected,
            onDismiss: controller.clearSelectedResult,
          ),
        ],
        if (state.phase == QrScannerPhase.noCodeDetected) ...[
          const SizedBox(height: AppSpacing.md),
          TechHubCard(
            child: Column(
              children: [
                Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 40,
                  color: colors.textSecondary,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  s.noQrFoundTitle,
                  style: theme.textTheme.titleSmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  Widget _buildViewfinderBody(
    BuildContext context,
    QrScannerState state,
    QrScannerStrings s,
    QrScannerController controller,
  ) {
    final onDark = const Color(0xFFF8FAFC);
    final onDarkMuted = const Color(0xFFCBD5E1);

    return switch (state.phase) {
      QrScannerPhase.checkingAvailability => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: Color(0xFF14B8A6)),
          const SizedBox(height: AppSpacing.sm),
          Text(s.scanHint, style: TextStyle(color: onDarkMuted)),
        ],
      ),

      QrScannerPhase.analyzingGallery => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: Color(0xFF14B8A6)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            s.analyzingGallery,
            style: TextStyle(color: onDark),
            textAlign: TextAlign.center,
          ),
        ],
      ),

      QrScannerPhase.permissionDenied ||
      QrScannerPhase.permissionPermanentlyDenied => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.no_photography_outlined, size: 48, color: onDark),
          const SizedBox(height: AppSpacing.sm),
          Text(
            s.permissionDeniedTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: onDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            s.permissionDeniedBody,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: onDarkMuted,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              FilledButton(
                onPressed: controller.initialize,
                child: Text(s.retryAction),
              ),
              if (state.availability.supportsOpenSettings)
                OutlinedButton(
                  onPressed: _openSettings,
                  style: OutlinedButton.styleFrom(foregroundColor: onDark),
                  child: Text(s.openSettingsAction),
                ),
            ],
          ),
        ],
      ),

      QrScannerPhase.cameraUnavailable => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.videocam_off_outlined, size: 48, color: onDarkMuted),
          const SizedBox(height: AppSpacing.sm),
          Text(
            s.cameraUnavailableTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: onDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            s.cameraUnavailableBody,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: onDarkMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),

      _ => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.qr_code_scanner_rounded, size: 52, color: onDarkMuted),
          const SizedBox(height: AppSpacing.sm),
          Text(
            s.scanHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: onDarkMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    };
  }
}

class _ScanFramePainter extends CustomPainter {
  const _ScanFramePainter({required this.bracketColor});

  final Color bracketColor;

  @override
  void paint(Canvas canvas, Size size) {
    const corner = 26.0;
    const inset = 20.0;
    final paint = Paint()
      ..color = bracketColor
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final left = inset;
    final top = inset;
    final right = size.width - inset;
    final bottom = size.height - inset;

    // Top-left
    canvas.drawLine(Offset(left, top), Offset(left + corner, top), paint);
    canvas.drawLine(Offset(left, top), Offset(left, top + corner), paint);
    // Top-right
    canvas.drawLine(Offset(right, top), Offset(right - corner, top), paint);
    canvas.drawLine(Offset(right, top), Offset(right, top + corner), paint);
    // Bottom-left
    canvas.drawLine(Offset(left, bottom), Offset(left + corner, bottom), paint);
    canvas.drawLine(Offset(left, bottom), Offset(left, bottom - corner), paint);
    // Bottom-right
    canvas.drawLine(
      Offset(right, bottom),
      Offset(right - corner, bottom),
      paint,
    );
    canvas.drawLine(
      Offset(right, bottom),
      Offset(right, bottom - corner),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScanFramePainter oldDelegate) =>
      oldDelegate.bracketColor != bracketColor;
}
