import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Interactive UI for the offline `wifi-qr-generator` tool.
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

  @override
  void dispose() {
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
    });
    ref.read(wifiQrControllerProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final runState = ref.watch(wifiQrControllerProvider);
    final output = runState.output;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.xs),
              SegmentedButton<WifiSecurityType>(
                segments: const [
                  ButtonSegment(
                    value: WifiSecurityType.wpa,
                    label: Text('WPA/WPA2'),
                  ),
                  ButtonSegment(
                    value: WifiSecurityType.wep,
                    label: Text('WEP'),
                  ),
                  ButtonSegment(
                    value: WifiSecurityType.open,
                    label: Text('Open'),
                  ),
                ],
                selected: {_security},
                onSelectionChanged: (selection) {
                  setState(() => _security = selection.first);
                },
              ),
              if (_security != WifiSecurityType.open) ...[
                const SizedBox(height: AppSpacing.md),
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
          ),
        ],
      ],
    );
  }
}
