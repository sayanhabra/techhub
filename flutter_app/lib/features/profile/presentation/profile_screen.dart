import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Profile screen featuring persistent theme & language preferences and app links.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final themeMode = ref.watch(themeControllerProvider);
    final locale = ref.watch(localeControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.sm,
            AppSpacing.screenHorizontal,
            AppSpacing.xl,
          ),
          children: [
            // Guest Profile Header Placeholder (no fake authentication)
            TechHubCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colors.surfaceVariant,
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 28,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.guestUser, style: theme.textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.guestSubtitle,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Honest Account Entry Placeholder
            TechHubCard(
              onTap: () => showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.accountSignInPlaceholder),
                  content: Text(l10n.accountSignInComingSoon),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text(l10n.cancel),
                    ),
                  ],
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.login_rounded, color: theme.colorScheme.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.accountSignInPlaceholder,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.accountSignInComingSoon,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            // Theme Selection (persisted)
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

            // Language Selection (English, Bengali, Hindi — persisted)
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

            // Settings & Legal Links
            TechHubSectionHeader(title: l10n.settings),
            const SizedBox(height: AppSpacing.xs),
            TechHubCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ProfileNavTile(
                    icon: Icons.tune_rounded,
                    title: l10n.appSettings,
                    onTap: () => context.push(AppRoutes.appSettings),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    icon: Icons.palette_outlined,
                    title: l10n.designSystemPreview,
                    onTap: () => context.push(AppRoutes.designSystem),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    icon: Icons.privacy_tip_outlined,
                    title: l10n.privacyPolicy,
                    onTap: () => context.push(AppRoutes.privacyPolicy),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    icon: Icons.description_outlined,
                    title: l10n.termsAndConditions,
                    onTap: () => context.push(AppRoutes.termsAndConditions),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    icon: Icons.info_outline_rounded,
                    title: l10n.aboutTechHub,
                    onTap: () => context.push(AppRoutes.aboutTechHub),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileNavTile extends StatelessWidget {
  const _ProfileNavTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
