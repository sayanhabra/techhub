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

/// Email & password login screen integrated with FastAPI `/api/v1/auth/login`.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.redirectTo});

  final String? redirectTo;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    await ref
        .read(authControllerProvider.notifier)
        .login(
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  void _openRegister() {
    ref.read(authControllerProvider.notifier).clearError();
    final uri = Uri(
      path: AppRoutes.register,
      queryParameters: widget.redirectTo != null
          ? {'redirect': widget.redirectTo!}
          : null,
    );
    context.go(uri.toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authControllerProvider);
    final errorMessage = AuthFormValidators.resolveErrorMessage(
      authState,
      l10n,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.signIn)),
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
                      title: l10n.welcomeBackAuth,
                      subtitle: l10n.loginSubtitle,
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
                            enabled: !authState.isLoading,
                            validator: (v) =>
                                AuthFormValidators.validateLoginPassword(
                                  v,
                                  l10n,
                                ),
                            onSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          TechHubPrimaryButton(
                            label: l10n.signIn,
                            icon: Icons.login_rounded,
                            svgIcon: AppIcons.secureLogin,
                            isLoading: authState.isLoading,
                            isExpanded: true,
                            onPressed: authState.isLoading ? null : _submit,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextButton(
                      onPressed: authState.isLoading ? null : _openRegister,
                      child: Text(l10n.noAccountYet),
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
