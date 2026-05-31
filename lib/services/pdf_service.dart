// lib/services/pdf_service.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/cv_model.dart';

class PDFService {
  static Future<Uint8List> generatePDF(
    CVModel cv, {
    bool isPremium = false,
  }) async {
    switch (cv.templateId) {
      case 'executive':
        return _buildExecutiveTemplate(cv, isPremium: isPremium);
      case 'creative':
        return _buildCreativeTemplate(cv, isPremium: isPremium);
      default:
        return _buildModernTemplate(cv, isPremium: isPremium);
    }
  }

  static PdfColor _hexToPdfColor(String hex) {
    final h = hex.replaceAll('#', '');
    final r = int.parse(h.substring(0, 2), radix: 16) / 255;
    final g = int.parse(h.substring(2, 4), radix: 16) / 255;
    final b = int.parse(h.substring(4, 6), radix: 16) / 255;
    return PdfColor(r, g, b);
  }

  static Future<Uint8List> _buildModernTemplate(
    CVModel cv, {
    required bool isPremium,
  }) async {
    final doc = pw.Document();
    final accent = _hexToPdfColor(cv.accentColor);
    // Load bundled Poppins fonts from assets to avoid runtime platform plugins
    final regularData =
        await rootBundle.load('assets/fonts/Poppins-Regular.ttf');
    final boldData = await rootBundle.load('assets/fonts/Poppins-Bold.ttf');
    final mediumData = await rootBundle.load('assets/fonts/Poppins-Medium.ttf');
    final font = pw.Font.ttf(regularData.buffer.asByteData());
    final fontBold = pw.Font.ttf(boldData.buffer.asByteData());
    final fontMedium = pw.Font.ttf(mediumData.buffer.asByteData());

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(0),
        build: (context) => [
          // Header
          pw.Container(
            color: accent,
            padding:
                const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 32),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        cv.personalInfo.fullName.isEmpty
                            ? 'Your Name'
                            : cv.personalInfo.fullName,
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: 28,
                          color: PdfColors.white,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        cv.personalInfo.jobTitle.isEmpty
                            ? 'Job Title'
                            : cv.personalInfo.jobTitle,
                        style: pw.TextStyle(
                          font: fontMedium,
                          fontSize: 14,
                          color: PdfColors.white,
                        ),
                      ),
                      pw.SizedBox(height: 16),
                      _contactRow(font, cv.personalInfo),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Body
          pw.Container(
            padding: const pw.EdgeInsets.all(40),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (cv.summary != null && cv.summary!.isNotEmpty) ...[
                  _sectionHeader('PROFESSIONAL SUMMARY', accent, fontBold),
                  pw.SizedBox(height: 8),
                  pw.Text(cv.summary!,
                      style: pw.TextStyle(
                          font: font, fontSize: 10, lineSpacing: 4)),
                  pw.SizedBox(height: 20),
                ],
                if (cv.workExperiences.isNotEmpty) ...[
                  _sectionHeader('WORK EXPERIENCE', accent, fontBold),
                  pw.SizedBox(height: 8),
                  ...cv.workExperiences.map((exp) =>
                      _experienceItem(exp, font, fontBold, fontMedium, accent)),
                  pw.SizedBox(height: 12),
                ],
                if (cv.educations.isNotEmpty) ...[
                  _sectionHeader('EDUCATION', accent, fontBold),
                  pw.SizedBox(height: 8),
                  ...cv.educations.map((edu) =>
                      _educationItem(edu, font, fontBold, fontMedium, accent)),
                  pw.SizedBox(height: 12),
                ],
                if (cv.skills.isNotEmpty) ...[
                  _sectionHeader('SKILLS', accent, fontBold),
                  pw.SizedBox(height: 8),
                  _skillsGrid(cv.skills, font, fontMedium, accent),
                  pw.SizedBox(height: 12),
                ],
                if (cv.projects.isNotEmpty) ...[
                  _sectionHeader('PROJECTS', accent, fontBold),
                  pw.SizedBox(height: 8),
                  ...cv.projects.map((p) =>
                      _projectItem(p, font, fontBold, fontMedium, accent)),
                  pw.SizedBox(height: 12),
                ],
                if (cv.certifications.isNotEmpty) ...[
                  _sectionHeader('CERTIFICATIONS', accent, fontBold),
                  pw.SizedBox(height: 8),
                  ...cv.certifications
                      .map((c) => _certItem(c, font, fontBold, accent)),
                  pw.SizedBox(height: 12),
                ],
                if (cv.languages.isNotEmpty) ...[
                  _sectionHeader('LANGUAGES', accent, fontBold),
                  pw.SizedBox(height: 8),
                  _languagesRow(cv.languages, font, fontMedium),
                ],
                if (!isPremium) ...[
                  pw.SizedBox(height: 20),
                  pw.Center(
                    child: pw.Text(
                      'Created with CV/Resume Builder',
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 8,
                        color: PdfColors.grey400,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _contactRow(pw.Font font, PersonalInfo info) {
    final items = <String>[];
    if (info.email.isNotEmpty) {
      items.add(info.email);
    }
    if (info.phone.isNotEmpty) {
      items.add(info.phone);
    }
    if (info.city.isNotEmpty) {
      items.add('${info.city}, ${info.country}');
    }
    if (info.linkedin != null && info.linkedin!.isNotEmpty) {
      items.add(info.linkedin!);
    }

    return pw.Wrap(
      spacing: 16,
      runSpacing: 4,
      children: items
          .map((item) => pw.Text(
                item,
                style: pw.TextStyle(
                    font: font, fontSize: 9, color: PdfColors.white),
              ))
          .toList(),
    );
  }

  static pw.Widget _sectionHeader(
      String title, PdfColor accent, pw.Font fontBold) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
              font: fontBold, fontSize: 11, color: accent, letterSpacing: 1.5),
        ),
        pw.SizedBox(height: 4),
        pw.Container(height: 2, color: accent),
      ],
    );
  }

