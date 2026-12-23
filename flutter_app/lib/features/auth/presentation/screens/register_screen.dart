import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/auth/presentation/widgets/auth_form_helpers.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Registration screen strictly aligned with FastAPI `RegisterRequest`.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.redirectTo});

  final String? redirectTo;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _acceptedTerms = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    final isFormValid = form != null && form.validate();

    if (!_acceptedTerms) {
      setState(() => _showTermsError = true);
    }

    if (!isFormValid || !_acceptedTerms) return;

    await ref
        .read(authControllerProvider.notifier)
        .register(
          email: _emailController.text,
          password: _passwordController.text,
          fullName: _fullNameController.text,
        );
  }

  void _openLogin() {
    ref.read(authControllerProvider.notifier).clearError();
    final uri = Uri(
      path: AppRoutes.login,
      queryParameters: widget.redirectTo != null
          ? {'redirect': widget.redirectTo!}
          : null,
    );
    context.go(uri.toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final errorMessage = AuthFormValidators.resolveErrorMessage(
      authState,
      l10n,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createAccount)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthBrandHeader(
                      title: l10n.createAccount,
                      subtitle: l10n.registerSubtitle,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (errorMessage != null) ...[
                      AuthErrorBanner(message: errorMessage),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    TechHubCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TechHubTextField(
                            controller: _fullNameController,
                            label: l10n.fullNameLabel,
                            hintText: l10n.fullNameHint,
                            prefixIcon: Icons.person_outline_rounded,
                            prefixSvgIcon: AppIcons.user,
                            textInputAction: TextInputAction.next,
                            enabled: !authState.isLoading,
                            validator: (v) =>
                                AuthFormValidators.validateFullName(v, l10n),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TechHubTextField(
                            controller: _emailController,
                            label: l10n.emailLabel,
                            hintText: l10n.emailHint,
                            prefixIcon: Icons.email_outlined,
                            prefixSvgIcon: AppIcons.email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            enabled: !authState.isLoading,
                            validator: (v) =>
                                AuthFormValidators.validateEmail(v, l10n),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AuthPasswordField(
                            controller: _passwordController,
                            label: l10n.passwordLabel,
                            hintText: l10n.passwordHint,
                            textInputAction: TextInputAction.next,
                            enabled: !authState.isLoading,
                            validator: (v) =>
                                AuthFormValidators.validateRegistrationPassword(
                                  v,
                                  l10n,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AuthPasswordField(
                            controller: _confirmPasswordController,
                            label: l10n.confirmPasswordLabel,
                            hintText: l10n.confirmPasswordHint,
                            enabled: !authState.isLoading,
                            validator: (v) =>
                                AuthFormValidators.validateConfirmPassword(
                                  v,
                                  _passwordController.text,
                                  l10n,
                                ),
                            onSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          CheckboxListTile(
                            value: _acceptedTerms,
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              l10n.agreeTermsLabel,
                              style: theme.textTheme.bodySmall,
                            ),
                            onChanged: authState.isLoading
                                ? null
                                : (checked) {
                                    setState(() {
                                      _acceptedTerms = checked ?? false;
                                      if (_acceptedTerms) {
                                        _showTermsError = false;
                                      }
                                    });
                                  },
                          ),
                          if (_showTermsError)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xs,
                              ),
                              child: Text(
                                l10n.mustAgreeTerms,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                          Wrap(
                            spacing: AppSpacing.sm,
                            children: [
                              TextButton(
                                onPressed: () =>
                                    context.push(AppRoutes.termsAndConditions),
                                child: Text(l10n.termsAndConditions),
                              ),
                              TextButton(
                                onPressed: () =>
                                    context.push(AppRoutes.privacyPolicy),
                                child: Text(l10n.privacyPolicy),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TechHubPrimaryButton(
                            label: l10n.createAccount,
                            icon: Icons.person_add_alt_1_rounded,
                            svgIcon: AppIcons.user,
                            isLoading: authState.isLoading,
                            isExpanded: true,
                            onPressed: authState.isLoading ? null : _submit,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextButton(
                      onPressed: authState.isLoading ? null : _openLogin,
                      child: Text(l10n.alreadyHaveAccount),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TechHubSecondaryButton(
                      label: l10n.continueAsGuest,
                      isExpanded: true,
                      onPressed: authState.isLoading
                          ? null
                          : () {
                              ref
                                  .read(authControllerProvider.notifier)
                                  .clearError();
                              context.go(AppRoutes.home);
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
