import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_durations.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Phase 2 Design System preview screen demonstrating tokens, themes, l10n, and shared widgets.
class DesignSystemPreviewScreen extends ConsumerStatefulWidget {
  const DesignSystemPreviewScreen({super.key});

  @override
  ConsumerState<DesignSystemPreviewScreen> createState() =>
      _DesignSystemPreviewScreenState();
}

class _DesignSystemPreviewScreenState
    extends ConsumerState<DesignSystemPreviewScreen> {
  final TextEditingController _sampleController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _sampleController.dispose();
    super.dispose();
  }

  Future<void> _simulateAction() async {
    setState(() => _isSubmitting = true);
    await Future<void>.delayed(AppDurations.slow);
    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colors = context.techHubColors;
    final themeMode = ref.watch(themeControllerProvider);
    final locale = ref.watch(localeControllerProvider);

    final paletteSwatches = [
      ('Primary', AppColors.primary),
      ('Primary Light', AppColors.primaryLight),
      ('Primary Dark', AppColors.primaryDark),
      ('Secondary', AppColors.secondary),
      ('Accent', AppColors.accent),
      ('Success', AppColors.success),
      ('Error', AppColors.error),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.designSystemPreview)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.md,
          ),
          children: [
            // Brand Header Card
            TechHubCard(
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: AppRadii.button,
                    ),
                    child: const TechHubBrandMark(size: 38),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.appName, style: textTheme.headlineSmall),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(l10n.tagline, style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            // Theme & Language Controls
            TechHubSectionHeader(title: l10n.theme),
            const SizedBox(height: AppSpacing.xs),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.light),
                  icon: const Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.dark),
                  icon: const Icon(Icons.dark_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.system),
                  icon: const Icon(Icons.brightness_auto_outlined),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selection) {
                ref
                    .read(themeControllerProvider.notifier)
                    .setThemeMode(selection.first);
              },
            ),
            const SizedBox(height: AppSpacing.md),

            TechHubSectionHeader(title: l10n.language),
            const SizedBox(height: AppSpacing.xs),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'en', label: Text(l10n.english)),
                ButtonSegment(value: 'bn', label: Text(l10n.bengali)),
                ButtonSegment(value: 'hi', label: Text(l10n.hindi)),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (selection) {
                ref
                    .read(localeControllerProvider.notifier)
                    .setLocale(Locale(selection.first));
              },
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            // Color Palette
            TechHubSectionHeader(title: l10n.colorPaletteTitle),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: paletteSwatches
                  .map(
                    (item) => SizedBox(
                      width: 108,
                      child: TechHubCard(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 36,
                              decoration: BoxDecoration(
                                color: item.$2,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.xs,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              item.$1,
                              style: textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            // Typography Scale
            TechHubSectionHeader(title: l10n.typographyTitle),
            const SizedBox(height: AppSpacing.sm),
            TechHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Display Small', style: textTheme.displaySmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Heading / Headline Small',
                    style: textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Title Large', style: textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Body Large — ${l10n.tagline}',
                    style: textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Body Medium — ${l10n.sampleCardSubtitle}',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text('Caption / Body Small', style: textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            // Buttons
            TechHubSectionHeader(title: l10n.buttonsTitle),
            const SizedBox(height: AppSpacing.sm),
            TechHubPrimaryButton(
              label: _isSubmitting ? l10n.loading : l10n.primaryButtonLabel,
              icon: Icons.bolt_rounded,
              svgIcon: AppIcons.offline,
              isLoading: _isSubmitting,
              isExpanded: true,
              onPressed: _simulateAction,
            ),
            const SizedBox(height: AppSpacing.sm),
            TechHubSecondaryButton(
              label: l10n.secondaryButtonLabel,
              icon: Icons.tune_rounded,
              svgIcon: AppIcons.settings,
              isExpanded: true,
              onPressed: () {},
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            // Text Fields
            TechHubSectionHeader(title: l10n.inputsTitle),
            const SizedBox(height: AppSpacing.sm),
            TechHubTextField(
              controller: _sampleController,
              label: l10n.inputLabel,
              hintText: l10n.inputHint,
              prefixIcon: Icons.search_rounded,
              prefixSvgIcon: AppIcons.search,
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            // Custom SVG Icons (Outline, Filled, Disabled) & Illustrations
            TechHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TechHub+ SVG Icon States',
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const TechHubIcon(AppIcons.home, size: 24),
                      TechHubIcon(
                        AppIcons.homeFilled,
                        size: 24,
                        color: theme.colorScheme.primary,
                      ),
                      const TechHubIcon(AppIcons.homeDisabled, size: 24),
                      const TechHubIcon(AppIcons.pdfTools, size: 24),
                      TechHubIcon(
                        AppIcons.pdfToolsFilled,
                        size: 24,
                        color: theme.colorScheme.primary,
                      ),
                      const TechHubIcon(AppIcons.pdfToolsDisabled, size: 24),
                      const TechHubIcon(AppIcons.aiAssistant, size: 24),
                      TechHubIcon(
                        AppIcons.aiAssistantFilled,
                        size: 24,
                        color: theme.colorScheme.primary,
                      ),
                      const TechHubIcon(AppIcons.aiAssistantDisabled, size: 24),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    children: [
                      TechHubIllustration(
                        AppIllustrations.featurePdf,
                        size: 56,
                      ),
                      TechHubIllustration(AppIllustrations.featureAi, size: 56),
                      TechHubIllustration(
                        AppIllustrations.featureRecovery,
                        size: 56,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            // Cards, Loading, Empty State
            TechHubSectionHeader(
              title: l10n.cardsTitle,
              actionLabel: l10n.explore,
              onActionTap: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            TechHubCard(
              onTap: () {},
              child: Row(
                children: [
                  TechHubIcon(
                    AppIcons.pdfTools,
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.sampleCardTitle,
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.sampleCardSubtitle,
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TechHubCard(child: TechHubLoadingIndicator(label: l10n.loading)),
            const SizedBox(height: AppSpacing.md),
            TechHubCard(
              child: TechHubEmptyState(
                svgIcon: AppIcons.history,
                title: l10n.emptyStateTitle,
                subtitle: l10n.emptyStateSubtitle,
                actionLabel: l10n.retry,
                actionSvgIcon: AppIcons.refresh,
                onAction: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
