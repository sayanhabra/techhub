import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_interaction_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_providers.dart';
import 'package:techhub_app/features/daily_vibe/presentation/utils/daily_vibe_strings.dart';

/// Full DailyVibe quote detail screen supporting copy, share, favorite,
/// local draft handoff to designer, and real backend quote reporting.
class DailyVibeQuoteDetailScreen extends ConsumerStatefulWidget {
  const DailyVibeQuoteDetailScreen({
    super.key,
    required this.quoteId,
    this.initialQuote,
  });

  final String quoteId;
  final Quote? initialQuote;

  @override
  ConsumerState<DailyVibeQuoteDetailScreen> createState() =>
      _DailyVibeQuoteDetailScreenState();
}

class _DailyVibeQuoteDetailScreenState
    extends ConsumerState<DailyVibeQuoteDetailScreen> {
  Quote? _quote;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _quote = widget.initialQuote;
    if (_quote == null) {
      Future.microtask(_loadQuote);
    } else {
      Future.microtask(() {
        ref.read(dailyVibeHistoryProvider.notifier).recordViewed(_quote!);
      });
    }
  }

  Future<void> _loadQuote() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final fetched = await ref
          .read(dailyVibeRepositoryProvider)
          .fetchQuoteById(widget.quoteId);
      if (!mounted) return;
      if (fetched != null) {
        await ref.read(dailyVibeHistoryProvider.notifier).recordViewed(fetched);
      }
      setState(() {
        _quote = fetched;
        _loading = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.toString();
      });
    }
  }

  Future<void> _reportQuote(Quote quote, DailyVibeStrings s) async {
    QuoteReportReason reason = QuoteReportReason.inappropriate;
    final detailsController = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(s.reportTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final r in QuoteReportReason.values)
                    ChoiceChip(
                      label: Text(s.reportReasonLabel(r)),
                      selected: reason == r,
                      onSelected: (_) => setDialogState(() => reason = r),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: detailsController,
                maxLength: 500,
                decoration: InputDecoration(hintText: s.reportDetailsHint),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(s.cancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(s.submitAction),
            ),
          ],
        ),
      ),
    );
    final details = detailsController.text.trim();
    detailsController.dispose();

    if (submitted != true || !mounted) return;
    try {
      await ref
          .read(dailyVibeRepositoryProvider)
          .reportQuote(
            QuoteReport(
              quoteId: quote.id,
              reason: reason,
              details: details.isEmpty ? null : details,
            ),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(s.reportSubmitted)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(s.reportFailed)));
    }
  }

  Future<void> _openDesignerNotice(Quote quote, DailyVibeStrings s) async {
    context.push(AppRoutes.dailyVibeDesigner, extra: quote);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final prefs = ref.watch(dailyVibePreferencesProvider);
    final s = DailyVibeStrings.forLanguage(prefs.selectedLanguage);
    final favorites = ref.watch(dailyVibeFavoritesProvider).value ?? [];
    final quote = _quote;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(s.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (quote == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.title)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error ?? s.emptyFeedTitle),
              const SizedBox(height: AppSpacing.sm),
              FilledButton(onPressed: _loadQuote, child: Text(s.retryAction)),
            ],
          ),
        ),
      );
    }

    final isFavorite = favorites.any((q) => q.id == quote.id);
    final hasAuthor =
        quote.authorName != null && quote.authorName!.trim().isNotEmpty;
    final shareText = hasAuthor
        ? '${quote.text}\n— ${quote.authorName!.trim()}'
        : quote.text;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.title),
        actions: [
          IconButton(
            onPressed: () => _reportQuote(quote, s),
            tooltip: s.reportAction,
            icon: const Icon(Icons.flag_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadii.largeCard,
              boxShadow: AppShadows.card(theme.brightness),
            ),
            child: TechHubCard(
              backgroundColor: colors.elevatedSurface,
              borderColor: AppModuleColors.of(
                AppModule.dailyVibe,
              ).border(theme.brightness),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    children: [
                      TechHubBadge(
                        label: quote.categoryName,
                        variant: TechHubBadgeVariant.module,
                        module: AppModule.dailyVibe,
                      ),
                      TechHubBadge(
                        label: quote.language.nativeLabel,
                        variant: TechHubBadgeVariant.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SelectableText(
                    quote.text,
                    style: theme.textTheme.headlineSmall?.copyWith(height: 1.55),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    hasAuthor
                        ? '— ${quote.authorName!.trim()}'
                        : s.unattributedLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              FilledButton.icon(
                onPressed: () =>
                    ref.read(dailyVibeFavoritesProvider.notifier).toggle(quote),
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_outline_rounded,
                  size: 18,
                ),
                label: Text(s.favoritesAction),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: shareText));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(s.copiedFeedback)));
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(s.copyAction),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    SharePlus.instance.share(ShareParams(text: shareText)),
                icon: const Icon(Icons.share_rounded, size: 18),
                label: Text(s.shareAction),
              ),
              OutlinedButton.icon(
                onPressed: () => _openDesignerNotice(quote, s),
                icon: const Icon(Icons.brush_outlined, size: 18),
                label: Text(s.designerAction),
              ),
              TextButton.icon(
                onPressed: () => _reportQuote(quote, s),
                icon: const Icon(Icons.flag_outlined, size: 18),
                label: Text(s.reportAction),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
