import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../data/writing_catalog.dart';
import '../providers/writing_dashboard_provider.dart';
import 'creator_fields.dart';
import 'writing_workspace.dart';
export 'creator_fields.dart' show CreatorBrief;

/// Invoke from a user action with reviewed text. No files or images are read.
/// Only Generate submits the edited brief.
Future<void> openCreatorBrief(
  BuildContext context,
  WidgetRef ref,
  CreatorBrief brief,
) async {
  final owner = ref.read(authControllerProvider).user?.id;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => Dialog.fullscreen(
      child: Consumer(
        builder: (context, ref, _) {
          final l = AppLocalizations.of(context);
          final account = ref.watch(
            authControllerProvider.select((s) => s.user?.id),
          );
          final catalog = ref.watch(writingDashboardProvider);
          if (owner == account &&
              catalog.value?.enabled.contains(brief.toolId) == true) {
            final tool = writingCatalog(
              l,
              catalog.value!.costs,
            ).firstWhere((t) => t.id == brief.toolId);
            return WritingWorkspace(tool: tool, brief: brief);
          }
          return Scaffold(
            appBar: AppBar(title: Text(l.writingTitle)),
            body: Center(
              child: catalog.isLoading
                  ? const CircularProgressIndicator()
                  : Text(
                      owner != account
                          ? l.writingLogin
                          : catalog.hasError
                          ? l.writingOffline
                          : l.writingSoon,
                    ),
            ),
          );
        },
      ),
    ),
  );
}
