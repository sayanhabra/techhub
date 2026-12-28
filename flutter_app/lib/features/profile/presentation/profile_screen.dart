import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/entitlements/entitlement_model.dart';
import 'package:techhub_app/core/entitlements/entitlement_service.dart';
import 'package:techhub_app/core/localization/locale_controller.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/theme/theme_controller.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/sync/presentation/sync_status_widget.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Profile dashboard featuring authentication entry, entitlement summary,
/// personal quick-access shortcuts, AI labs, cloud sync, preferences, and links.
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

  String _initialsFor(String? fullName) {
    final cleaned = fullName?.trim() ?? '';
    if (cleaned.isEmpty) return '';
    final parts = cleaned.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first)
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;
    final themeMode = ref.watch(themeControllerProvider);
    final locale = ref.watch(localeControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final initials = _initialsFor(user?.fullName);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
                AppSpacing.screenHorizontal,
                AppSpacing.xl,
              ),
              children: [
                // 1. Authenticated or Guest Header
                _ElevatedSectionCard(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: brightness == Brightness.dark
                                      ? 0.22
                                      : 0.12,
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: theme.colorScheme.primary.withValues(
                                    alpha: 0.28,
                                  ),
                                ),
                              ),
                              child: authState.isAuthenticated &&
                                      initials.isNotEmpty
                                  ? Text(
                                      initials,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    )
                                  : TechHubIcon(
                                      authState.isAuthenticated
                                          ? AppIcons.accountSecurity
                                          : AppIcons.user,
                                      size: 26,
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
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: AppSpacing.xxs),
                                  Text(
                                    user?.email ?? l10n.guestSubtitle,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            TechHubBadge(
                              label: authState.isAuthenticated
                                  ? l10n.memberBadge
                                  : l10n.guestModeBadge,
                              variant: authState.isAuthenticated
                                  ? TechHubBadgeVariant.info
                                  : TechHubBadgeVariant.neutral,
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
                ),

                // 2. AI Credits & Entitlement Summary (server-authoritative, signed-in only)
                if (authState.isAuthenticated) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _EntitlementSummaryCard(
                    entitlement: ref.watch(entitlementProvider),
                  ),
                ],
                const SizedBox(height: AppSpacing.sectionGap),

                // 3. Quick Access Shortcuts (Search, Recently Used, Favorites, DailyVibe)
                TechHubSectionHeader(title: l10n.quickAccessTitle),
                const SizedBox(height: AppSpacing.xs),
                _ElevatedSectionCard(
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
                        iconColor: AppModuleColors.of(
                          AppModule.dailyVibe,
                        ).primary,
                        title: 'DailyVibe',
                        onTap: () => context.push(AppRoutes.dailyVibe),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // 4. Featured & Popular Tools Shortcuts (hidden automatically when empty)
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
                              padding: const EdgeInsets.only(
                                right: AppSpacing.xs,
                              ),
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
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (bootstrap.popularOrderedTools.isNotEmpty) ...[
                    TechHubSectionHeader(title: l10n.popularTools),
                    const SizedBox(height: AppSpacing.xs),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final tool
                              in bootstrap.popularOrderedTools.take(8))
                            Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.xs,
                              ),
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
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],

                // 5. AI Labs Shortcuts
                TechHubSectionHeader(title: l10n.aiLabsTitle),
                const SizedBox(height: AppSpacing.xs),
                _ElevatedSectionCard(
                  child: Column(
                    children: [
                      _ProfileNavTile(
                        svgIcon: AppIcons.aiDocumentAssistant,
                        iconColor: AppModuleColors.of(
                          AppModule.documentLab,
                        ).primary,
                        title: l10n.aiDocLabTitle,
                        onTap: () => context.push(AppRoutes.aiDocumentLab),
                      ),
                      const Divider(),
                      _ProfileNavTile(
                        svgIcon: AppIcons.aiWriting,
                        iconColor: AppModuleColors.of(
                          AppModule.writingLab,
                        ).primary,
                        title: l10n.writingTitle,
                        onTap: () => context.push(AppRoutes.aiWritingLab),
                      ),
                      const Divider(),
                      _ProfileNavTile(
                        svgIcon: AppIcons.aiImageTools,
                        iconColor: AppModuleColors.of(
                          AppModule.visionStudio,
                        ).primary,
                        title: l10n.visionTitle,
                        onTap: () => context.push(AppRoutes.aiVisionStudio),
                      ),
                      const Divider(),
                      _ProfileNavTile(
                        svgIcon: AppIcons.aiAssistant,
                        iconColor: AppModuleColors.of(
                          AppModule.productivityLab,
                        ).primary,
                        title: l10n.productivityTitle,
                        onTap: () => context.push(AppRoutes.aiProductivityLab),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),

                // 6. Account & Cloud Sync
                TechHubSectionHeader(title: l10n.syncSectionTitle),
                const SizedBox(height: AppSpacing.xs),
                _ElevatedSectionCard(
                  child: Column(
                    children: [
                      _ProfileNavTile(
                        svgIcon: AppIcons.accountSecurity,
                        title: l10n.accountDetailsTitle,
                        onTap: () => context.push(AppRoutes.accountDetails),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const SyncStatusCard(),
                const SizedBox(height: AppSpacing.sectionGap),

                // 7. Appearance & Language (persisted)
                TechHubSectionHeader(title: l10n.theme),
                const SizedBox(height: AppSpacing.xs),
                _ElevatedSectionCard(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                        Text(
                          l10n.language,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SegmentedButton<String>(
                          segments: [
                            ButtonSegment(
                              value: 'en',
                              label: Text(l10n.english),
                            ),
                            ButtonSegment(
                              value: 'bn',
                              label: Text(l10n.bengali),
                            ),
                            ButtonSegment(
                              value: 'hi',
                              label: Text(l10n.hindi),
                            ),
                          ],
                          selected: {locale.languageCode},
                          onSelectionChanged: (selection) {
                            ref
                                .read(localeControllerProvider.notifier)
                                .setLocale(Locale(selection.first));
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),

                // 8. Settings & Legal Links
                TechHubSectionHeader(title: l10n.settings),
                const SizedBox(height: AppSpacing.xs),
                _ElevatedSectionCard(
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

                // 9. Logout
                if (authState.isAuthenticated) ...[
                  const SizedBox(height: AppSpacing.md),
                  _ElevatedSectionCard(
                    child: _ProfileNavTile(
                      svgIcon: AppIcons.logout,
                      iconColor: theme.colorScheme.error,
                      titleColor: theme.colorScheme.error,
                      title: l10n.logout,
                      onTap: () => _confirmLogout(context, ref),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ElevatedSectionCard extends StatelessWidget {
  const _ElevatedSectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.techHubColors;
    final brightness = Theme.of(context).brightness;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.elevatedSurface,
        borderRadius: AppRadii.card,
        border: Border.all(color: colors.border),
        boxShadow: AppShadows.card(brightness),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadii.card,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

class _EntitlementSummaryCard extends StatelessWidget {
  const _EntitlementSummaryCard({required this.entitlement});

  final EntitlementModel entitlement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    final badge = switch (entitlement.accessLevel) {
      AccessLevel.premium => TechHubBadge(
        label: l10n.premiumLabel,
        variant: TechHubBadgeVariant.premium,
      ),
      AccessLevel.internalTester => TechHubBadge(
        label: l10n.memberBadge,
        variant: TechHubBadgeVariant.info,
      ),
      AccessLevel.free => TechHubBadge(
        label: l10n.memberBadge,
        variant: TechHubBadgeVariant.neutral,
      ),
    };

    return _ElevatedSectionCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.accent.withValues(
                  alpha: theme.brightness == Brightness.dark ? 0.22 : 0.14,
                ),
                borderRadius: AppRadii.button,
              ),
              child: Icon(
                Icons.bolt_rounded,
                color: colors.accent,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.writingBalance,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  Text(
                    '${entitlement.aiCreditBalance}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            badge,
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
    this.iconColor,
    this.titleColor,
    required this.title,
    required this.onTap,
  });

  final IconData? icon;
  final String? svgIcon;
  final Color? iconColor;
  final Color? titleColor;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.techHubColors;
    final brightness = Theme.of(context).brightness;
    final resolvedAccent = iconColor ?? Theme.of(context).colorScheme.primary;

    return ListTile(
      minTileHeight: AppSpacing.minTouchTarget + 8,
      leading: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: resolvedAccent.withValues(
            alpha: brightness == Brightness.dark ? 0.2 : 0.1,
          ),
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        child: svgIcon != null
            ? TechHubIcon(svgIcon!, size: 20, color: resolvedAccent)
            : Icon(icon, size: 20, color: resolvedAccent),
      ),
      title: Text(
        title,
        style: titleColor != null ? TextStyle(color: titleColor) : null,
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: colors.textMuted,
      ),
      onTap: onTap,
    );
  }
}
