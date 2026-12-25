import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/features/ai_document_lab/data/datasources/document_lab_local_catalog.dart';
import 'package:techhub_app/features/ai_document_lab/data/datasources/invoice_local_store.dart';
import 'package:techhub_app/features/ai_document_lab/data/datasources/resume_local_store.dart';
import 'package:techhub_app/features/ai_document_lab/data/datasources/study_local_store.dart';
import 'package:techhub_app/features/ai_document_lab/data/services/resume_pdf_generator.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/invoice_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/resume_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/study_tools_entities.dart';

void main() {
  test('Catalog exposes all 15 tools as available with routes', () {
    expect(DocumentLabLocalCatalog.tools.length, 15);
    for (final tool in DocumentLabLocalCatalog.tools) {
      expect(tool.availability, DocumentLabAvailability.available);
      expect(tool.routeId, isNotNull);
      expect(tool.routeId!.startsWith('/ai-document-lab/'), isTrue);
    }
  });

  test('InvoiceMath performs deterministic minor-unit arithmetic', () {
    expect(InvoiceMath.parseMinorUnits('-50'), 0);
    expect(InvoiceMath.parseMinorUnits('99.99'), 9999);
    expect(InvoiceMath.parseQuantityScaled('1.5'), 150);
    expect(InvoiceMath.parseBasisPoints('18'), 1800);

    final item = InvoiceLineItem(
      id: '1',
      description: 'Consulting',
      quantityScaled: 150, // 1.5
      unitPriceMinor: 10000, // 100.00
      discountBps: 1000, // 10%
      taxRateBps: 1800, // 18%
    );
    expect(item.grossMinor, 15000); // 150.00
    expect(item.discountMinor, 1500); // 15.00
    expect(item.taxableMinor, 13500); // 135.00
    expect(item.taxMinor, 2430); // 24.30
    expect(item.totalMinor, 15930); // 159.30
    expect(InvoiceMath.formatMinor(item.totalMinor), '₹159.30');
  });

  test('ResumeDraft completion progress and owner-isolated storage', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ResumeLocalStore(prefs);

    final now = DateTime.now();
    final draft = ResumeDraft(
      id: 'r1',
      title: 'Dev Resume',
      createdAt: now,
      updatedAt: now,
      personalInfo: const ResumePersonalInfo(
        fullName: 'Ada Lovelace',
        email: 'ada@example.com',
      ),
      summary: 'Systems engineer.',
    );
    expect(draft.completionProgress, closeTo(2 / 7, 0.001));

    await store.saveAll('user-a', [draft]);
    expect(store.loadDrafts('user-a').length, 1);
    expect(store.loadDrafts('user-b'), isEmpty);

    // Real text-based A4 PDF bytes verification
    final pdfBytes = await ResumePdfGenerator.buildBytes(draft);
    expect(pdfBytes.length, greaterThan(500));
    expect(String.fromCharCodes(pdfBytes.take(5)), '%PDF-');
  });

  test('StudyLocalStore and InvoiceLocalStore isolate owners', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final study = StudyLocalStore(prefs);
    final invStore = InvoiceLocalStore(prefs);

    await study.saveDecks('alice', [
      FlashcardDeck(
        id: 'd1',
        title: 'Dart Basics',
        cards: const [StudyFlashcard(id: 'c1', front: 'Q', back: 'A')],
        updatedAt: DateTime.now(),
      ),
    ]);
    expect(study.loadDecks('alice').length, 1);
    expect(study.loadDecks('bob'), isEmpty);

    await invStore.saveAll('alice', [
      InvoiceDraft(
        id: 'i1',
        invoiceNumber: 'INV-001',
        issueDate: '2026-12-25',
        dueDate: '2027-01-01',
        updatedAt: DateTime.now(),
      ),
    ]);
    expect(invStore.load('alice').length, 1);
    expect(invStore.load('bob'), isEmpty);
  });
}
