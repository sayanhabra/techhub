import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Pure-Dart geometric center crop helper (no AI subject detection claimed).
Uint8List cropImageToAspectRatio(Uint8List bytes, double targetRatio) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const FormatException('Invalid image');

  final currentRatio = decoded.width / decoded.height;
  int cropW = decoded.width;
  int cropH = decoded.height;

  if (currentRatio > targetRatio) {
    cropW = (decoded.height * targetRatio).round().clamp(1, decoded.width);
  } else {
    cropH = (decoded.width / targetRatio).round().clamp(1, decoded.height);
  }

  final x = ((decoded.width - cropW) / 2).round();
  final y = ((decoded.height - cropH) / 2).round();
  final cropped = img.copyCrop(decoded, x: x, y: y, width: cropW, height: cropH);
  return Uint8List.fromList(img.encodePng(cropped));
}

class _CropPreset {
  const _CropPreset(this.label, this.ratio);
  final String label;
  final double ratio;
}

/// On-device Social Crop Advisor (0 AI credits, center-balanced geometric crop).
class VisionSocialCropScreen extends ConsumerStatefulWidget {
  const VisionSocialCropScreen({super.key});

  @override
  ConsumerState<VisionSocialCropScreen> createState() =>
      _VisionSocialCropScreenState();
}

class _VisionSocialCropScreenState
    extends ConsumerState<VisionSocialCropScreen> {
  static const _presets = <_CropPreset>[
    _CropPreset('IG 1:1', 1.0),
    _CropPreset('IG 4:5', 4 / 5),
    _CropPreset('IG 1.91:1', 1.91),
    _CropPreset('FB 1.2:1', 1.2),
    _CropPreset('WA 9:16', 9 / 16),
  ];

  String? _imagePath;
  Uint8List? _previewBytes;
  double _ratio = 1.0;
  bool _processing = false;
  String? _error;

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.pickFiles(type: FileType.image);
      if (result.isEmpty) return;
      final path = result.first.path;
      if (path == null) return;
      setState(() {
        _imagePath = path;
        _error = null;
      });
      await _applyCrop();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _applyCrop() async {
    final path = _imagePath;
    if (path == null) return;
    setState(() {
      _processing = true;
      _error = null;
    });
    try {
      final bytes = await File(path).readAsBytes();
      final out = cropImageToAspectRatio(bytes, _ratio);
      if (mounted) {
        setState(() {
          _previewBytes = out;
          _processing = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _processing = false;
          _error = 'Could not crop image.';
        });
      }
    }
  }

  Future<void> _save() async {
    final out = _previewBytes;
    if (out == null) return;
    await FilePicker.saveFile(
      fileName: 'crop_${DateTime.now().millisecondsSinceEpoch}.png',
      mimeType: 'image/png',
      bytes: out,
    );
  }

  Future<void> _share() async {
    final out = _previewBytes;
    if (out == null) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(out, mimeType: 'image/png', name: 'crop.png')],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.visionToolCropAdvisorTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TechHubCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        FilledButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(l10n.visionPickGallery),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final preset in _presets)
                          ChoiceChip(
                            label: Text(preset.label),
                            selected: (_ratio - preset.ratio).abs() < 0.01,
                            onSelected: (_) {
                              setState(() => _ratio = preset.ratio);
                              if (_imagePath != null) _applyCrop();
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Text('Custom: ${_ratio.toStringAsFixed(2)}'),
                        Expanded(
                          child: Slider(
                            min: 0.5,
                            max: 2.4,
                            value: _ratio.clamp(0.5, 2.4),
                            onChanged: (v) {
                              setState(() => _ratio = v);
                              if (_imagePath != null) _applyCrop();
                            },
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Center-balanced geometric crop · 0 AI credits (no AI subject detection).',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              if (_processing)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                TechHubCard(
                  backgroundColor: theme.colorScheme.errorContainer,
                  child: Text(_error!),
                ),
              ],
              if (_previewBytes != null) ...[
                const SizedBox(height: AppSpacing.md),
                TechHubCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          _previewBytes!,
                          height: 260,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: _save,
                            icon: const Icon(Icons.download_rounded, size: 18),
                            label: Text(l10n.visionDownloadAction),
                          ),
                          OutlinedButton.icon(
                            onPressed: _share,
                            icon: const Icon(Icons.share_outlined, size: 18),
                            label: Text(l10n.shareAction),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
