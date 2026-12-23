import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Interactive UI for the offline `wifi-qr-generator` tool supporting
/// WPA/WPA2/WPA3-PSK, WEP (with legacy notice), Open networks, hidden SSIDs,
/// ZXing escaping, high-contrast QR export, PNG saving, and zero credential logging.
class WifiQrWorkspace extends ConsumerStatefulWidget {
  const WifiQrWorkspace({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<WifiQrWorkspace> createState() => _WifiQrWorkspaceState();
}

class _WifiQrWorkspaceState extends ConsumerState<WifiQrWorkspace> {
  final TextEditingController _ssidController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  WifiSecurityType _security = WifiSecurityType.wpa;
  bool _isHidden = false;
  bool _obscurePassword = true;
  QrRenderConfig _qrConfig = const QrRenderConfig();

  @override
  void dispose() {
    _ssidController.clear();
    _passwordController.clear();
    _ssidController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref
        .read(wifiQrControllerProvider.notifier)
        .generate(
          ssid: _ssidController.text,
          password: _passwordController.text,
          security: _security,
          isHidden: _isHidden,
          toolName: widget.toolName,
        );
  }

  void _reset() {
    _ssidController.clear();
    _passwordController.clear();
    setState(() {
      _security = WifiSecurityType.wpa;
      _isHidden = false;
      _obscurePassword = true;
      _qrConfig = const QrRenderConfig();
    });
    ref.read(wifiQrControllerProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final runState = ref.watch(wifiQrControllerProvider);
    final output = runState.output;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubCard(
          backgroundColor: colors.surfaceVariant,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              TechHubIcon(
                AppIcons.privacy,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.wifiPrivacyNotice,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (runState.errorCode != null) ...[
          ToolInlineError(
            message: ToolValidationMessageMapper.resolve(
              runState.errorCode!,
              l10n,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.toolBasicOptionsTitle,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              // TextField #0: SSID
              TechHubTextField(
                controller: _ssidController,
                label: l10n.wifiSsidLabel,
                hintText: l10n.wifiSsidHint,
                prefixIcon: Icons.wifi_rounded,
                prefixSvgIcon: AppIcons.wifiQr,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.wifiSecurityLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    label: Text(l10n.wifiWpaLabel),
                    selected: _security == WifiSecurityType.wpa,
                    onSelected: (_) =>
                        setState(() => _security = WifiSecurityType.wpa),
                  ),
                  ChoiceChip(
                    label: const Text('WEP'),
                    selected: _security == WifiSecurityType.wep,
                    onSelected: (_) =>
                        setState(() => _security = WifiSecurityType.wep),
                  ),
                  ChoiceChip(
                    label: const Text('Open'),
                    selected: _security == WifiSecurityType.open,
                    onSelected: (_) {
                      _passwordController.clear();
                      setState(() => _security = WifiSecurityType.open);
                    },
                  ),
                ],
              ),
              if (_security == WifiSecurityType.wpa) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.wifiWpa3SupportNote,
                  style: theme.textTheme.bodySmall,
                ),
              ],
              if (_security == WifiSecurityType.wep) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.wifiWepWarning,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.accent,
                  ),
                ),
              ],
              if (_security != WifiSecurityType.open) ...[
                const SizedBox(height: AppSpacing.md),
                // TextField #1: Password
                TechHubTextField(
                  controller: _passwordController,
                  label: l10n.wifiPasswordLabel,
                  prefixIcon: Icons.lock_outline_rounded,
                  prefixSvgIcon: AppIcons.lock,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? l10n.showPassword
                        : l10n.hidePassword,
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _isHidden,
                title: Text(l10n.wifiHiddenNetwork),
                onChanged: (value) => setState(() => _isHidden = value),
              ),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
                title: Text(
                  l10n.toolAdvancedOptionsTitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  QrStyleOptionsPanel(
                    config: _qrConfig,
                    onChanged: (next) => setState(() => _qrConfig = next),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ToolActionButtons(
                primaryLabel: l10n.generateQrAction,
                primaryIcon: Icons.qr_code_2_rounded,
                primarySvgIcon: AppIcons.wifiQr,
                isLoading: runState.isRunning,
                onPrimaryPressed: runState.isRunning ? null : _submit,
                onResetPressed: _reset,
              ),
            ],
          ),
        ),
        if (output != null) ...[
          const SizedBox(height: AppSpacing.md),
          QrCodeResultCard(
            payload: output.payload,
            title: output.title,
            subtitle: output.subtitle,
            payloadLabel: l10n.wifiPayloadLabel,
            config: _qrConfig,
            saveFilePrefix: 'techhub_wifi_qr',
            warningBanner: output.securityWarning != null
                ? l10n.wifiWepWarning
                : null,
          ),
        ],
      ],
    );
  }
}
