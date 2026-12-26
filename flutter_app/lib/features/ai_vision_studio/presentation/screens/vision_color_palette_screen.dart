import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_history_item.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/providers/vision_history_providers.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Pure-Dart deterministic color swatch extracted from an image.
@immutable
class VisionColorSwatch {
  const VisionColorSwatch({required this.r, required this.g, required this.b});

  final int r;
  final int g;
  final int b;

  Color get color => Color.fromARGB(255, r, g, b);
  String get hex =>
      '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}'
          .toUpperCase();
  String get rgb => 'RGB($r, $g, $b)';
}

/// Deterministic local dominant color extractor (skips transparent pixels, 0 AI credits).
List<VisionColorSwatch> extractDominantColorsFromBytes(
  Uint8List bytes, {
  int maxColors = 6,
}) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return const [];

  final sampleStep = (decoded.width * decoded.height > 20000) ? 4 : 1;
  final buckets = <int, List<int>>{};

  for (var y = 0; y < decoded.height; y += sampleStep) {
    for (var x = 0; x < decoded.width; x += sampleStep) {
      final pixel = decoded.getPixel(x, y);
      if (pixel.a < 128) continue; // Ignore transparent pixels.
      final r = pixel.r.toInt();
      final g = pixel.g.toInt();
      final b = pixel.b.toInt();
      // 32-level quantization bucket per channel.
      final key = ((r >> 3) << 10) | ((g >> 3) << 5) | (b >> 3);
      final acc = buckets.putIfAbsent(key, () => [0, 0, 0, 0]);
      acc[0] += 1;
      acc[1] += r;
      acc[2] += g;
      acc[3] += b;
    }
  }

  final sorted = buckets.values.toList()
    ..sort((a, b) => b[0].compareTo(a[0]));

  return sorted.take(maxColors.clamp(1, 12)).map((acc) {
    final count = acc[0];
    return VisionColorSwatch(
      r: (acc[1] / count).round().clamp(0, 255),
      g: (acc[2] / count).round().clamp(0, 255),
      b: (acc[3] / count).round().clamp(0, 255),
    );
  }).toList(growable: false);
}

/// On-device Color Palette Extractor screen (0 AI credits, no cloud upload).
class VisionColorPaletteScreen extends ConsumerStatefulWidget {
  const VisionColorPaletteScreen({super.key});

  @override
  ConsumerState<VisionColorPaletteScreen> createState() =>
      _VisionColorPaletteScreenState();
}

class _VisionColorPaletteScreenState
    extends ConsumerState<VisionColorPaletteScreen> {
  String? _imagePath;
  List<VisionColorSwatch> _swatches = const [];
  int _colorCount = 6;
  bool _loading = false;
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
      await _extract();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _extract() async {
    final path = _imagePath;
    if (path == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bytes = await File(path).readAsBytes();
      final result = extractDominantColorsFromBytes(
        bytes,
        maxColors: _colorCount,
      );
      if (mounted) {
        setState(() {
          _swatches = result;
          _loading = false;
          if (result.isEmpty) {
            _error = 'No opaque colors found in image.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Could not decode image.';
        });
      }
    }
  }

  String _paletteText() =>
      _swatches.map((s) => '${s.hex}  ${s.rgb}').join('\n');

  Future<void> _copy(String text) async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.copiedToClipboard),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _saveHistory() async {
    if (_swatches.isEmpty) return;
    final owner = ref.read(visionHistoryOwnerProvider);
    await ref.read(visionHistoryControllerProvider.notifier).save(
          VisionHistoryItem(
            id: 'palette_${DateTime.now().millisecondsSinceEpoch}',
            toolId: 'color_palette_extractor',
            title: AppLocalizations.of(context).visionToolPaletteTitle,
            createdAt: DateTime.now().toUtc(),
            resultType: VisionResultType.analysis,
            status: VisionHistoryStatus.completed,
            ownerUserId: owner,
            textPreview: _paletteText(),
            metadata: {'mode': 'local_only', 'colors': '${_swatches.length}'},
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).librarySaved),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.visionToolPaletteTitle)),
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
                    if (_imagePath != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(_imagePath!),
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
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
                    Row(
                      children: [
                        Text('Colors: $_colorCount'),
                        Expanded(
                          child: Slider(
                            min: 3,
                            max: 10,
                            divisions: 7,
                            value: _colorCount.toDouble(),
                            onChanged: (v) {
                              setState(() => _colorCount = v.round());
                              if (_imagePath != null) _extract();
                            },
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'On-device processing · 0 AI credits',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              if (_loading)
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
              if (_swatches.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                TechHubCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final s in _swatches)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: s.color,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                          ),
                          title: Text(s.hex),
                          subtitle: Text(s.rgb),
                          trailing: IconButton(
                            tooltip: l10n.copyAction,
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            onPressed: () => _copy(s.hex),
                          ),
                        ),
                      const Divider(),
                      Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () => _copy(_paletteText()),
                            icon: const Icon(Icons.copy_all_rounded, size: 18),
                            label: Text(l10n.copyAction),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => SharePlus.instance.share(
                              ShareParams(text: _paletteText()),
                            ),
                            icon: const Icon(Icons.share_outlined, size: 18),
                            label: Text(l10n.shareAction),
                          ),
                          OutlinedButton.icon(
                            onPressed: _saveHistory,
                            icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                            label: Text(l10n.writerSave),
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
