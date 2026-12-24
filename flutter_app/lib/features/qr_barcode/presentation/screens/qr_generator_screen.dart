import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_content_encoder_service.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_generator_provider.dart';
import 'package:techhub_app/features/qr_barcode/presentation/utils/qr_generator_strings.dart';
import 'package:techhub_app/features/qr_barcode/presentation/utils/qr_history_strings.dart';
import 'package:techhub_app/features/qr_barcode/presentation/widgets/qr_business_utility_forms.dart';
import 'package:techhub_app/features/qr_barcode/presentation/widgets/qr_customization_panel.dart';
import 'package:techhub_app/features/qr_barcode/utils/qr_barcode_validators.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Unified offline QR Generator covering all 12 [QrContentType] values with
/// reusable dynamic forms, field-level validation, live preview, capacity
/// checks, en/bn/hi localization, PNG gallery export, sharing, and copy.
class QrGeneratorScreen extends ConsumerStatefulWidget {
  const QrGeneratorScreen({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<QrGeneratorScreen> createState() => _QrGeneratorScreenState();
}

class _QrGeneratorScreenState extends ConsumerState<QrGeneratorScreen> {
  final Map<String, TextEditingController> _controllers = {};

  TextEditingController _ctrl(String key) =>
      _controllers.putIfAbsent(key, TextEditingController.new);

  String _val(String key) => _controllers[key]?.text ?? '';

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    super.dispose();
  }

  void _clearAllControllers() {
    for (final controller in _controllers.values) {
      controller.clear();
    }
  }

  void _clearFields() {
    _clearAllControllers();
    ref.read(qrGeneratorControllerProvider.notifier).reset();
    setState(() {});
  }

  Map<String, String> _collectFields(QrGeneratorState state) {
    return switch (state.selectedType) {
      QrContentType.plainText => {'text': _val('text')},
      QrContentType.websiteUrl => {'url': _val('url')},
      QrContentType.socialProfile => {
        'url': _val('socialUrl'),
        if (state.socialPlatform.isNotEmpty) 'platform': state.socialPlatform,
      },
      QrContentType.wifi => {
        'ssid': _val('ssid'),
        'password': state.wifiSecurity == 'open' ? '' : _val('password'),
        'security': state.wifiSecurity,
        'hidden': state.wifiHidden ? 'true' : 'false',
      },
      QrContentType.vCard => {
        'firstName': _val('firstName'),
        'lastName': _val('lastName'),
        'organization': _val('organization'),
        'title': _val('jobTitle'),
        'phone': _val('phone'),
        'email': _val('email'),
        'website': _val('website'),
        'address': _val('address'),
      },
      QrContentType.upiPayment => {
        'upiId': _val('upiId'),
        'payeeName': _val('payeeName'),
        'amount': _val('amount'),
        'note': _val('upiNote'),
      },
      QrContentType.businessInfo => {
        'organization': _val('businessName'),
        'phone': _val('businessPhone'),
        'email': _val('businessEmail'),
        'website': _val('businessWebsite'),
        'address': _val('businessAddress'),
        'note': _val('businessDescription'),
      },
      QrContentType.phone => {'phone': _val('phone')},
      QrContentType.email => {
        'email': _val('email'),
        'subject': _val('subject'),
        'body': _val('message'),
      },
      QrContentType.sms => {
        'phone': _val('phone'),
        'message': _val('message'),
      },
      QrContentType.geoLocation => {
        'latitude': _val('latitude'),
        'longitude': _val('longitude'),
        'label': _val('placeLabel'),
      },
      QrContentType.calendarEvent => {
        'summary': _val('eventTitle'),
        'location': _val('eventLocation'),
        'description': _val('eventDescription'),
        'start': state.eventStart?.toIso8601String() ?? '',
        'end': state.eventEnd?.toIso8601String() ?? '',
      },
    };
  }

  void _onFieldChanged() {
    final state = ref.read(qrGeneratorControllerProvider);
    if (state.showValidationErrors) {
      setState(() {});
    }
    ref
        .read(qrGeneratorControllerProvider.notifier)
        .updateLivePreview(_collectFields(state));
  }

  Future<void> _pickEventDateTime({required bool isStart}) async {
    final current = isStart
        ? ref.read(qrGeneratorControllerProvider).eventStart
        : ref.read(qrGeneratorControllerProvider).eventEnd;
    final base = current ?? DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    if (time == null || !mounted) return;

    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    final controller = ref.read(qrGeneratorControllerProvider.notifier);
    if (isStart) {
      controller.setEventStart(combined);
    } else {
      controller.setEventEnd(combined);
    }
    _onFieldChanged();
  }

  Future<void> _copyPayload(String payload) async {
    await Clipboard.setData(ClipboardData(text: payload));
    if (!mounted) return;
    _showSnack(AppLocalizations.of(context).copiedToClipboard, isError: false);
  }

  Future<void> _saveQr() async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(qrGeneratorControllerProvider.notifier)
        .saveQr();
    if (!mounted) return;
    switch (result) {
      case ImageSaveSuccess():
        _showSnack(l10n.qrSavedSuccess, isError: false, isSuccess: true);
      case ImageSaveFailure(:final type):
        final msg = switch (type) {
          ImageSaveErrorType.permissionDenied => l10n.imageSavePermissionDenied,
          ImageSaveErrorType.notEnoughSpace => l10n.imageSaveNotEnoughSpace,
          _ => l10n.imageSaveFailed,
        };
        _showSnack(msg, isError: true);
    }
  }

