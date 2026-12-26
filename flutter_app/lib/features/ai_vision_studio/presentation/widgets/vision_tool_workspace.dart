import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_image_input.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/widgets/vision_image_input_workspace.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Shared responsive, keyboard-safe workspace layout for AI Vision Studio tools.
///
/// Unifies image input, optional configuration, prompt entry, language & aspect
/// ratio selectors, credit cost display, run/cancel controls, progress, error
/// recovery, and result actions (copy/share/download/save/retry).
class VisionToolWorkspace extends StatelessWidget {
  const VisionToolWorkspace({
    super.key,
    required this.images,
    required this.onPickGallery,
    required this.onTakePhoto,
    required this.onRemoveImage,
    this.onReplaceImage,
    this.allowMultipleImages = false,
    this.isPreparingImage = false,
    this.imageErrorMessage,
    this.configSection,
    this.promptController,
    this.promptHint,
    this.promptMaxLines = 4,
    this.selectedLanguage = 'en',
    this.onLanguageChanged,
    this.aspectRatios = const [],
    this.selectedAspectRatio,
    this.onAspectRatioChanged,
    this.estimatedCredits,
    this.actionLabel,
    this.onRunAction,
    this.onCancelAction,
    this.isProcessing = false,
    this.errorMessage,
    this.onRetry,
    this.resultSection,
    this.onCopyResult,
    this.onShareResult,
    this.onDownloadResult,
    this.onSaveResult,
  });

  final List<VisionImageInput> images;
  final VoidCallback onPickGallery;
  final VoidCallback onTakePhoto;
  final ValueChanged<VisionImageInput> onRemoveImage;
  final ValueChanged<VisionImageInput>? onReplaceImage;
  final bool allowMultipleImages;
  final bool isPreparingImage;
  final String? imageErrorMessage;

  final Widget? configSection;
  final TextEditingController? promptController;
  final String? promptHint;
  final int promptMaxLines;

  final String selectedLanguage;
  final ValueChanged<String>? onLanguageChanged;

  final List<String> aspectRatios;
  final String? selectedAspectRatio;
  final ValueChanged<String>? onAspectRatioChanged;

  final int? estimatedCredits;
  final String? actionLabel;
  final VoidCallback? onRunAction;
  final VoidCallback? onCancelAction;
  final bool isProcessing;

  final String? errorMessage;
  final VoidCallback? onRetry;
  final Widget? resultSection;
  final VoidCallback? onCopyResult;
  final VoidCallback? onShareResult;
  final VoidCallback? onDownloadResult;
  final VoidCallback? onSaveResult;

  static const _supportedLanguages = <(String, String)>[
    ('en', 'English'),
    ('bn', 'বাংলা'),
    ('hi', 'हिन्दी'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final hasResultActions =
        onCopyResult != null ||
        onShareResult != null ||
        onDownloadResult != null ||
        onSaveResult != null ||
        onRetry != null;

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xl + viewInsets.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image upload & preview
                VisionImageInputWorkspace(
                  images: images,
                  onPickGallery: onPickGallery,
                  onTakePhoto: onTakePhoto,
                  onRemove: onRemoveImage,
                  onReplace: onReplaceImage,
                  allowMultiple: allowMultipleImages,
                  isLoading: isPreparingImage,
                  errorMessage: imageErrorMessage,
                ),

                if (configSection != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  configSection!,
                ],

                if (promptController != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  TechHubCard(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: TextField(
                      controller: promptController,
                      minLines: 2,
                      maxLines: promptMaxLines,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: promptHint ?? l10n.visionPromptHint,
                      ),
                    ),
                  ),
                ],

                if (onLanguageChanged != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.visionLanguageLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final (code, label) in _supportedLanguages)
                        ChoiceChip(
                          label: Text(label),
                          selected: selectedLanguage == code,
                          onSelected: (_) => onLanguageChanged!(code),
                        ),
                    ],
                  ),
                ],

                if (aspectRatios.isNotEmpty &&
                    onAspectRatioChanged != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.visionAspectRatioLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final ratio in aspectRatios)
                        ChoiceChip(
                          label: Text(ratio),
                          selected: selectedAspectRatio == ratio,
                          onSelected: (_) => onAspectRatioChanged!(ratio),
                        ),
                    ],
                  ),
                ],

                const SizedBox(height: AppSpacing.lg),

                // Credit estimate + primary action
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (estimatedCredits != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bolt_rounded,
                              size: 16,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${l10n.visionEstimateLabel} · $estimatedCredits',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (isProcessing && onCancelAction != null)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: onCancelAction,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: Text(l10n.visionCancelAction),
                      )
                    else
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: isProcessing ? null : onRunAction,
                        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                        label: Text(actionLabel ?? l10n.visionRunAction),
                      ),
                  ],
                ),

                AnimatedSize(
                  duration: disableAnimations
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  child: isProcessing
                      ? const Padding(
                          padding: EdgeInsets.only(top: AppSpacing.md),
                          child: ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(99)),
                            child: LinearProgressIndicator(minHeight: 6),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                if (errorMessage != null && errorMessage!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  TechHubCard(
                    backgroundColor: theme.colorScheme.errorContainer,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: theme.colorScheme.error,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                errorMessage!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (onRetry != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          TextButton.icon(
                            onPressed: onRetry,
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(l10n.retry),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                if (resultSection != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  resultSection!,
                  if (hasResultActions) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (onCopyResult != null)
                          FilledButton.tonalIcon(
                            onPressed: onCopyResult,
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: Text(l10n.copyAction),
                          ),
                        if (onShareResult != null)
                          OutlinedButton.icon(
                            onPressed: onShareResult,
                            icon: const Icon(Icons.share_outlined, size: 18),
                            label: Text(l10n.shareAction),
                          ),
                        if (onDownloadResult != null)
                          OutlinedButton.icon(
                            onPressed: onDownloadResult,
                            icon: const Icon(Icons.download_rounded, size: 18),
                            label: Text(l10n.visionDownloadAction),
                          ),
                        if (onSaveResult != null)
                          OutlinedButton.icon(
                            onPressed: onSaveResult,
                            icon: const Icon(
                              Icons.bookmark_add_outlined,
                              size: 18,
                            ),
                            label: Text(l10n.writerSave),
                          ),
                        if (onRetry != null)
                          TextButton.icon(
                            onPressed: onRetry,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: Text(l10n.retry),
                          ),
                      ],
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
