import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_providers.dart';
import 'package:techhub_app/features/daily_vibe/presentation/utils/daily_vibe_strings.dart';

/// Local-only first-time language & category preference picker.
/// Never requires account registration or login.
class DailyVibeOnboardingSheet extends ConsumerStatefulWidget {
  const DailyVibeOnboardingSheet({super.key});

  @override
  ConsumerState<DailyVibeOnboardingSheet> createState() =>
      _DailyVibeOnboardingSheetState();
}

class _DailyVibeOnboardingSheetState
    extends ConsumerState<DailyVibeOnboardingSheet> {
  late QuoteLanguage _language;
  late Set<String> _selectedCategories;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(dailyVibePreferencesProvider);
    _language = prefs.selectedLanguage;
    _selectedCategories = Set<String>.from(prefs.selectedCategories);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = DailyVibeStrings.forLanguage(_language);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.preferencesTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              s.preferencesSubtitle,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              s.languageLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final lang in QuoteLanguage.values)
                  ChoiceChip(
                    label: Text(lang.nativeLabel),
                    selected: _language == lang,
                    onSelected: (_) => setState(() => _language = lang),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              s.favoriteCategoriesLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final cat in QuoteCategorySlug.values)
                  FilterChip(
                    label: Text(cat.defaultLabel),
                    selected: _selectedCategories.contains(cat.slug),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedCategories.add(cat.slug);
                        } else {
                          _selectedCategories.remove(cat.slug);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () async {
                await ref
                    .read(dailyVibePreferencesProvider.notifier)
                    .completeOnboarding(
                      language: _language,
                      categories: _selectedCategories.toList(growable: false),
                    );
                if (context.mounted) Navigator.of(context).pop();
              },
              child: Text(s.savePreferencesAction),
            ),
          ],
        ),
      ),
    );
  }
}
