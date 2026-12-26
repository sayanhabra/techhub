import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../data/writing_catalog.dart';
import '../providers/writing_dashboard_provider.dart';
import 'improvement_workspace.dart';

/// Call only in response to a user action. The editor owns an in-memory copy.
/// Only the catalog and balance are fetched before Generate.
Future<void> openSummaryEditor(
  BuildContext context,
  WidgetRef ref,
  String text,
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
              catalog.value?.enabled.contains('text_summarizer') == true) {
            final tool = writingCatalog(
              l,
              catalog.value!.costs,
            ).firstWhere((t) => t.id == 'text_summarizer');
            return ImprovementWorkspace(tool: tool, initialText: text);
          }
          return Scaffold(
            appBar: AppBar(title: Text(l.writingTextSummarizer)),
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
