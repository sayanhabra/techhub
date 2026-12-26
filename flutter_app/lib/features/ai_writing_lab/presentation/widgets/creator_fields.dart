import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

const creatorTools = {
  'product_description',
  'blog_outline',
  'youtube_metadata',
};

/// A text-only handoff. Callers can prefill a product or propose an editorial topic.
class CreatorBrief {
  const CreatorBrief.product({
    required this.topic,
    this.category = '',
    this.features = '',
    this.specifications = '',
    this.audience = '',
    this.platform = '',
  }) : toolId = 'product_description';
  const CreatorBrief.topic({
    required this.topic,
    required bool video,
    this.audience = '',
  }) : toolId = video ? 'youtube_metadata' : 'blog_outline',
       category = '',
       features = '',
       specifications = '',
       platform = '';
  final String toolId,
      topic,
      category,
      features,
      specifications,
      audience,
      platform;
  Map<String, String> get values => <String, String>{
    'category': category.trim(),
    'features': features.trim(),
    'specifications': specifications.trim(),
    'audience': audience.trim(),
    'platform': platform.trim(),
  }..removeWhere((k, v) => v.isEmpty);
}

class CreatorFields extends StatelessWidget {
  const CreatorFields({
    super.key,
    required this.id,
    required this.enabled,
    required this.values,
    required this.update,
  });
  final String id;
  final bool enabled;
  final Map<String, String> values;
  final void Function(String, String) update;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final product = id == 'product_description';
    final video = id == 'youtube_metadata';
    final fields = {
      if (product) ...{
        'category': l.creatorCategory,
        'features': l.creatorFeatures,
        'specifications': l.creatorSpecs,
      },
      'audience': l.marketAudience,
      if (product) 'platform': l.creatorPlatform,
    };
    final styles = video
        ? {
            'tutorial': l.creatorTutorial,
            'vlog': l.creatorVlog,
            'review': l.creatorReview,
            'explainer': l.creatorExplainer,
            'interview': l.creatorInterview,
          }
        : {
            'how_to': l.creatorHow,
            'educational': l.creatorEducational,
            'list': l.creatorList,
            'opinion': l.creatorOpinion,
            'story': l.creatorStory,
          };
    return Column(
      children: [
        for (final field in fields.entries)
          TextFormField(
            key: ValueKey(field.key),
            initialValue: values[field.key],
            enabled: enabled,
            maxLength: 300,
            minLines: field.key == 'features' ? 2 : 1,
            maxLines: const {'features', 'specifications'}.contains(field.key)
                ? 5
                : 1,
            decoration: InputDecoration(
              labelText: field.value,
              errorText: (values[field.key]?.runes.length ?? 0) > 300
                  ? l.writingInvalid
                  : null,
            ),
            onChanged: (v) => update(field.key, v.trim()),
          ),
        if (!product)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: DropdownButtonFormField<String>(
              initialValue: values['style'] ?? styles.keys.first,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: video ? l.creatorVideoStyle : l.creatorStyle,
              ),
              items: [
                for (final style in styles.entries)
                  DropdownMenuItem(value: style.key, child: Text(style.value)),
              ],
              onChanged: enabled ? (v) => update('style', v!) : null,
            ),
          ),
      ],
    );
  }
}
