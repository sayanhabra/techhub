import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:techhub_app/features/ai_document_lab/domain/entities/invoice_entities.dart';

/// Text-based, multi-page A4 invoice PDF generator using installed `package:pdf`.
///
/// Supports two original printer-friendly templates:
/// - Clean Business Invoice
/// - Minimal Professional Invoice
abstract final class InvoicePdfGenerator {
  static Future<File> exportToTempFile(InvoiceDraft invoice) async {
    final doc = pw.Document(title: 'Invoice ${invoice.invoiceNumber}');
    final sym = invoice.currencyCode == 'INR' ? 'INR ' : invoice.currencySymbol;
    final isClean = invoice.templateId == InvoiceTemplateId.cleanBusiness;
    final accent = isClean ? PdfColor.fromInt(0xFF243B80) : PdfColors.black;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (_) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'INVOICE',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: accent,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text('Invoice #: ${invoice.invoiceNumber}'),
                  if (invoice.issueDate.isNotEmpty)
                    pw.Text('Issue Date: ${invoice.issueDate}'),
                  if (invoice.dueDate.isNotEmpty)
                    pw.Text('Due Date: ${invoice.dueDate}'),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    invoice.sellerName.trim().isEmpty
                        ? 'Seller'
                        : invoice.sellerName.trim(),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  if (invoice.sellerAddress.trim().isNotEmpty)
                    pw.Text(invoice.sellerAddress.trim()),
                  if (invoice.sellerGstin.trim().isNotEmpty)
                    pw.Text('GSTIN: ${invoice.sellerGstin.trim()}'),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Divider(color: accent, thickness: 1),
          pw.SizedBox(height: 10),
          pw.Text(
            'BILL TO',
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: accent,
            ),
          ),
          pw.Text(
            invoice.customerName.trim().isEmpty
                ? 'Customer'
                : invoice.customerName.trim(),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          if (invoice.customerAddress.trim().isNotEmpty)
            pw.Text(invoice.customerAddress.trim()),
          if (invoice.customerGstin.trim().isNotEmpty)
            pw.Text('GSTIN: ${invoice.customerGstin.trim()}'),
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            headers: const ['Item', 'Qty', 'Unit Price', 'Tax %', 'Total'],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: isClean ? PdfColors.white : PdfColors.black,
              fontSize: 9.5,
            ),
            headerDecoration: pw.BoxDecoration(
              color: isClean ? accent : PdfColors.grey200,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9.5),
            data: invoice.items
                .map(
                  (item) => [
                    item.description.trim().isEmpty
                        ? 'Item'
                        : item.description.trim(),
                    item.quantityText,
                    InvoiceMath.formatMinor(item.unitPriceMinor, symbol: sym),
                    '${(item.taxRateBps / 100).toStringAsFixed(2)}%',
                    InvoiceMath.formatMinor(item.totalMinor, symbol: sym),
                  ],
                )
                .toList(growable: false),
          ),
          pw.SizedBox(height: 16),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 220,
              child: pw.Column(
                children: [
                  _totalRow(
                    'Subtotal',
                    InvoiceMath.formatMinor(invoice.subtotalMinor, symbol: sym),
                  ),
                  if (invoice.totalDiscountMinor > 0)
                    _totalRow(
                      'Discount',
                      '-${InvoiceMath.formatMinor(invoice.totalDiscountMinor, symbol: sym)}',
                    ),
                  _totalRow(
                    'Tax',
                    InvoiceMath.formatMinor(invoice.totalTaxMinor, symbol: sym),
                  ),
                  pw.Divider(color: accent),
                  _totalRow(
                    'Grand Total',
                    InvoiceMath.formatMinor(invoice.grandTotalMinor, symbol: sym),
                    bold: true,
                  ),
                ],
              ),
            ),
          ),
          if (invoice.paymentNotes.trim().isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Text(
              'PAYMENT INFORMATION',
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: accent,
              ),
            ),
            pw.Text(invoice.paymentNotes.trim(), style: const pw.TextStyle(fontSize: 9.5)),
          ],
          if (invoice.notes.trim().isNotEmpty) ...[
            pw.SizedBox(height: 10),
            pw.Text(
              'NOTES',
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: accent,
              ),
            ),
            pw.Text(invoice.notes.trim(), style: const pw.TextStyle(fontSize: 9.5)),
          ],
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final safe = invoice.invoiceNumber
        .replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    final file = File(
      '${dir.path}/invoice_${safe.isEmpty ? 'draft' : safe}_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
    await file.writeAsBytes(await doc.save(), flush: true);
    return file;
  }

  static pw.Widget _totalRow(String label, String value, {bool bold = false}) {
    final style = pw.TextStyle(
      fontSize: bold ? 11 : 9.5,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [pw.Text(label, style: style), pw.Text(value, style: style)],
      ),
    );
  }
}
