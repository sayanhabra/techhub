import 'package:flutter/foundation.dart';

enum InvoiceTemplateId {
  cleanBusiness('clean_business'),
  minimalProfessional('minimal_professional');

  const InvoiceTemplateId(this.apiValue);
  final String apiValue;

  static InvoiceTemplateId fromApi(String? value) =>
      value == minimalProfessional.apiValue
      ? InvoiceTemplateId.minimalProfessional
      : InvoiceTemplateId.cleanBusiness;
}

enum InvoiceStatus {
  draft('draft'),
  sent('sent'),
  markedPaid('marked_paid');

  const InvoiceStatus(this.apiValue);
  final String apiValue;

  static InvoiceStatus fromApi(String? value) {
    for (final s in values) {
      if (s.apiValue == value) return s;
    }
    return InvoiceStatus.draft;
  }
}

enum InvoiceAssistAction {
  suggestItemDescription('suggest_item_description'),
  improveInvoiceNotes('improve_invoice_notes'),
  suggestPaymentTerms('suggest_payment_terms'),
  extractDraftFromText('extract_draft_from_text');

  const InvoiceAssistAction(this.apiValue);
  final String apiValue;
}

/// Deterministic decimal-safe financial math helper using integer minor units
/// (e.g., paise/cents) and basis points (`1% = 100 bps`). Zero floating-point
/// rounding drift in totals.
abstract final class InvoiceMath {
  /// Parses a non-negative decimal string (e.g., `"125.50"`) into integer minor units.
  static int parseMinorUnits(String raw) {
    final cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return 0;
    final negative = cleaned.startsWith('-');
    if (negative) return 0; // Negative prices/discounts rejected.
    final parts = cleaned.split('.');
    final whole = int.tryParse(parts[0].isEmpty ? '0' : parts[0]) ?? 0;
    var frac = 0;
    if (parts.length > 1) {
      final fracStr = '${parts[1]}00'.substring(0, 2);
      frac = int.tryParse(fracStr) ?? 0;
    }
    return whole * 100 + frac;
  }

  /// Parses a non-negative percentage string (e.g., `"18"` or `"12.5"`) into basis points.
  static int parseBasisPoints(String raw) {
    final minor = parseMinorUnits(raw); // 18.00% -> 1800 bps
    return minor.clamp(0, 10000);
  }

  /// Parses a non-negative quantity scaled by 100 (supports fractional qty like `1.5`).
  static int parseQuantityScaled(String raw) {
    final q = parseMinorUnits(raw);
    return q < 0 ? 0 : q;
  }

  /// Half-up integer division rounding.
  static int _mulDivRound(int a, int b, int denom) {
    if (denom == 0) return 0;
    final prod = a * b;
    return (prod + (denom ~/ 2)) ~/ denom;
  }

  static int lineBaseMinor(int qtyScaled, int unitPriceMinor) =>
      _mulDivRound(qtyScaled, unitPriceMinor, 100);

  static int applyPercentBps(int amountMinor, int bps) =>
      _mulDivRound(amountMinor, bps, 10000);

  static String formatMinor(int minor, {String symbol = '₹'}) {
    final isNeg = minor < 0;
    final abs = minor.abs();
    final whole = abs ~/ 100;
    final frac = (abs % 100).toString().padLeft(2, '0');
    return '${isNeg ? '-' : ''}$symbol$whole.$frac';
  }
}

@immutable
class InvoiceLineItem {
  const InvoiceLineItem({
    required this.id,
    this.description = '',
    this.quantityScaled = 100, // 1.00
    this.unitPriceMinor = 0,
    this.discountBps = 0,
    this.taxRateBps = 0,
  });

  final String id;
  final String description;
  final int quantityScaled; // * 100
  final int unitPriceMinor; // * 100 (paise/cents)
  final int discountBps; // 0..10000
  final int taxRateBps; // 0..10000

  int get grossMinor => InvoiceMath.lineBaseMinor(quantityScaled, unitPriceMinor);
  int get discountMinor => InvoiceMath.applyPercentBps(grossMinor, discountBps);
  int get taxableMinor => (grossMinor - discountMinor).clamp(0, grossMinor);
  int get taxMinor => InvoiceMath.applyPercentBps(taxableMinor, taxRateBps);
  int get totalMinor => taxableMinor + taxMinor;

  String get quantityText {
    final whole = quantityScaled ~/ 100;
    final frac = quantityScaled % 100;
    if (frac == 0) return '$whole';
    return '$whole.${frac.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'quantity_scaled': quantityScaled,
    'unit_price_minor': unitPriceMinor,
    'discount_bps': discountBps,
    'tax_rate_bps': taxRateBps,
  };

  factory InvoiceLineItem.fromJson(Map<String, dynamic> json) =>
      InvoiceLineItem(
        id: json['id'] as String? ?? '',
        description: json['description'] as String? ?? '',
        quantityScaled: (json['quantity_scaled'] as num?)?.toInt() ?? 100,
        unitPriceMinor: (json['unit_price_minor'] as num?)?.toInt() ?? 0,
        discountBps: (json['discount_bps'] as num?)?.toInt() ?? 0,
        taxRateBps: (json['tax_rate_bps'] as num?)?.toInt() ?? 0,
      );
}

