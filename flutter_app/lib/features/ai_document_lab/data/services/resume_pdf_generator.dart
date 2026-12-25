import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:techhub_app/features/ai_document_lab/domain/entities/resume_entities.dart';

/// Text-based, multi-page A4 PDF generator for Phase 14.5 Resume Builder.
///
/// Generates real selectable text PDFs (never screenshots) across three
/// original templates: Clean Single Column (default), Classic Minimal, and
/// Modern Professional.
abstract final class ResumePdfGenerator {
  static PdfColor _parseAccent(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final value = int.tryParse(cleaned, radix: 16);
      if (value != null) {
        return PdfColor.fromInt(0xFF000000 | value);
      }
    }
    return PdfColor.fromInt(0xFF243B80);
  }

  static pw.ThemeData _buildTheme(ResumeFontId fontId) {
    final base = switch (fontId) {
      ResumeFontId.times => pw.Font.times(),
      ResumeFontId.courier => pw.Font.courier(),
      ResumeFontId.helvetica => pw.Font.helvetica(),
    };
    final bold = switch (fontId) {
      ResumeFontId.times => pw.Font.timesBold(),
      ResumeFontId.courier => pw.Font.courierBold(),
      ResumeFontId.helvetica => pw.Font.helveticaBold(),
    };
    final italic = switch (fontId) {
      ResumeFontId.times => pw.Font.timesItalic(),
      ResumeFontId.courier => pw.Font.courierOblique(),
      ResumeFontId.helvetica => pw.Font.helveticaOblique(),
    };
    return pw.ThemeData.withFont(base: base, bold: bold, italic: italic);
  }

  static Future<Uint8List> buildBytes(ResumeDraft draft) async {
    final pdf = pw.Document(
      title: draft.title,
      author: draft.personalInfo.fullName,
      theme: _buildTheme(draft.design.fontId),
    );

    final accent = _parseAccent(draft.design.accentHex);
    final template = draft.design.templateId;
    final header = _buildHeader(draft.personalInfo, template, accent);

    final sectionWidgets = <pw.Widget>[];
    for (final section in draft.design.sectionOrder) {
      if (!draft.design.isVisible(section)) continue;
      final widget = _buildSection(draft, section, template, accent);
      if (widget != null) {
        sectionWidgets.add(widget);
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 38),
        build: (context) => [
          header,
          pw.SizedBox(height: 14),
          ...sectionWidgets,
        ],
      ),
    );

    return pdf.save();
  }

  static Future<File> exportToTempFile(ResumeDraft draft) async {
    final bytes = await buildBytes(draft);
    final dir = await getTemporaryDirectory();
    final safeName = draft.title
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9_\-\s]'), '')
        .replaceAll(RegExp(r'\s+'), '_');
    final fileName =
        '${safeName.isEmpty ? 'resume' : safeName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static pw.Widget _buildHeader(
    ResumePersonalInfo info,
    ResumeTemplateId template,
    PdfColor accent,
  ) {
    final contacts = [
      info.email.trim(),
      info.phone.trim(),
      info.location.trim(),
      info.linkedin.trim(),
      info.website.trim(),
    ].where((e) => e.isNotEmpty).toList(growable: false);

    final name = info.fullName.trim().isEmpty
        ? 'Your Name'
        : info.fullName.trim();
    final title = info.jobTitle.trim();

    if (template == ResumeTemplateId.modernProfessional) {
      return pw.Container(
        padding: const pw.EdgeInsets.only(left: 12, top: 4, bottom: 4),
        decoration: pw.BoxDecoration(
          border: pw.Border(
            left: pw.BorderSide(color: accent, width: 4),
          ),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              name,
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey900,
              ),
            ),
            if (title.isNotEmpty) ...[
              pw.SizedBox(height: 2),
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 12,
                  color: accent,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
            if (contacts.isNotEmpty) ...[
              pw.SizedBox(height: 6),
              pw.Text(
                contacts.join('  |  '),
                style: const pw.TextStyle(
                  fontSize: 9.5,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ],
        ),
      );
    }

    final centered = template == ResumeTemplateId.classicMinimal;
    return pw.Column(
      crossAxisAlignment: centered
          ? pw.CrossAxisAlignment.center
          : pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          name,
          style: pw.TextStyle(
            fontSize: 21,
            fontWeight: pw.FontWeight.bold,
            color: centered ? PdfColors.black : accent,
          ),
        ),
        if (title.isNotEmpty) ...[
          pw.SizedBox(height: 2),
          pw.Text(
            title,
            style: const pw.TextStyle(fontSize: 11.5, color: PdfColors.grey800),
          ),
        ],
        if (contacts.isNotEmpty) ...[
          pw.SizedBox(height: 5),
          pw.Text(
            contacts.join('  •  '),
            style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
          ),
        ],
        pw.SizedBox(height: 8),
        pw.Divider(color: centered ? PdfColors.grey500 : accent, thickness: 1),
      ],
    );
  }

  static pw.Widget _sectionHeading(
    String text,
    ResumeTemplateId template,
    PdfColor accent,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 10, bottom: 5),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            text.toUpperCase(),
            style: pw.TextStyle(
              fontSize: 10.5,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 0.8,
              color: template == ResumeTemplateId.classicMinimal
                  ? PdfColors.black
                  : accent,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Divider(
            color: template == ResumeTemplateId.classicMinimal
                ? PdfColors.grey400
                : accent,
            thickness: 0.6,
            height: 2,
          ),
        ],
      ),
    );
  }

  static pw.Widget? _buildSection(
    ResumeDraft draft,
    ResumeSectionType section,
    ResumeTemplateId template,
    PdfColor accent,
  ) {
    switch (section) {
      case ResumeSectionType.summary:
        if (draft.summary.trim().isEmpty) return null;
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _sectionHeading('Professional Summary', template, accent),
            pw.Text(
              draft.summary.trim(),
              style: const pw.TextStyle(fontSize: 10, lineSpacing: 2.2),
            ),
          ],
        );

      case ResumeSectionType.experience:
        if (draft.experience.isEmpty) return null;
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _sectionHeading('Work Experience', template, accent),
            ...draft.experience.map((exp) {
              final dateRange = [
                exp.startDate.trim(),
                exp.isCurrent ? 'Present' : exp.endDate.trim(),
              ].where((e) => e.isNotEmpty).join(' – ');
              final bullets = exp.bulletLines;
              return pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Text(
                            exp.role.trim().isEmpty ? 'Role' : exp.role.trim(),
                            style: pw.TextStyle(
                              fontSize: 10.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                        if (dateRange.isNotEmpty)
                          pw.Text(
                            dateRange,
                            style: const pw.TextStyle(
                              fontSize: 9.5,
                              color: PdfColors.grey700,
                            ),
                          ),
                      ],
                    ),
                    if (exp.company.trim().isNotEmpty ||
                        exp.location.trim().isNotEmpty)
                      pw.Text(
                        [exp.company.trim(), exp.location.trim()]
                            .where((e) => e.isNotEmpty)
                            .join(' • '),
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          fontStyle: pw.FontStyle.italic,
                          color: PdfColors.grey800,
                        ),
                      ),
                    if (bullets.isNotEmpty) ...[
                      pw.SizedBox(height: 3),
                      ...bullets.map(
                        (line) => pw.Padding(
                          padding: const pw.EdgeInsets.only(left: 10, top: 1.5),
                          child: pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('•  ', style: const pw.TextStyle(fontSize: 9.5)),
                              pw.Expanded(
                                child: pw.Text(
                                  line,
                                  style: const pw.TextStyle(
                                    fontSize: 9.5,
                                    lineSpacing: 1.8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
        );

      case ResumeSectionType.education:
        if (draft.education.isEmpty) return null;
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _sectionHeading('Education', template, accent),
            ...draft.education.map((edu) {
              final dates = [edu.startDate.trim(), edu.endDate.trim()]
                  .where((e) => e.isNotEmpty)
                  .join(' – ');
              return pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Text(
                            edu.degree.trim().isEmpty
                                ? 'Degree'
                                : edu.degree.trim(),
                            style: pw.TextStyle(
                              fontSize: 10.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                        if (dates.isNotEmpty)
                          pw.Text(
                            dates,
                            style: const pw.TextStyle(
                              fontSize: 9.5,
                              color: PdfColors.grey700,
                            ),
                          ),
                      ],
                    ),
                    pw.Text(
                      [
                        edu.institution.trim(),
                        edu.location.trim(),
                        if (edu.score.trim().isNotEmpty) edu.score.trim(),
                      ].where((e) => e.isNotEmpty).join(' • '),
                      style: const pw.TextStyle(
                        fontSize: 9.5,
                        color: PdfColors.grey800,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );

      case ResumeSectionType.skills:
        if (draft.skills.isEmpty) return null;
        final text = draft.skills
            .map(
              (s) => s.level.trim().isNotEmpty
                  ? '${s.name.trim()} (${s.level.trim()})'
                  : s.name.trim(),
            )
            .where((e) => e.isNotEmpty)
            .join('  •  ');
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _sectionHeading('Skills', template, accent),
            pw.Text(
              text,
              style: const pw.TextStyle(fontSize: 9.5, lineSpacing: 2),
            ),
          ],
        );

      case ResumeSectionType.projects:
        if (draft.projects.isEmpty) return null;
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _sectionHeading('Projects', template, accent),
            ...draft.projects.map(
              (proj) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      [
                        proj.title.trim(),
                        if (proj.techStack.trim().isNotEmpty)
                          proj.techStack.trim(),
                      ].where((e) => e.isNotEmpty).join('  |  '),
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    if (proj.description.trim().isNotEmpty)
                      pw.Text(
                        proj.description.trim(),
                        style: const pw.TextStyle(
                          fontSize: 9.5,
                          lineSpacing: 1.8,
                        ),
                      ),
                    if (proj.link.trim().isNotEmpty)
                      pw.Text(
                        proj.link.trim(),
                        style: pw.TextStyle(fontSize: 9, color: accent),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );

      case ResumeSectionType.certifications:
        if (draft.certifications.isEmpty) return null;
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _sectionHeading('Certifications', template, accent),
            ...draft.certifications.map(
              (cert) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 3),
                child: pw.Text(
                  [cert.name.trim(), cert.issuer.trim(), cert.date.trim()]
                      .where((e) => e.isNotEmpty)
                      .join(' • '),
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
              ),
            ),
          ],
        );

      case ResumeSectionType.languages:
        if (draft.languages.isEmpty) return null;
        final text = draft.languages
            .map(
              (l) => l.proficiency.trim().isNotEmpty
                  ? '${l.name.trim()} (${l.proficiency.trim()})'
                  : l.name.trim(),
            )
            .where((e) => e.isNotEmpty)
            .join('  •  ');
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _sectionHeading('Languages', template, accent),
            pw.Text(text, style: const pw.TextStyle(fontSize: 9.5)),
          ],
        );
    }
  }
}
