import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/qr_barcode/presentation/utils/qr_generator_strings.dart';
import 'package:techhub_app/features/qr_barcode/utils/qr_barcode_validators.dart';

/// Shared informational / privacy / warning banner used inside QR forms.
class QrNoticeBanner extends StatelessWidget {
  const QrNoticeBanner({
    super.key,
    required this.icon,
    required this.message,
    this.isWarning = false,
  });

  final IconData icon;
  final String message;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final tint = isWarning ? colors.warning : theme.colorScheme.primary;
    final background = isWarning
        ? colors.warning.withValues(alpha: 0.12)
        : colors.surfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadii.input,
        border: Border.all(
          color: isWarning
              ? colors.warning.withValues(alpha: 0.45)
              : colors.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: tint),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Responsive pair helper that stacks on narrow screens (< 360 px).
class _ResponsivePair extends StatelessWidget {
  const _ResponsivePair({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 360) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              const SizedBox(height: AppSpacing.sm),
              second,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}

/// Dynamic Wi-Fi QR form supporting WPA/WPA2, WEP, and Open networks.
class QrWifiForm extends StatelessWidget {
  const QrWifiForm({
    super.key,
    required this.strings,
    required this.ssidController,
    required this.passwordController,
    required this.security,
    required this.isHidden,
    required this.obscurePassword,
    required this.showErrors,
    required this.onSecurityChanged,
    required this.onHiddenChanged,
    required this.onToggleObscurePassword,
    required this.onChanged,
  });

  final QrGeneratorStrings strings;
  final TextEditingController ssidController;
  final TextEditingController passwordController;
  final String security;
  final bool isHidden;
  final bool obscurePassword;
  final bool showErrors;
  final ValueChanged<String> onSecurityChanged;
  final ValueChanged<bool> onHiddenChanged;
  final VoidCallback onToggleObscurePassword;
  final VoidCallback onChanged;

  String? _ssidError() {
    final text = ssidController.text.trim();
    if (text.isEmpty) return showErrors ? strings.errRequired : null;
    if (utf8.encode(text).length > 32) return strings.errInvalidSsid;
    return null;
  }