@immutable
class InvoiceDraft {
  const InvoiceDraft({
    required this.id,
    required this.invoiceNumber,
    required this.issueDate,
    required this.dueDate,
    required this.updatedAt,
    this.currencyCode = 'INR',
    this.currencySymbol = '₹',
    this.sellerName = '',
    this.sellerAddress = '',
    this.sellerGstin = '',
    this.customerName = '',
    this.customerAddress = '',
    this.customerGstin = '',
    this.items = const [],
    this.paymentNotes = '',
    this.notes = '',
    this.status = InvoiceStatus.draft,
    this.templateId = InvoiceTemplateId.cleanBusiness,
  });

  final String id;
  final String invoiceNumber;
  final String issueDate;
  final String dueDate;
  final String currencyCode;
  final String currencySymbol;
  final String sellerName;
  final String sellerAddress;
  final String sellerGstin;
  final String customerName;
  final String customerAddress;
  final String customerGstin;
  final List<InvoiceLineItem> items;
  final String paymentNotes;
  final String notes;
  final InvoiceStatus status;
  final InvoiceTemplateId templateId;
  final DateTime updatedAt;

  int get subtotalMinor => items.fold(0, (s, i) => s + i.taxableMinor);
  int get totalDiscountMinor => items.fold(0, (s, i) => s + i.discountMinor);
  int get totalTaxMinor => items.fold(0, (s, i) => s + i.taxMinor);
  int get grandTotalMinor => subtotalMinor + totalTaxMinor;

  InvoiceDraft copyWith({
    String? invoiceNumber,
    String? issueDate,
    String? dueDate,
    String? currencyCode,
    String? currencySymbol,
    String? sellerName,
    String? sellerAddress,
    String? sellerGstin,
    String? customerName,
    String? customerAddress,
    String? customerGstin,
    List<InvoiceLineItem>? items,
    String? paymentNotes,
    String? notes,
    InvoiceStatus? status,
    InvoiceTemplateId? templateId,
    DateTime? updatedAt,
  }) => InvoiceDraft(
    id: id,
    invoiceNumber: invoiceNumber ?? this.invoiceNumber,
    issueDate: issueDate ?? this.issueDate,
    dueDate: dueDate ?? this.dueDate,
    currencyCode: currencyCode ?? this.currencyCode,
    currencySymbol: currencySymbol ?? this.currencySymbol,
    sellerName: sellerName ?? this.sellerName,
    sellerAddress: sellerAddress ?? this.sellerAddress,
    sellerGstin: sellerGstin ?? this.sellerGstin,
    customerName: customerName ?? this.customerName,
    customerAddress: customerAddress ?? this.customerAddress,
    customerGstin: customerGstin ?? this.customerGstin,
    items: items ?? this.items,
    paymentNotes: paymentNotes ?? this.paymentNotes,
    notes: notes ?? this.notes,
    status: status ?? this.status,
    templateId: templateId ?? this.templateId,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'invoice_number': invoiceNumber,
    'issue_date': issueDate,
    'due_date': dueDate,
    'currency_code': currencyCode,
    'currency_symbol': currencySymbol,
    'seller_name': sellerName,
    'seller_address': sellerAddress,
    'seller_gstin': sellerGstin,
    'customer_name': customerName,
    'customer_address': customerAddress,
    'customer_gstin': customerGstin,
    'items': items.map((e) => e.toJson()).toList(),
    'payment_notes': paymentNotes,
    'notes': notes,
    'status': status.apiValue,
    'template_id': templateId.apiValue,
    'updated_at': updatedAt.toIso8601String(),
  };

  factory InvoiceDraft.fromJson(Map<String, dynamic> json) => InvoiceDraft(
    id: json['id'] as String? ?? '',
    invoiceNumber: json['invoice_number'] as String? ?? 'INV-001',
    issueDate: json['issue_date'] as String? ?? '',
    dueDate: json['due_date'] as String? ?? '',
    currencyCode: json['currency_code'] as String? ?? 'INR',
    currencySymbol: json['currency_symbol'] as String? ?? '₹',
    sellerName: json['seller_name'] as String? ?? '',
    sellerAddress: json['seller_address'] as String? ?? '',
    sellerGstin: json['seller_gstin'] as String? ?? '',
    customerName: json['customer_name'] as String? ?? '',
    customerAddress: json['customer_address'] as String? ?? '',
    customerGstin: json['customer_gstin'] as String? ?? '',
    items: (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(InvoiceLineItem.fromJson)
        .toList(growable: false),
    paymentNotes: json['payment_notes'] as String? ?? '',
    notes: json['notes'] as String? ?? '',
    status: InvoiceStatus.fromApi(json['status'] as String?),
    templateId: InvoiceTemplateId.fromApi(json['template_id'] as String?),
    updatedAt:
        DateTime.tryParse(json['updated_at'] as String? ?? '') ?? DateTime.now(),
  );
}
