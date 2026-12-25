import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/invoice_entities.dart';

/// Local-first invoice drafts store backed by [SharedPreferences].
///
/// Scoped per `ownerUserId` (or `guest`). Never uploads invoice data automatically.
class InvoiceLocalStore {
  const InvoiceLocalStore(this._prefs);

  final SharedPreferences _prefs;

  String _key(String ownerId) =>
      'ai_doc_invoices_v1_${ownerId.isEmpty ? 'guest' : ownerId}';

  List<InvoiceDraft> load(String ownerId) {
    final raw = _prefs.getString(_key(ownerId));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(InvoiceDraft.fromJson)
          .where((d) => d.id.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveAll(String ownerId, List<InvoiceDraft> invoices) async {
    await _prefs.setString(
      _key(ownerId),
      jsonEncode(invoices.map((d) => d.toJson()).toList()),
    );
  }
}

final invoiceLocalStoreProvider = Provider<InvoiceLocalStore>((ref) {
  return InvoiceLocalStore(ref.watch(sharedPreferencesProvider));
});