  String? _passwordError() {
    if (security == 'open') return null;
    final text = passwordController.text;
    if (text.isEmpty) return showErrors ? strings.errRequired : null;
    if (security == 'wpa' && (text.length < 8 || text.length > 63)) {
      return showErrors ? strings.errWpaPassword : null;
    }
    if (security == 'wep' && (text.length < 5 || text.length > 26)) {
      return showErrors ? strings.errWepPassword : null;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final isOpen = security == 'open';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubTextField(
          controller: ssidController,
          label: strings.wifiSsidLabel,
          hintText: strings.wifiSsidHint,
          errorText: _ssidError(),
          textInputAction: isOpen
              ? TextInputAction.done
              : TextInputAction.next,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          strings.wifiSecurityLabel,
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
              label: Text(strings.wifiWpaLabel),
              selected: security == 'wpa',
              onSelected: (_) => onSecurityChanged('wpa'),
            ),
            ChoiceChip(
              label: Text(strings.wifiWepLabel),
              selected: security == 'wep',
              onSelected: (_) => onSecurityChanged('wep'),
            ),
            ChoiceChip(
              label: Text(strings.wifiOpenLabel),
              selected: isOpen,
              onSelected: (_) => onSecurityChanged('open'),
            ),
          ],
        ),
        if (!isOpen) ...[
          const SizedBox(height: AppSpacing.sm),
          TechHubTextField(
            controller: passwordController,
            label: strings.wifiPasswordLabel,
            hintText: strings.wifiPasswordHint,
            errorText: _passwordError(),
            obscureText: obscurePassword,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            suffixIcon: IconButton(
              onPressed: onToggleObscurePassword,
              tooltip: obscurePassword
                  ? strings.showPasswordTooltip
                  : strings.hidePasswordTooltip,
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
              ),
            ),
            onChanged: (_) => onChanged(),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        Container(
          decoration: BoxDecoration(
            color: colors.surfaceVariant.withValues(alpha: 0.55),
            borderRadius: AppRadii.input,
            border: Border.all(color: colors.border),
          ),
          child: SwitchListTile.adaptive(
            value: isHidden,
            onChanged: onHiddenChanged,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
            ),
            title: Text(
              strings.wifiHiddenLabel,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Text(
              strings.wifiHiddenSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ),
        if (security == 'wep') ...[
          const SizedBox(height: AppSpacing.sm),
          QrNoticeBanner(
            icon: Icons.warning_amber_rounded,
            message: strings.wifiWepWarning,
            isWarning: true,
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        QrNoticeBanner(
          icon: Icons.lock_outline_rounded,
          message: strings.wifiPrivacyNotice,
        ),
      ],
    );
  }
}

/// Dynamic Contact / vCard 3.0 form.
class QrVCardForm extends StatelessWidget {
  const QrVCardForm({
    super.key,
    required this.strings,
    required this.firstNameController,
    required this.lastNameController,
    required this.orgController,
    required this.titleController,
    required this.phoneController,
    required this.emailController,
    required this.websiteController,
    required this.addressController,
    required this.showErrors,
    required this.onChanged,
  });

  final QrGeneratorStrings strings;
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController orgController;
  final TextEditingController titleController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController websiteController;
  final TextEditingController addressController;
  final bool showErrors;
  final VoidCallback onChanged;

  String? _identityError() {
    if (!showErrors) return null;
    final hasIdentity =
        firstNameController.text.trim().isNotEmpty ||
        lastNameController.text.trim().isNotEmpty ||
        orgController.text.trim().isNotEmpty;
    return hasIdentity ? null : strings.errContactIdentity;
  }

  String? _optionalEmailError() {
    final text = emailController.text.trim();
    if (text.isEmpty) return null;
    return (showErrors && !QrBarcodeValidators.isValidEmail(text))
        ? strings.errInvalidEmail
        : null;
  }

  String? _optionalPhoneError() {
    final text = phoneController.text.trim();
    if (text.isEmpty) return null;
    return (showErrors && !QrBarcodeValidators.isValidPhone(text))
        ? strings.errInvalidPhone
        : null;
  }

  String? _optionalUrlError() {
    final text = websiteController.text.trim();
    if (text.isEmpty) return null;
    return (showErrors &&
            QrBarcodeValidators.parseNormalizedWebUrl(text) == null)
        ? strings.errInvalidUrl
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResponsivePair(
          first: TechHubTextField(
            controller: firstNameController,
            label: strings.firstNameLabel,
            errorText: _identityError(),
            textInputAction: TextInputAction.next,
            onChanged: (_) => onChanged(),
          ),
          second: TechHubTextField(
            controller: lastNameController,
            label: strings.lastNameLabel,
            textInputAction: TextInputAction.next,
            onChanged: (_) => onChanged(),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _ResponsivePair(
          first: TechHubTextField(
            controller: orgController,
            label: strings.organizationLabel,
            textInputAction: TextInputAction.next,
            onChanged: (_) => onChanged(),
          ),
          second: TechHubTextField(
            controller: titleController,
            label: strings.jobTitleLabel,
            textInputAction: TextInputAction.next,
            onChanged: (_) => onChanged(),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: phoneController,
          label: strings.phoneLabel,
          hintText: strings.phoneHint,
          errorText: _optionalPhoneError(),
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: emailController,
          label: strings.emailLabel,
          hintText: strings.emailHint,
          errorText: _optionalEmailError(),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: websiteController,
          label: strings.websiteOptionalLabel,
          hintText: strings.urlHint,
          errorText: _optionalUrlError(),
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: addressController,
          label: strings.addressOptionalLabel,
          keyboardType: TextInputType.streetAddress,
          textInputAction: TextInputAction.done,
          onChanged: (_) => onChanged(),
        ),
      ],
    );
  }
}

/// Dynamic UPI Payment QR form (INR only, no gateway, explicit disclaimer).
class QrUpiPaymentForm extends StatelessWidget {
  const QrUpiPaymentForm({
    super.key,
    required this.strings,
    required this.upiIdController,
    required this.payeeNameController,
    required this.amountController,
    required this.noteController,
    required this.showErrors,
    required this.onChanged,
  });

  static final RegExp _upiPattern = RegExp(
    r'^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z0-9]{2,64}$',
  );

  final QrGeneratorStrings strings;
  final TextEditingController upiIdController;
  final TextEditingController payeeNameController;
  final TextEditingController amountController;
  final TextEditingController noteController;
  final bool showErrors;
  final VoidCallback onChanged;

  String? _upiIdError() {
    final text = upiIdController.text.trim();
    if (text.isEmpty) return showErrors ? strings.errRequired : null;
    if (!_upiPattern.hasMatch(text)) {
      return showErrors ? strings.errInvalidUpiId : null;
    }
    return null;
  }

  String? _payeeError() {
    final text = payeeNameController.text.trim();
    if (text.isEmpty) return showErrors ? strings.errRequired : null;
    if (text.length > 100) return strings.errInvalidPayeeName;
    return null;
  }

  String? _amountError() {
    final text = amountController.text.trim();
    if (text.isEmpty) return null;
    final val = double.tryParse(text);
    if (val == null || !val.isFinite || val <= 0 || val > 1000000) {
      return showErrors ? strings.errInvalidAmount : null;
    }
    return null;
  }

  String? _noteError() {
    final text = noteController.text.trim();
    if (text.length > 80) return strings.errInvalidUpiNote;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubTextField(
          controller: upiIdController,
          label: strings.upiIdLabel,
          hintText: strings.upiIdHint,
          errorText: _upiIdError(),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: payeeNameController,
          label: strings.upiPayeeNameLabel,
          hintText: strings.upiPayeeNameHint,
          errorText: _payeeError(),
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: TechHubTextField(
                controller: amountController,
                label: strings.upiAmountLabel,
                hintText: strings.upiAmountHint,
                errorText: _amountError(),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                onChanged: (_) => onChanged(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    strings.upiCurrencyLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: AppRadii.input,
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      'INR',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: noteController,
          label: strings.upiNoteLabel,
          errorText: _noteError(),
          textInputAction: TextInputAction.done,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        QrNoticeBanner(
          icon: Icons.info_outline_rounded,
          message: strings.upiDisclaimer,
          isWarning: true,
        ),
      ],
    );
  }
}

/// Dynamic Business Information QR form (emits standards-compliant vCard 3.0).
class QrBusinessForm extends StatelessWidget {
  const QrBusinessForm({
    super.key,
    required this.strings,
    required this.businessNameController,
    required this.phoneController,
    required this.emailController,
    required this.websiteController,
    required this.addressController,
    required this.descriptionController,
    required this.showErrors,
    required this.onChanged,
  });

  final QrGeneratorStrings strings;
  final TextEditingController businessNameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController websiteController;
  final TextEditingController addressController;
  final TextEditingController descriptionController;
  final bool showErrors;
  final VoidCallback onChanged;

  String? _nameError() =>
      (showErrors && businessNameController.text.trim().isEmpty)
      ? strings.errRequired
      : null;

  String? _phoneError() {
    final text = phoneController.text.trim();
    if (text.isEmpty) return null;
    return (showErrors && !QrBarcodeValidators.isValidPhone(text))
        ? strings.errInvalidPhone
        : null;
  }

  String? _emailError() {
    final text = emailController.text.trim();
    if (text.isEmpty) return null;
    return (showErrors && !QrBarcodeValidators.isValidEmail(text))
        ? strings.errInvalidEmail
        : null;
  }

  String? _urlError() {
    final text = websiteController.text.trim();
    if (text.isEmpty) return null;
    return (showErrors &&
            QrBarcodeValidators.parseNormalizedWebUrl(text) == null)
        ? strings.errInvalidUrl
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubTextField(
          controller: businessNameController,
          label: strings.businessNameLabel,
          errorText: _nameError(),
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        _ResponsivePair(
          first: TechHubTextField(
            controller: phoneController,
            label: strings.businessPhoneLabel,
            hintText: strings.phoneHint,
            errorText: _phoneError(),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            onChanged: (_) => onChanged(),
          ),
          second: TechHubTextField(
            controller: emailController,
            label: strings.businessEmailLabel,
            hintText: strings.emailHint,
            errorText: _emailError(),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (_) => onChanged(),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: websiteController,
          label: strings.websiteOptionalLabel,
          hintText: strings.urlHint,
          errorText: _urlError(),
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: addressController,
          label: strings.addressOptionalLabel,
          keyboardType: TextInputType.streetAddress,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: descriptionController,
          label: strings.businessDescriptionLabel,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.done,
          onChanged: (_) => onChanged(),
        ),
      ],
    );
  }
}

/// Dynamic Social Media Profile QR form with optional platform label chips
/// and zero hardcoded platform URL assumptions.
class QrSocialProfileForm extends StatelessWidget {
  const QrSocialProfileForm({
    super.key,
    required this.strings,
    required this.urlController,
    required this.selectedPlatform,
    required this.showErrors,
    required this.onPlatformSelected,
    required this.onChanged,
  });

  static const List<String> commonPlatforms = [
    '',
    'Instagram',
    'YouTube',
    'LinkedIn',
    'X',
    'Facebook',
    'GitHub',
    'Telegram',
  ];

  final QrGeneratorStrings strings;
  final TextEditingController urlController;
  final String selectedPlatform;
  final bool showErrors;
  final ValueChanged<String> onPlatformSelected;
  final VoidCallback onChanged;

  String? _urlError() {
    final text = urlController.text.trim();
    if (text.isEmpty) return showErrors ? strings.errRequired : null;
    if (QrBarcodeValidators.parseNormalizedWebUrl(text) == null) {
      return showErrors ? strings.errInvalidUrl : null;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.socialPlatformLabel,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final platform in commonPlatforms)
              ChoiceChip(
                label: Text(
                  platform.isEmpty ? strings.socialCustomPlatform : platform,
                ),
                selected: selectedPlatform == platform,
                onSelected: (_) => onPlatformSelected(platform),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: urlController,
          label: strings.socialUrlLabel,
          hintText: strings.socialUrlHint,
          helperText: strings.socialUrlHelper,
          errorText: _urlError(),
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          onChanged: (_) => onChanged(),
        ),
      ],
    );
  }
}

/// Dynamic Calendar Event QR form with date/time pickers and range validation.
class QrCalendarEventForm extends StatelessWidget {
  const QrCalendarEventForm({
    super.key,
    required this.strings,
    required this.titleController,
    required this.locationController,
    required this.descriptionController,
    required this.start,
    required this.end,
    required this.showErrors,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onChanged,
  });

  final QrGeneratorStrings strings;
  final TextEditingController titleController;
  final TextEditingController locationController;
  final TextEditingController descriptionController;
  final DateTime? start;
  final DateTime? end;
  final bool showErrors;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final VoidCallback onChanged;

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasInvalidRange =
        (start != null && end != null && !end!.isAfter(start!)) ||
        (showErrors && (start == null || end == null));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubTextField(
          controller: titleController,
          label: strings.eventTitleLabel,
          errorText: (showErrors && titleController.text.trim().isEmpty)
              ? strings.errRequired
              : null,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        _ResponsivePair(
          first: OutlinedButton.icon(
            onPressed: onPickStart,
            icon: const Icon(Icons.event_rounded, size: 18),
            label: Text(
              start != null ? _formatDateTime(start!) : strings.startTimeLabel,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          second: OutlinedButton.icon(
            onPressed: onPickEnd,
            icon: const Icon(Icons.event_available_rounded, size: 18),
            label: Text(
              end != null ? _formatDateTime(end!) : strings.endTimeLabel,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (hasInvalidRange) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            strings.errInvalidDateRange,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: locationController,
          label: strings.eventLocationLabel,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: AppSpacing.sm),
        TechHubTextField(
          controller: descriptionController,
          label: strings.eventDescriptionLabel,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.done,
          onChanged: (_) => onChanged(),
        ),
      ],
    );
  }
}
