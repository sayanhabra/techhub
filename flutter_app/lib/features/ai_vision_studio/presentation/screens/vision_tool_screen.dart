import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_vision_studio/data/services/vision_image_preprocessor.dart';
import 'package:techhub_app/features/ai_vision_studio/data/vision_commerce_remote_datasource.dart';
import 'package:techhub_app/features/ai_vision_studio/data/vision_creative_remote_datasource.dart';
import 'package:techhub_app/features/ai_vision_studio/data/vision_intelligence_remote_datasource.dart';
import 'package:techhub_app/features/ai_vision_studio/data/vision_ocr_remote_datasource.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/entities/vision_tool.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_history_item.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_image_input.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/providers/vision_history_providers.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/widgets/vision_receipt_card.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/widgets/vision_result_view.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/widgets/vision_tool_workspace.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Dedicated cloud execution screen for all Gemini-powered AI Vision Studio tools.
class VisionToolScreen extends ConsumerStatefulWidget {
  const VisionToolScreen({super.key, required this.tool});

  final VisionTool tool;

  @override
  ConsumerState<VisionToolScreen> createState() => _VisionToolScreenState();
}

class _VisionToolScreenState extends ConsumerState<VisionToolScreen> {
  final VisionImagePreprocessor _preprocessor = VisionImagePreprocessor();
  final TextEditingController _prompt = TextEditingController();

  VisionImageInput? _image;
  bool _preparing = false;
  bool _running = false;
  String _language = 'en';
  String _captionStyle = 'short';
  String _marketplace = 'generic';
  String? _error;
  Map<String, dynamic>? _rawResponse;
  CancelToken? _cancelToken;

  @override
  void dispose() {
    _cancelToken?.cancel();
    _prompt.dispose();
    super.dispose();
  }

