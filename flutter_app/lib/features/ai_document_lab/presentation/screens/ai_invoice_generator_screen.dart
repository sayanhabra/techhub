import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/data/datasources/invoice_local_store.dart';
import 'package:techhub_app/features/ai_document_lab/data/services/invoice_pdf_generator.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/invoice_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Phase 14.10 AI Invoice Generator (`/ai-document-lab/invoice-generator`).
///
/// Works fully offline with deterministic integer minor-unit arithmetic.
/// AI assistance is strictly optional wording help — never used for totals/tax.
class AiInvoiceGeneratorScreen extends ConsumerStatefulWidget {
  const AiInvoiceGeneratorScreen({super.key});

  @override
  ConsumerState<AiInvoiceGeneratorScreen> createState() =>
      _AiInvoiceGeneratorScreenState();
}

class _AiInvoiceGeneratorScreenState
    extends ConsumerState<AiInvoiceGeneratorScreen> {
  List<InvoiceDraft> _invoices = const [];
  InvoiceDraft? _active;
  bool _isExporting = false;
  bool _isAiLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  String get _ownerId => ref.read(authControllerProvider).user?.id ?? 'guest';

  void _load() {
    final loaded = ref.read(invoiceLocalStoreProvider).load(_ownerId);
    if (mounted) setState(() => _invoices = loaded);
  }

  Future<void> _persist(List<InvoiceDraft> list) async {
    await ref.read(invoiceLocalStoreProvider).saveAll(_ownerId, list);
    if (mounted) setState(() => _invoices = list);
  }

  Future<void> _upsert(InvoiceDraft inv) async {
    final stamped = inv.copyWith(updatedAt: DateTime.now());
    final next = [stamped, ..._invoices.where((d) => d.id != stamped.id)];
    await _persist(next);
    if (mounted) setState(() => _active = stamped);
  }

  Future<void> _createNew() async {
    final today = DateTime.now().toIso8601String().split('T').first;
    final numStr = (_invoices.length + 1).toString().padLeft(3, '0');
    await _upsert(
      InvoiceDraft(
        id: 'inv-${DateTime.now().microsecondsSinceEpoch}',
        invoiceNumber: 'INV-$numStr',
        issueDate: today,
        dueDate: today,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> _exportPdf(InvoiceDraft inv) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final file = await InvoicePdfGenerator.exportToTempFile(inv);
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: 'ai-doc-invoice-generator',
            toolName: 'AI Invoice Generator',
            summary:
                '${inv.invoiceNumber} — ${InvoiceMath.formatMinor(inv.grandTotalMinor, symbol: inv.currencySymbol)}',
          );
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: 'Invoice ${inv.invoiceNumber}'),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).aiInvoiceExportFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _editParty(InvoiceDraft inv, {required bool isSeller}) async {
    final l10n = AppLocalizations.of(context);
    final nameC = TextEditingController(text: isSeller ? inv.sellerName : inv.customerName);
    final addrC = TextEditingController(text: isSeller ? inv.sellerAddress : inv.customerAddress);
    final gstC = TextEditingController(text: isSeller ? inv.sellerGstin : inv.customerGstin);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isSeller ? l10n.aiInvoiceSeller : l10n.aiInvoiceCustomer),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameC, decoration: InputDecoration(labelText: l10n.aiResumeFullName)),
            TextField(controller: addrC, minLines: 2, maxLines: 3, decoration: InputDecoration(labelText: l10n.aiInvoiceAddress)),
            TextField(controller: gstC, decoration: InputDecoration(labelText: l10n.aiInvoiceGstinOptional)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.aiResumeCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.aiResumeSave)),
        ],
      ),
    );
    if (ok == true) {
      await _upsert(
        isSeller
            ? inv.copyWith(
                sellerName: nameC.text.trim(),
                sellerAddress: addrC.text.trim(),
                sellerGstin: gstC.text.trim(),
              )
            : inv.copyWith(
                customerName: nameC.text.trim(),
                customerAddress: addrC.text.trim(),
                customerGstin: gstC.text.trim(),
              ),
      );
    }
    nameC.dispose();
    addrC.dispose();
    gstC.dispose();
  }

  Future<void> _addItem(InvoiceDraft inv) async {
    final l10n = AppLocalizations.of(context);
    final descC = TextEditingController();
    final qtyC = TextEditingController(text: '1');
    final priceC = TextEditingController();
    final discC = TextEditingController(text: '0');
    final taxC = TextEditingController(text: '0');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiInvoiceAddItem),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: descC, autofocus: true, decoration: InputDecoration(labelText: l10n.aiInvoiceItemDesc)),
              TextField(controller: qtyC, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.aiInvoiceQty)),
              TextField(controller: priceC, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.aiInvoiceUnitPrice)),
              TextField(controller: discC, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.aiInvoiceDiscountPct)),
              TextField(controller: taxC, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.aiInvoiceTaxPct)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.aiResumeCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.aiResumeSave)),
        ],
      ),
    );
    if (ok == true && descC.text.trim().isNotEmpty) {
      final item = InvoiceLineItem(
        id: 'item-${DateTime.now().microsecondsSinceEpoch}',
        description: descC.text.trim(),
        quantityScaled: InvoiceMath.parseQuantityScaled(qtyC.text),
        unitPriceMinor: InvoiceMath.parseMinorUnits(priceC.text),
        discountBps: InvoiceMath.parseBasisPoints(discC.text),
        taxRateBps: InvoiceMath.parseBasisPoints(taxC.text),
      );
      await _upsert(inv.copyWith(items: [...inv.items, item]));
    }
    for (final c in [descC, qtyC, priceC, discC, taxC]) {
      c.dispose();
    }
  }

  Future<void> _editNotes(InvoiceDraft inv) async {
    final l10n = AppLocalizations.of(context);
    final payC = TextEditingController(text: inv.paymentNotes);
    final notesC = TextEditingController(text: inv.notes);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiInvoiceNotesLabel),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: payC, minLines: 2, maxLines: 4, decoration: InputDecoration(labelText: l10n.aiInvoicePaymentInfo)),
              TextField(controller: notesC, minLines: 2, maxLines: 4, decoration: InputDecoration(labelText: l10n.aiInvoiceNotesLabel)),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: ActionChip(
                  avatar: const Icon(Icons.auto_awesome_outlined, size: 16),
                  label: Text(l10n.aiResumeAiImprove),
                  onPressed: () async {
                    if (!ref.read(authControllerProvider).isAuthenticated) {
                      Navigator.pop(ctx, false);
                      context.push(AppRoutes.login);
                      return;
                    }
                    final seed = notesC.text.trim().isEmpty
                        ? payC.text.trim().isEmpty
                              ? 'Standard payment terms and thank you note'
                              : payC.text.trim()
                        : notesC.text.trim();
                    setState(() => _isAiLoading = true);
                    try {
                      final res = await ref
                          .read(documentLabRemoteDatasourceProvider)
                          .requestInvoiceAssist(
                            action: InvoiceAssistAction.improveInvoiceNotes,
                            inputText: seed,
                            outputLanguageCode:
                                Localizations.localeOf(context).languageCode,
                          );
                      notesC.text = res.suggestionText;
                    } on DioException catch (err) {
                      if (mounted) {
                        final msg = err.error is ApiException
                            ? (err.error! as ApiException).message
                            : l10n.aiCareerGenericError;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(msg)),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _isAiLoading = false);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.aiResumeCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.aiResumeSave)),
        ],
      ),
    );
    if (ok == true) {
      await _upsert(
        inv.copyWith(
          paymentNotes: payC.text.trim(),
          notes: notesC.text.trim(),
        ),
      );
    }
    payC.dispose();
    notesC.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final inv = _active;

    if (inv != null) {
      final sym = inv.currencySymbol;
      return Scaffold(
        appBar: AppBar(
          title: Text(inv.invoiceNumber),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => setState(() => _active = null),
          ),
          actions: [
            IconButton(
              icon: _isExporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined),
              onPressed: _isExporting ? null : () => _exportPdf(inv),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            if (_isAiLoading) const LinearProgressIndicator(),
            Wrap(
              spacing: 6,
              children: InvoiceTemplateId.values
                  .map(
                    (t) => ChoiceChip(
                      label: Text(
                        t == InvoiceTemplateId.cleanBusiness
                            ? l10n.aiInvoiceTemplateClean
                            : l10n.aiInvoiceTemplateMinimal,
                      ),
                      selected: inv.templateId == t,
                      onSelected: (_) => _upsert(inv.copyWith(templateId: t)),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 6,
              children: const [
                ('INR', '₹'),
                ('USD', '\$'),
                ('EUR', '€'),
              ]
                  .map(
                    (c) => ChoiceChip(
                      label: Text('${c.$1} (${c.$2})'),
                      selected: inv.currencyCode == c.$1,
                      onSelected: (_) => _upsert(
                        inv.copyWith(currencyCode: c.$1, currencySymbol: c.$2),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: AppSpacing.md),
            _Tile(
              title: l10n.aiInvoiceSeller,
              subtitle: inv.sellerName.isEmpty ? l10n.aiResumeTapToEdit : inv.sellerName,
              onTap: () => _editParty(inv, isSeller: true),
            ),
            _Tile(
              title: l10n.aiInvoiceCustomer,
              subtitle: inv.customerName.isEmpty ? l10n.aiResumeTapToEdit : inv.customerName,
              onTap: () => _editParty(inv, isSeller: false),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${l10n.aiInvoiceItems} (${inv.items.length})',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                TextButton.icon(
                  onPressed: () => _addItem(inv),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.aiInvoiceAddItem),
                ),
              ],
            ),
            for (final item in inv.items)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: ListTile(
                  title: Text(item.description),
                  subtitle: Text(
                    'Qty ${item.quantityText} × ${InvoiceMath.formatMinor(item.unitPriceMinor, symbol: sym)} • Tax ${(item.taxRateBps / 100).toStringAsFixed(1)}%',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        InvoiceMath.formatMinor(item.totalMinor, symbol: sym),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        onPressed: () => _upsert(
                          inv.copyWith(
                            items: inv.items
                                .where((e) => e.id != item.id)
                                .toList(growable: false),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            _Tile(
              title: l10n.aiInvoiceNotesLabel,
              subtitle: inv.paymentNotes.isEmpty && inv.notes.isEmpty
                  ? l10n.aiResumeTapToEdit
                  : [inv.paymentNotes, inv.notes].where((e) => e.isNotEmpty).join(' • '),
              onTap: () => _editNotes(inv),
            ),
            Container(
              margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: AppRadii.card,
              ),
              child: Column(
                children: [
                  _TotalLine(
                    label: l10n.aiInvoiceSubtotal,
                    value: InvoiceMath.formatMinor(inv.subtotalMinor, symbol: sym),
                  ),
                  _TotalLine(
                    label: l10n.aiInvoiceTax,
                    value: InvoiceMath.formatMinor(inv.totalTaxMinor, symbol: sym),
                  ),
                  const Divider(),
                  _TotalLine(
                    label: l10n.aiInvoiceGrandTotal,
                    value: InvoiceMath.formatMinor(inv.grandTotalMinor, symbol: sym),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TechHubPrimaryButton(
              label: l10n.aiInvoiceExportPdf,
              onPressed: _isExporting ? null : () => _exportPdf(inv),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiInvoiceTitle),
        actions: [
          IconButton(icon: const Icon(Icons.add_rounded), onPressed: _createNew),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          TechHubPrimaryButton(
            label: l10n.aiInvoiceCreateNew,
            onPressed: _createNew,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_invoices.isEmpty)
            Center(child: Text(l10n.aiInvoiceEmptyList))
          else
            for (final d in _invoices)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: AppRadii.card,
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: ListTile(
                  title: Text(
                    '${d.invoiceNumber} — ${d.customerName.isEmpty ? 'Draft' : d.customerName}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    InvoiceMath.formatMinor(
                      d.grandTotalMinor,
                      symbol: d.currencySymbol,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      final next = _invoices
                          .where((x) => x.id != d.id)
                          .toList(growable: false);
                      await _persist(next);
                    },
                  ),
                  onTap: () => setState(() => _active = d),
                ),
              ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.title, required this.subtitle, required this.onTap});
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadii.card,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _TotalLine extends StatelessWidget {
  const _TotalLine({required this.label, required this.value, this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
