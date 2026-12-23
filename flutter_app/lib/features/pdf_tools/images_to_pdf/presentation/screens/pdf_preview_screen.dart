import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/providers/images_to_pdf_provider.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Full-screen PDF viewer backed by `pdfrx` (`PdfViewer.file`) for previewing
/// PDF documents locally with built-in share and error recovery.
class PdfPreviewScreen extends ConsumerWidget {
  const PdfPreviewScreen({
    super.key,
    required this.filePath,
    required this.fileName,
    this.password,
    this.onShare,
    this.showShareButton = true,
  });

  final String filePath;
  final String fileName;
  final String? password;
  final Future<void> Function()? onShare;
  final bool showShareButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final fileExists =
        filePath.trim().isNotEmpty && File(filePath).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: Text(fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (showShareButton)
            IconButton(
              tooltip: 'Share PDF',
              onPressed: fileExists
                  ? () async {
                      if (onShare != null) {
                        await onShare!();
                        return;
                      }
                      final outcome = await ref
                          .read(imagesToPdfControllerProvider.notifier)
                          .shareGeneratedPdf();
                      if (!context.mounted) return;
                      if (outcome == PdfShareOutcome.cancelled) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(content: Text('Sharing cancelled.')),
                          );
                      } else if (outcome == PdfShareOutcome.failed) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              backgroundColor: theme.colorScheme.error,
                              content: Text(
                                'Unable to share this PDF right now.',
                                style: TextStyle(
                                  color: theme.colorScheme.onError,
                                ),
                              ),
                            ),
                          );
                      }
                    }
                  : null,
              icon: const TechHubIcon(AppIcons.share, size: 20),
            ),
        ],
      ),
      body: SafeArea(
        child: !fileExists
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.screenHorizontal),
                  child: TechHubEmptyState(
                    icon: Icons.error_outline_rounded,
                    svgIcon: AppIcons.error,
                    title: 'PDF file unavailable',
                    subtitle:
                        'The generated PDF file could not be opened from storage.',
                  ),
                ),
              )
            : PdfViewer.file(
                filePath,
                passwordProvider: password == null
                    ? null
                    : createSimplePasswordProvider(password!),
                firstAttemptByEmptyPassword: password == null,
                params: PdfViewerParams(
                  backgroundColor: theme.colorScheme.surfaceContainerLowest,
                  loadingBannerBuilder: (context, bytesDownloaded, totalBytes) {
                    return const Center(
                      child: TechHubLoadingIndicator(label: 'Opening PDF...'),
                    );
                  },
                  errorBannerBuilder: (context, error, stackTrace, documentRef) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.screenHorizontal),
                        child: TechHubEmptyState(
                          icon: Icons.error_outline_rounded,
                          svgIcon: AppIcons.error,
                          title: 'Unable to preview PDF',
                          subtitle:
                              'This PDF could not be rendered on screen, though you can still share it.',
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