  static pw.Widget _experienceItem(WorkExperience exp, pw.Font font,
      pw.Font fontBold, pw.Font fontMedium, PdfColor accent) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(exp.position,
                  style: pw.TextStyle(font: fontBold, fontSize: 11)),
              pw.Text(
                exp.isCurrent
                    ? '${exp.startDate} – Present'
                    : '${exp.startDate} – ${exp.endDate ?? ""}',
                style: pw.TextStyle(
                    font: font, fontSize: 9, color: PdfColors.grey600),
              ),
            ],
          ),
          pw.Text(exp.company,
              style:
                  pw.TextStyle(font: fontMedium, fontSize: 10, color: accent)),
          if (exp.description.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(exp.description,
                style: pw.TextStyle(font: font, fontSize: 10, lineSpacing: 3)),
          ],
        ],
      ),
    );
  }

  static pw.Widget _educationItem(Education edu, pw.Font font, pw.Font fontBold,
      pw.Font fontMedium, PdfColor accent) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('${edu.degree} in ${edu.fieldOfStudy}',
                  style: pw.TextStyle(font: fontBold, fontSize: 11)),
              pw.Text(
                edu.isCurrent
                    ? '${edu.startDate} – Present'
                    : '${edu.startDate} – ${edu.endDate ?? ""}',
                style: pw.TextStyle(
                    font: font, fontSize: 9, color: PdfColors.grey600),
              ),
            ],
          ),
          pw.Text(edu.institution,
              style:
                  pw.TextStyle(font: fontMedium, fontSize: 10, color: accent)),
          if (edu.gpa != null)
            pw.Text('GPA: ${edu.gpa}',
                style: pw.TextStyle(font: font, fontSize: 9)),
        ],
      ),
    );
  }

  static pw.Widget _skillsGrid(
      List<Skill> skills, pw.Font font, pw.Font fontMedium, PdfColor accent) {
    final grouped = <String, List<Skill>>{};
    for (final s in skills) {
      grouped.putIfAbsent(s.category, () => []).add(s);
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: grouped.entries
          .map((entry) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(entry.key,
                        style: pw.TextStyle(
                            font: fontMedium, fontSize: 10, color: accent)),
                    pw.SizedBox(height: 4),
                    pw.Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: entry.value
                          .map((s) => pw.Container(
                                padding: const pw.EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: pw.BoxDecoration(
                                  border: pw.Border.all(color: accent),
                                  borderRadius: pw.BorderRadius.circular(4),
                                ),
                                child: pw.Text(s.name,
                                    style:
                                        pw.TextStyle(font: font, fontSize: 9)),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  static pw.Widget _projectItem(Project p, pw.Font font, pw.Font fontBold,
      pw.Font fontMedium, PdfColor accent) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(p.name, style: pw.TextStyle(font: fontBold, fontSize: 11)),
          pw.Text(p.description,
              style: pw.TextStyle(font: font, fontSize: 10, lineSpacing: 3)),
          if (p.technologies.isNotEmpty)
            pw.Text('Tech: ${p.technologies.join(', ')}',
                style:
                    pw.TextStyle(font: fontMedium, fontSize: 9, color: accent)),
        ],
      ),
    );
  }

  static pw.Widget _certItem(
      Certification c, pw.Font font, pw.Font fontBold, PdfColor accent) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(c.name,
                  style: pw.TextStyle(font: fontBold, fontSize: 10)),
              pw.Text(c.issuer,
                  style: pw.TextStyle(font: font, fontSize: 9, color: accent)),
            ],
          ),
          if (c.date != null)
            pw.Text(c.date!,
                style: pw.TextStyle(
                    font: font, fontSize: 9, color: PdfColors.grey600)),
        ],
      ),
    );
  }

  static pw.Widget _languagesRow(
      List<Language> langs, pw.Font font, pw.Font fontMedium) {
    return pw.Wrap(
      spacing: 16,
      runSpacing: 6,
      children: langs
          .map((l) => pw.Text(
                '${l.name} — ${l.proficiency}',
                style: pw.TextStyle(font: fontMedium, fontSize: 10),
              ))
          .toList(),
    );
  }

  // Executive & Creative templates are variations (simplified here; same structure, different layouts)
  static Future<Uint8List> _buildExecutiveTemplate(CVModel cv,
          {required bool isPremium}) =>
      _buildModernTemplate(cv,
          isPremium: isPremium); // Override with distinct layout in production

  static Future<Uint8List> _buildCreativeTemplate(CVModel cv,
          {required bool isPremium}) =>
      _buildModernTemplate(cv, isPremium: isPremium);

  static Future<String> savePDFToFile(Uint8List bytes, String fileName) async {
    final dir = Directory.systemTemp;
    final file = File('${dir.path}/$fileName.pdf');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  static Future<void> printCV(CVModel cv, {bool isPremium = false}) async {
    final bytes = await generatePDF(cv, isPremium: isPremium);
    await Printing.layoutPdf(onLayout: (_) => bytes);
  }
}
