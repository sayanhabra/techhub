import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Gate wrapper shown if a protected route is opened while session restoration
/// is still in progress.
class AuthGateScreen extends ConsumerWidget {
  const AuthGateScreen({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final l10n = AppLocalizations.of(context);

    if (authState.isInitializing) {
      return Scaffold(
        body: SafeArea(child: TechHubLoadingIndicator(label: l10n.loading)),
      );
    }

    return child;
  }
}
