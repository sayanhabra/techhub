import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/domain/models/image_to_pdf_config.dart';

/// Basic and Advanced PDF page configuration controls for Images to PDF.
class PdfPageSettings extends StatefulWidget {
  const PdfPageSettings({
    super.key,
    required this.config,
    required this.isLocked,
    required this.onChanged,
  });

  final ImageToPdfConfig config;
  final bool isLocked;
  final ValueChanged<ImageToPdfConfig> onChanged;

  @override
  State<PdfPageSettings> createState() => _PdfPageSettingsState();
}

class _PdfPageSettingsState extends State<PdfPageSettings> {
  late final TextEditingController _fileNameController;

  @override
  void initState() {
    super.initState();
    _fileNameController = TextEditingController(
      text: widget.config.outputFileName,
    );
  }

  @override
  void didUpdateWidget(covariant PdfPageSettings oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.config.outputFileName != _fileNameController.text) {
      _fileNameController.text = widget.config.outputFileName;
    }
  }

  @override
  void dispose() {
    _fileNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = widget.config;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Basic Options',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Page Size',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final entry in const [
                (PdfPageSizeOption.a4, 'A4'),
                (PdfPageSizeOption.a3, 'A3'),
                (PdfPageSizeOption.letter, 'Letter'),
                (PdfPageSizeOption.legal, 'Legal'),
                (PdfPageSizeOption.original, 'Original'),
              ])
                ChoiceChip(
                  label: Text(entry.$2),
                  selected: config.pageSize == entry.$1,
                  onSelected: widget.isLocked
                      ? null
                      : (_) => widget.onChanged(
                          config.copyWith(pageSize: entry.$1),
                        ),
                ),
            ],
          ),
          if (config.pageSize != PdfPageSizeOption.original) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Orientation',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final entry in const [
                  (PdfPageOrientationOption.auto, 'Auto'),
                  (PdfPageOrientationOption.portrait, 'Portrait'),
                  (PdfPageOrientationOption.landscape, 'Landscape'),
                ])
                  ChoiceChip(
                    label: Text(entry.$2),
                    selected: config.orientation == entry.$1,
                    onSelected: widget.isLocked
                        ? null
                        : (_) => widget.onChanged(
                            config.copyWith(orientation: entry.$1),
                          ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            'Image Fitting',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final entry in const [
                (PdfImageFitOption.fitInside, 'Fit Inside'),
                (PdfImageFitOption.fillPage, 'Fill Page'),
                (PdfImageFitOption.originalAspect, 'Original Aspect'),
              ])
                ChoiceChip(
                  label: Text(entry.$2),
                  selected: config.fitMode == entry.$1,
                  onSelected: widget.isLocked
                      ? null
                      : (_) => widget.onChanged(
                          config.copyWith(fitMode: entry.$1),
                        ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
            title: Text(
              'Advanced Options',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Margins',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final entry in const [
                    (PdfMarginOption.none, 'None'),
                    (PdfMarginOption.small, 'Small'),
                    (PdfMarginOption.medium, 'Medium'),
                    (PdfMarginOption.custom, 'Custom'),
                  ])
                    ChoiceChip(
                      label: Text(entry.$2),
                      selected: config.marginOption == entry.$1,
                      onSelected: widget.isLocked
                          ? null
                          : (_) => widget.onChanged(
                              config.copyWith(marginOption: entry.$1),
                            ),
                    ),
                ],
              ),
              if (config.marginOption == PdfMarginOption.custom) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Margin Size', style: theme.textTheme.bodySmall),
                    Text('${config.customMarginPt.round()} pt'),
                  ],
                ),
                Slider.adaptive(
                  value: config.customMarginPt.clamp(0, 72),
                  min: 0,
                  max: 72,
                  divisions: 12,
                  label: '${config.customMarginPt.round()} pt',
                  onChanged: widget.isLocked
                      ? null
                      : (v) => widget.onChanged(
                          config.copyWith(customMarginPt: v.roundToDouble()),
                        ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Image Quality',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final entry in const [
                    (PdfImageQualityOption.low, 'Low'),
                    (PdfImageQualityOption.medium, 'Medium'),
                    (PdfImageQualityOption.high, 'High'),
                  ])
                    ChoiceChip(
                      label: Text(entry.$2),
                      selected: config.quality == entry.$1,
                      onSelected: widget.isLocked
                          ? null
                          : (_) => widget.onChanged(
                              config.copyWith(quality: entry.$1),
                            ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Balances image sharpness against PDF output size without guaranteeing an exact byte limit.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TechHubTextField(
                controller: _fileNameController,
                label: 'Output Filename (Optional)',
                hintText: 'TechHub_Images_to_PDF_...',
                onChanged: widget.isLocked
                    ? null
                    : (val) => widget.onChanged(
                        config.copyWith(outputFileName: val),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