  Future<void> _shareQr() async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(qrGeneratorControllerProvider.notifier)
        .shareQr();
    if (!mounted) return;
    if (result is ImageShareCancelled) {
      _showSnack(l10n.imageShareCancelled, isError: false);
    } else if (result is ImageShareFailure) {
      _showSnack(l10n.imageShareFailed, isError: true);
    }
  }

  void _showSnack(
    String message, {
    required bool isError,
    bool isSuccess = false,
  }) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError
              ? theme.colorScheme.error
              : (isSuccess ? colors.success : null),
          content: Text(
            message,
            style: isError
                ? TextStyle(color: theme.colorScheme.onError)
                : (isSuccess
                      ? TextStyle(color: theme.colorScheme.onPrimary)
                      : null),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final l10n = AppLocalizations.of(context);
    final strings = QrGeneratorStrings.of(context);
    final state = ref.watch(qrGeneratorControllerProvider);
    final controller = ref.read(qrGeneratorControllerProvider.notifier);
    final activePayload = state.activePayload;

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
                  strings.offlineBanner,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              IconButton(
                onPressed: () => context.push(AppRoutes.qrHistory),
                tooltip: QrHistoryStrings.of(context).historyTooltip,
                icon: const Icon(Icons.history_rounded, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.errorMessage != null) ...[
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withValues(alpha: 0.1),
                borderRadius: AppRadii.input,
                border: Border.all(
                  color: theme.colorScheme.error.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TechHubIcon(
                    AppIcons.error,
                    size: 18,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      state.errorMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.selectTypeLabel,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final type in QrGeneratorState.supportedTypes)
                    ChoiceChip(
                      label: Text(strings.typeLabel(type)),
                      selected: state.selectedType == type,
                      onSelected: (_) {
                        if (state.selectedType == type) return;
                        _clearAllControllers();
                        controller.selectType(type);
                        setState(() {});
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _buildDynamicForm(state, controller, strings),
              const SizedBox(height: AppSpacing.xs),
              Text(
                strings.capacityLabel(
                  state.payloadByteCount,
                  QrContentEncoderService.maxPayloadBytes,
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: state.exceedsCapacity
                      ? theme.colorScheme.error
                      : colors.textSecondary,
                ),
                textAlign: TextAlign.end,
              ),
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final genBtn = TechHubPrimaryButton(
                    label: l10n.generateQrAction,
                    svgIcon: AppIcons.qrGenerator,
                    isLoading: state.isGenerating,
                    isExpanded: true,
                    onPressed: state.isGenerating
                        ? null
                        : () {
                            FocusScope.of(context).unfocus();
                            controller.generate(
                              fields: _collectFields(state),
                              toolName: widget.toolName,
                            );
                          },
                  );
                  final clearBtn = TechHubSecondaryButton(
                    label: strings.clearAction,
                    svgIcon: AppIcons.refresh,
                    isExpanded: true,
                    onPressed: state.isGenerating ? null : _clearFields,
                  );
                  if (constraints.maxWidth < 340) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        genBtn,
                        const SizedBox(height: AppSpacing.xs),
                        clearBtn,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(flex: 2, child: genBtn),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: clearBtn),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.livePreviewLabel,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (activePayload != null)
                    TextButton.icon(
                      onPressed: () => _copyPayload(activePayload),
                      icon: const TechHubIcon(AppIcons.copy, size: 16),
                      label: Text(l10n.copyAction),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (activePayload == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Column(
                    children: [
                      Icon(
                        Icons.qr_code_2_rounded,
                        size: 56,
                        color: colors.textSecondary.withValues(alpha: 0.45),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        strings.emptyPreviewHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else ...[
                Center(
                  child: QrPreviewCanvas(
                    payload: activePayload,
                    customization: state.customization,
                    size: 224,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  '${strings.encodedPayloadLabel}:',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                SelectableText(
                  activePayload,
                  style: theme.textTheme.bodySmall,
                ),
                if (state.selectedType == QrContentType.upiPayment) ...[
                  const SizedBox(height: AppSpacing.sm),
                  QrNoticeBanner(
                    icon: Icons.verified_user_outlined,
                    message: strings.upiDisclaimer,
                    isWarning: true,
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TechHubPrimaryButton(
                        label: strings.saveFormatAction(
                          state.customization.exportFormat.label,
                        ),
                        svgIcon: AppIcons.download,
                        isLoading: state.isExporting,
                        isExpanded: true,
                        onPressed: state.isExporting ? null : _saveQr,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TechHubSecondaryButton(
                        label: strings.shareFormatAction(
                          state.customization.exportFormat.label,
                        ),
                        svgIcon: AppIcons.share,
                        isExpanded: true,
                        onPressed: state.isExporting ? null : _shareQr,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        QrCustomizationPanel(strings: strings),
        SizedBox(height: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg),
      ],
    );
  }

  Widget _buildDynamicForm(
    QrGeneratorState state,
    QrGeneratorController controller,
    QrGeneratorStrings s,
  ) {
    final showErr = state.showValidationErrors;

    return switch (state.selectedType) {
      QrContentType.plainText => TechHubTextField(
        controller: _ctrl('text'),
        label: s.textLabel,
        hintText: s.textHint,
        errorText: (showErr && _val('text').trim().isEmpty)
            ? s.errRequired
            : null,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.done,
        onChanged: (_) => _onFieldChanged(),
      ),

      QrContentType.websiteUrl => TechHubTextField(
        controller: _ctrl('url'),
        label: s.urlLabel,
        hintText: s.urlHint,
        errorText:
            (showErr &&
                QrBarcodeValidators.parseNormalizedWebUrl(_val('url')) == null)
            ? s.errInvalidUrl
            : null,
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.done,
        onChanged: (_) => _onFieldChanged(),
      ),

      QrContentType.wifi => QrWifiForm(
        strings: s,
        ssidController: _ctrl('ssid'),
        passwordController: _ctrl('password'),
        security: state.wifiSecurity,
        isHidden: state.wifiHidden,
        obscurePassword: state.obscureWifiPassword,
        showErrors: showErr,
        onSecurityChanged: (sec) {
          if (sec == 'open') {
            _controllers['password']?.clear();
          }
          controller.setWifiSecurity(sec);
          _onFieldChanged();
        },
        onHiddenChanged: (hidden) {
          controller.setWifiHidden(hidden);
          _onFieldChanged();
        },
        onToggleObscurePassword: controller.toggleObscureWifiPassword,
        onChanged: _onFieldChanged,
      ),

      QrContentType.vCard => QrVCardForm(
        strings: s,
        firstNameController: _ctrl('firstName'),
        lastNameController: _ctrl('lastName'),
        orgController: _ctrl('organization'),
        titleController: _ctrl('jobTitle'),
        phoneController: _ctrl('phone'),
        emailController: _ctrl('email'),
        websiteController: _ctrl('website'),
        addressController: _ctrl('address'),
        showErrors: showErr,
        onChanged: _onFieldChanged,
      ),

      QrContentType.upiPayment => QrUpiPaymentForm(
        strings: s,
        upiIdController: _ctrl('upiId'),
        payeeNameController: _ctrl('payeeName'),
        amountController: _ctrl('amount'),
        noteController: _ctrl('upiNote'),
        showErrors: showErr,
        onChanged: _onFieldChanged,
      ),

      QrContentType.businessInfo => QrBusinessForm(
        strings: s,
        businessNameController: _ctrl('businessName'),
        phoneController: _ctrl('businessPhone'),
        emailController: _ctrl('businessEmail'),
        websiteController: _ctrl('businessWebsite'),
        addressController: _ctrl('businessAddress'),
        descriptionController: _ctrl('businessDescription'),
        showErrors: showErr,
        onChanged: _onFieldChanged,
      ),

      QrContentType.socialProfile => QrSocialProfileForm(
        strings: s,
        urlController: _ctrl('socialUrl'),
        selectedPlatform: state.socialPlatform,
        showErrors: showErr,
        onPlatformSelected: (platform) {
          controller.setSocialPlatform(platform);
          _onFieldChanged();
        },
        onChanged: _onFieldChanged,
      ),

      QrContentType.calendarEvent => QrCalendarEventForm(
        strings: s,
        titleController: _ctrl('eventTitle'),
        locationController: _ctrl('eventLocation'),
        descriptionController: _ctrl('eventDescription'),
        start: state.eventStart,
        end: state.eventEnd,
        showErrors: showErr,
        onPickStart: () => _pickEventDateTime(isStart: true),
        onPickEnd: () => _pickEventDateTime(isStart: false),
        onChanged: _onFieldChanged,
      ),

      QrContentType.phone => TechHubTextField(
        controller: _ctrl('phone'),
        label: s.phoneLabel,
        hintText: s.phoneHint,
        errorText: (showErr && !QrBarcodeValidators.isValidPhone(_val('phone')))
            ? s.errInvalidPhone
            : null,
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.done,
        onChanged: (_) => _onFieldChanged(),
      ),

      QrContentType.email => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TechHubTextField(
            controller: _ctrl('email'),
            label: s.emailLabel,
            hintText: s.emailHint,
            errorText:
                (showErr && !QrBarcodeValidators.isValidEmail(_val('email')))
                ? s.errInvalidEmail
                : null,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _onFieldChanged(),
          ),
          const SizedBox(height: AppSpacing.sm),
          TechHubTextField(
            controller: _ctrl('subject'),
            label: s.subjectLabel,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _onFieldChanged(),
          ),
          const SizedBox(height: AppSpacing.sm),
          TechHubTextField(
            controller: _ctrl('message'),
            label: s.messageLabel,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.done,
            onChanged: (_) => _onFieldChanged(),
          ),
        ],
      ),

      QrContentType.sms => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TechHubTextField(
            controller: _ctrl('phone'),
            label: s.phoneLabel,
            hintText: s.phoneHint,
            errorText:
                (showErr && !QrBarcodeValidators.isValidPhone(_val('phone')))
                ? s.errInvalidPhone
                : null,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _onFieldChanged(),
          ),
          const SizedBox(height: AppSpacing.sm),
          TechHubTextField(
            controller: _ctrl('message'),
            label: s.messageLabel,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.done,
            onChanged: (_) => _onFieldChanged(),
          ),
        ],
      ),

      QrContentType.geoLocation => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TechHubTextField(
                  controller: _ctrl('latitude'),
                  label: s.latLabel,
                  hintText: s.latHint,
                  errorText:
                      (showErr &&
                          !QrBarcodeValidators.isValidLatitude(
                            double.tryParse(_val('latitude').trim()),
                          ))
                      ? s.errInvalidLat
                      : null,
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _onFieldChanged(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TechHubTextField(
                  controller: _ctrl('longitude'),
                  label: s.lngLabel,
                  hintText: s.lngHint,
                  errorText:
                      (showErr &&
                          !QrBarcodeValidators.isValidLongitude(
                            double.tryParse(_val('longitude').trim()),
                          ))
                      ? s.errInvalidLng
                      : null,
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _onFieldChanged(),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TechHubTextField(
            controller: _ctrl('placeLabel'),
            label: s.locationNameLabel,
            textInputAction: TextInputAction.done,
            onChanged: (_) => _onFieldChanged(),
          ),
        ],
      ),
    };
  }
}