  VisionPreprocessPreset get _preset =>
      const {
        'smart_ocr',
        'handwriting_reader',
        'receipt_scanner',
        'table_extractor',
        'visual_translator',
      }.contains(widget.tool.id)
      ? VisionPreprocessPreset.ocr
      : VisionPreprocessPreset.analysis;

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.pickFiles(type: FileType.image);
      if (result.isEmpty) return;
      final file = result.first;
      if (file.path == null) return;
      setState(() {
        _preparing = true;
        _error = null;
      });
      final processed = await _preprocessor.preprocess(
        sourcePath: file.path!,
        fileName: file.name,
        preset: _preset,
      );
      if (mounted) {
        setState(() {
          _image = processed;
          _preparing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _preparing = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _run() async {
    final img = _image;
    if (img == null) {
      setState(() => _error = AppLocalizations.of(context).visionSelectImage);
      return;
    }

    final dio = ref.read(dioProvider);
    final intel = VisionIntelligenceRemoteDatasource(dio);
    final ocr = VisionOcrRemoteDatasource(dio);
    final commerce = VisionCommerceRemoteDatasource(dio);
    final creative = VisionCreativeRemoteDatasource(dio);

    final token = CancelToken();
    _cancelToken = token;
    setState(() {
      _running = true;
      _error = null;
      _rawResponse = null;
    });

    try {
      final Map<String, dynamic> res;
      switch (widget.tool.id) {
        case 'scene_explainer':
        case 'quality_inspector':
          res = await intel.analyzeImage(
            filePath: img.processedPath,
            fileName: img.fileName,
            language: _language,
            cancelToken: token,
          );
        case 'object_detector':
          res = await intel.analyzeScene(
            filePath: img.processedPath,
            fileName: img.fileName,
            language: _language,
            cancelToken: token,
          );
        case 'image_caption_studio':
          res = await intel.captionImage(
            filePath: img.processedPath,
            fileName: img.fileName,
            language: _language,
            style: _captionStyle,
            cancelToken: token,
          );
        case 'smart_ocr':
          res = await ocr.extractPrintedText(
            filePath: img.processedPath,
            fileName: img.fileName,
            language: _language,
            cancelToken: token,
          );
        case 'handwriting_reader':
          res = await ocr.extractHandwriting(
            filePath: img.processedPath,
            fileName: img.fileName,
            language: _language,
            cancelToken: token,
          );
        case 'visual_translator':
          res = await ocr.translateImage(
            filePath: img.processedPath,
            fileName: img.fileName,
            targetLanguage: _language,
            cancelToken: token,
          );
        case 'receipt_scanner':
          res = await ocr.scanReceipt(
            filePath: img.processedPath,
            fileName: img.fileName,
            language: _language,
            cancelToken: token,
          );
        case 'table_extractor':
          res = await ocr.extractTable(
            filePath: img.processedPath,
            fileName: img.fileName,
            language: _language,
            cancelToken: token,
          );
        case 'product_listing_vision':
          res = await commerce.generateProductListing(
            filePath: img.processedPath,
            fileName: img.fileName,
            marketplace: _marketplace,
            details: _prompt.text.trim(),
            language: _language,
            cancelToken: token,
          );
        case 'brand_asset_checker':
          res = await commerce.analyzeProductPhoto(
            filePath: img.processedPath,
            fileName: img.fileName,
            language: _language,
            cancelToken: token,
          );
        case 'alt_text_generator':
          res = await creative.generateAltText(
            filePath: img.processedPath,
            fileName: img.fileName,
            language: _language,
            cancelToken: token,
          );
        default:
          throw UnsupportedError('Unsupported tool: ${widget.tool.id}');
      }
      if (!mounted) return;
      setState(() {
        _rawResponse = res;
        _running = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _running = false;
        _error = e is DioException && e.type == DioExceptionType.cancel
            ? null
            : ApiException.fromObject(e).message;
      });
    }
  }

  VisionResultType get _resultType => switch (widget.tool.id) {
    'image_caption_studio' => VisionResultType.caption,
    'smart_ocr' || 'handwriting_reader' || 'table_extractor' =>
      VisionResultType.ocr,
    'visual_translator' => VisionResultType.translation,
    'receipt_scanner' => VisionResultType.receipt,
    'product_listing_vision' => VisionResultType.productDescription,
    _ => VisionResultType.analysis,
  };

  Future<void> _saveToHistory(String text) async {
    final owner = ref.read(visionHistoryOwnerProvider);
    await ref.read(visionHistoryControllerProvider.notifier).save(
          VisionHistoryItem(
            id: '${widget.tool.id}_${DateTime.now().millisecondsSinceEpoch}',
            toolId: widget.tool.id,
            title: widget.tool.title,
            createdAt: DateTime.now().toUtc(),
            resultType: _resultType,
            status: VisionHistoryStatus.completed,
            ownerUserId: owner,
            textPreview: text,
            metadata: {'language': _language},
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

  Widget _buildResultSection() {
    final raw = _rawResponse;
    if (raw == null) return const SizedBox.shrink();
    final data = raw['data'] is Map<String, dynamic>
        ? raw['data'] as Map<String, dynamic>
        : <String, dynamic>{};

    if (widget.tool.id == 'receipt_scanner') {
      final rawItems = data['items'] is List ? data['items'] as List : const [];
      return VisionReceiptCard(
        merchantName: data['merchant_name']?.toString(),
        date: data['date']?.toString(),
        receiptNumber: data['receipt_number']?.toString(),
        currency: data['currency']?.toString(),
        subtotal: data['subtotal']?.toString(),
        tax: data['tax']?.toString(),
        discount: data['discount']?.toString(),
        total: data['total']?.toString(),
        paymentMethod: data['payment_method']?.toString(),
        warnings: (data['warnings'] is List)
            ? (data['warnings'] as List).map((e) => e.toString()).toList()
            : const [],
        items: [
          for (final item in rawItems.whereType<Map>())
            VisionReceiptItemView(
              name: item['name']?.toString() ?? '',
              quantity: item['quantity']?.toString(),
              unitPrice: item['unit_price']?.toString(),
              lineTotal: item['line_total']?.toString(),
            ),
        ],
      );
    }

    if (widget.tool.id == 'table_extractor') {
      final headers = (data['headers'] is List)
          ? (data['headers'] as List).map((e) => e.toString()).toList()
          : <String>[];
      final rows = (data['rows'] is List)
          ? (data['rows'] as List)
                .whereType<List>()
                .map((r) => r.map((c) => c?.toString() ?? '').toList())
                .toList()
          : <List<String>>[];
      final csv = [
        headers.join(','),
        for (final r in rows) r.map((c) => '"${c.replaceAll('"', '""')}"').join(','),
      ].join('\n');
      return TechHubCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (data['title'] != null)
              Text(
                data['title'].toString(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            if (headers.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [for (final h in headers) DataColumn(label: Text(h))],
                  rows: [
                    for (final r in rows)
                      DataRow(
                        cells: [
                          for (var i = 0; i < headers.length; i++)
                            DataCell(Text(i < r.length ? r[i] : '')),
                        ],
                      ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => Clipboard.setData(ClipboardData(text: csv)),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy CSV'),
                ),
                OutlinedButton.icon(
                  onPressed: () => FilePicker.saveFile(
                    fileName: 'table_${DateTime.now().millisecondsSinceEpoch}.csv',
                    mimeType: 'text/csv',
                    bytes: utf8.encode(csv),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('CSV'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _saveToHistory(csv),
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: Text(AppLocalizations.of(context).writerSave),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final sections = <VisionResultSection>[
      for (final entry in data.entries)
        if (entry.value != null && entry.value.toString().trim().isNotEmpty)
          VisionResultSection(
            label: entry.key.replaceAll('_', ' ').toUpperCase(),
            body: entry.value is List
                ? (entry.value as List).map((e) => '• $e').join('\n')
                : entry.value.toString(),
          ),
    ];

    return VisionResultView(
      thumbnailPath: null,
      sections: sections,
      creditsUsed: raw['credits_used'] as int?,
      remainingCredits: raw['remaining_credits'] as int?,
      onShare: (text) => SharePlus.instance.share(ShareParams(text: text)),
      onSave: _saveToHistory,
      onRetry: _run,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget? config;
    if (widget.tool.id == 'image_caption_studio') {
      config = Wrap(
        spacing: AppSpacing.xs,
        children: [
          for (final style in const [
            'short',
            'detailed',
            'social',
            'creative',
            'professional',
          ])
            ChoiceChip(
              label: Text(style),
              selected: _captionStyle == style,
              onSelected: (_) => setState(() => _captionStyle = style),
            ),
        ],
      );
    } else if (widget.tool.id == 'product_listing_vision') {
      config = Wrap(
        spacing: AppSpacing.xs,
        children: [
          for (final mp in const ['generic', 'amazon', 'flipkart', 'meesho'])
            ChoiceChip(
              label: Text(mp),
              selected: _marketplace == mp,
              onSelected: (_) => setState(() => _marketplace = mp),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.tool.title)),
      body: VisionToolWorkspace(
        images: _image == null ? const [] : [_image!],
        onPickGallery: _pickImage,
        onTakePhoto: _pickImage,
        onRemoveImage: (_) => setState(() => _image = null),
        isPreparingImage: _preparing,
        configSection: config,
        promptController:
            widget.tool.id == 'product_listing_vision' ? _prompt : null,
        selectedLanguage: _language,
        onLanguageChanged: (lang) => setState(() => _language = lang),
        estimatedCredits: widget.tool.estimatedCredits,
        onRunAction: _run,
        onCancelAction: () => _cancelToken?.cancel(),
        isProcessing: _running,
        errorMessage: _error,
        onRetry: _run,
        resultSection: _rawResponse == null ? null : _buildResultSection(),
      ),
    );
  }
}
