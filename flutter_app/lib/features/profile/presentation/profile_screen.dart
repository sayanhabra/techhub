import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/sync/presentation/sync_status_widget.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Profile screen featuring authentication entry, persisted preferences, and app links.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.logoutConfirmTitle),
        content: Text(l10n.logoutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).logout();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.loggedOutMessage)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final themeMode = ref.watch(themeControllerProvider);
    final locale = ref.watch(localeControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.sm,
            AppSpacing.screenHorizontal,
            AppSpacing.xl,
          ),
          children: [
            // Authenticated or Guest Header
            TechHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: colors.surfaceVariant,
                        child: TechHubIcon(
                          authState.isAuthenticated
                              ? AppIcons.accountSecurity
                              : AppIcons.user,
                          size: 28,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.fullName ?? l10n.guestUser,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              user?.email ?? l10n.guestSubtitle,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceVariant,
                          borderRadius: AppRadii.chip,
                        ),
                        child: Text(
                          authState.isAuthenticated
                              ? l10n.memberBadge
                              : l10n.guestModeBadge,
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                    ],
                  ),
                  if (!authState.isAuthenticated) ...[
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: TechHubPrimaryButton(
                            label: l10n.signIn,
                            svgIcon: AppIcons.secureLogin,
                            onPressed: () => context.push(
                              Uri(
                                path: AppRoutes.login,
                                queryParameters: {
                                  'redirect': AppRoutes.profile,
                                },
                              ).toString(),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TechHubSecondaryButton(
                            label: l10n.createAccount,
                            svgIcon: AppIcons.user,
                            onPressed: () => context.push(
                              Uri(
                                path: AppRoutes.register,
                                queryParameters: {
                                  'redirect': AppRoutes.profile,
                                },
                              ).toString(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Protected Account Details / Logout Entry
            TechHubCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ProfileNavTile(
                    svgIcon: AppIcons.accountSecurity,
                    title: l10n.accountDetailsTitle,
                    onTap: () => context.push(AppRoutes.accountDetails),
                  ),
                  if (authState.isAuthenticated) ...[
                    const Divider(),
                    _ProfileNavTile(
                      svgIcon: AppIcons.logout,
                      title: l10n.logout,
                      onTap: () => _confirmLogout(context, ref),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            // Quick Access Shortcuts (moved from Home)
            TechHubSectionHeader(title: l10n.quickAccessTitle),
            const SizedBox(height: AppSpacing.xs),
            TechHubCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ProfileNavTile(
                    svgIcon: AppIcons.search,
                    title: l10n.searchToolsHint,
                    onTap: () => context.go('${AppRoutes.explore}?focus=1'),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    svgIcon: AppIcons.history,
                    title: l10n.recentlyUsed,
                    onTap: () => context.push(AppRoutes.executionHistory),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    svgIcon: AppIcons.favorites,
                    title: l10n.favorites,
                    onTap: () => context.go(AppRoutes.favorites),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    svgIcon: AppIcons.aiAssistant,
                    title: 'DailyVibe',
                    onTap: () => context.push(AppRoutes.dailyVibe),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Featured & Popular Tools Shortcuts (hidden automatically when empty)
            if (ref.watch(catalogBootstrapControllerProvider).asData?.value
                case final bootstrap?) ...[
              if (bootstrap.featuredTools.isNotEmpty) ...[
                TechHubSectionHeader(title: l10n.featuredTools),
                const SizedBox(height: AppSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final tool in bootstrap.featuredTools)
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: ActionChip(
                            label: Text(tool.name),
                            onPressed: () => context.push(
                              AppRoutes.toolDetailPath(tool.slug),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (bootstrap.popularOrderedTools.isNotEmpty) ...[
                TechHubSectionHeader(title: l10n.popularTools),
                const SizedBox(height: AppSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final tool in bootstrap.popularOrderedTools.take(8))
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: ActionChip(
                            label: Text(tool.name),
                            onPressed: () => context.push(
                              AppRoutes.toolDetailPath(tool.slug),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],

            // AI Labs Shortcuts
            TechHubSectionHeader(title: l10n.aiLabsTitle),
            const SizedBox(height: AppSpacing.xs),
            TechHubCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ProfileNavTile(
                    svgIcon: AppIcons.aiDocumentAssistant,
                    title: l10n.aiDocLabTitle,
                    onTap: () => context.push(AppRoutes.aiDocumentLab),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    svgIcon: AppIcons.aiWriting,
                    title: l10n.writingTitle,
                    onTap: () => context.push(AppRoutes.aiWritingLab),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    svgIcon: AppIcons.aiImageTools,
                    title: l10n.visionTitle,
                    onTap: () => context.push(AppRoutes.aiVisionStudio),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    svgIcon: AppIcons.aiAssistant,
                    title: l10n.productivityTitle,
                    onTap: () => context.push(AppRoutes.aiProductivityLab),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            // Cloud Sync Status & Manual Sync Control
            TechHubSectionHeader(title: l10n.syncSectionTitle),
            const SizedBox(height: AppSpacing.xs),
            const SyncStatusCard(),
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
                    svgIcon: AppIcons.settings,
                    title: l10n.appSettings,
                    onTap: () => context.push(AppRoutes.appSettings),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    svgIcon: AppIcons.history,
                    title: l10n.executionHistoryTitle,
                    onTap: () => context.push(AppRoutes.executionHistory),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    svgIcon: AppIcons.backupRestore,
                    title: l10n.guidesTitle,
                    onTap: () => context.push(AppRoutes.guides),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    icon: Icons.palette_outlined,
                    title: l10n.designSystemPreview,
                    onTap: () => context.push(AppRoutes.designSystem),
                  ),
                  const Divider(),
                  _ProfileNavTile(
                    svgIcon: AppIcons.privacy,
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
                    svgIcon: AppIcons.information,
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
    this.icon,
    this.svgIcon,
    required this.title,
    required this.onTap,
  });

  final IconData? icon;
  final String? svgIcon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: svgIcon != null ? TechHubIcon(svgIcon!, size: 24) : Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
