// lib/screens/preview/preview_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/cv_provider.dart';
import '../../services/pdf_service.dart';
import '../../services/premium_service.dart';
import '../../theme/app_theme.dart';
import '../../models/cv_model.dart';

// ─── DESIGN TOKENS ────────────────────────────────────────────────────────────
const _teal600 = Color(0xFF0F6E56);
const _teal50 = Color(0xFFE1F5EE);
const _gray900 = Color(0xFF1A1A1A);
const _gray600 = Color(0xFF4B5563);
const _gray400 = Color(0xFF9CA3AF);
const _gray200 = Color(0xFFE5E7EB);
const _gray100 = Color(0xFFF3F4F6);
const _white = Color(0xFFFFFFFF);
// ─────────────────────────────────────────────────────────────────────────────

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD1D5DB),
      appBar: AppBar(
        backgroundColor: _white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: _gray200),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: _gray900),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Preview',
          style: TextStyle(
              fontSize: 17, fontWeight: FontWeight.w600, color: _gray900),
        ),
        actions: [
          // Share icon
          IconButton(
            icon: Icon(
              Icons.ios_share_outlined,
              size: 20,
              color: _isGenerating ? _gray400 : _gray600,
            ),
            onPressed: _isGenerating ? null : () => _shareCV(context),
          ),
          // Export PDF button
          Padding(
            padding: const EdgeInsets.only(right: 14, left: 2),
            child: GestureDetector(
              onTap: _isGenerating ? null : () => _exportPDF(context),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: _isGenerating ? _gray100 : _teal600,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _isGenerating
                        ? const SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: _teal600),
                          )
                        : const Icon(Icons.picture_as_pdf_outlined,
                            size: 14, color: _white),
                    const SizedBox(width: 6),
                    Text(
                      _isGenerating ? 'Generating…' : 'Export PDF',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _isGenerating ? _gray400 : _white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<CVProvider>(
        builder: (context, provider, _) {
          final cv = provider.currentCV;
          if (cv == null) {
            return const Center(
              child: Text('No CV selected',
                  style: TextStyle(color: _gray400, fontSize: 14)),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: _CVPreviewWidget(cv: cv),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── LOGIC — UNTOUCHED ──────────────────────────────────────────────────────
  Future<void> _exportPDF(BuildContext context) async {
    setState(() => _isGenerating = true);
    try {
      final cv = context.read<CVProvider>().currentCV!;
      final isPremium = context.read<PremiumService>().isPremium;
      final bytes = await PDFService.generatePDF(cv, isPremium: isPremium);
      final path =
          await PDFService.savePDFToFile(bytes, cv.title.replaceAll(' ', '_'));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF saved: $path'),
            backgroundColor: _teal600,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            action: SnackBarAction(
              label: 'Share',
              textColor: _white,
              onPressed: () => Share.shareXFiles([XFile(path)]),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _shareCV(BuildContext context) async {
    setState(() => _isGenerating = true);
    try {
      final cv = context.read<CVProvider>().currentCV!;
      final isPremium = context.read<PremiumService>().isPremium;
      final bytes = await PDFService.generatePDF(cv, isPremium: isPremium);
      final path =
          await PDFService.savePDFToFile(bytes, cv.title.replaceAll(' ', '_'));
      await Share.shareXFiles([XFile(path)],
          text: '${cv.personalInfo.fullName} - Resume');
    } finally {
      setState(() => _isGenerating = false);
    }
  }
}

// ─── CV PREVIEW WIDGET ────────────────────────────────────────────────────────
class _CVPreviewWidget extends StatelessWidget {
  final CVModel cv;
  const _CVPreviewWidget({required this.cv});

  @override
  Widget build(BuildContext context) {
    final accent = Color(int.parse(cv.accentColor.replaceAll('#', '0xFF')));
    final info = cv.personalInfo;

    return Container(
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── CV HEADER ───────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
            decoration: BoxDecoration(
              color: accent,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.fullName.isEmpty ? 'Your Name' : info.fullName,
                  style: const TextStyle(
                    color: _white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                if (info.jobTitle.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    info.jobTitle,
                    style:
                        TextStyle(color: _white.withOpacity(0.8), fontSize: 13),
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 16,
                  runSpacing: 5,
                  children: [
                    if (info.email.isNotEmpty)
                      _contactChip(Icons.email_outlined, info.email),
                    if (info.phone.isNotEmpty)
                      _contactChip(Icons.phone_outlined, info.phone),
                    if (info.city.isNotEmpty)
                      _contactChip(Icons.location_on_outlined,
                          '${info.city}, ${info.country}'),
                    if (info.linkedin != null && info.linkedin!.isNotEmpty)
                      _contactChip(Icons.link, info.linkedin!),
                  ],
                ),
              ],
            ),
          ),

          // ── CV BODY ─────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (cv.summary != null && cv.summary!.isNotEmpty) ...[
                  _sectionHeader('PROFESSIONAL SUMMARY', accent),
                  const SizedBox(height: 10),
                  Text(cv.summary!,
                      style: const TextStyle(
                          fontSize: 12,
                          height: 1.65,
                          color: Color(0xFF374151))),
                  const SizedBox(height: 20),
                ],
                if (cv.workExperiences.isNotEmpty) ...[
                  _sectionHeader('WORK EXPERIENCE', accent),
                  const SizedBox(height: 10),
                  ...cv.workExperiences.map((e) => _experienceItem(e, accent)),
                  const SizedBox(height: 12),
                ],
                if (cv.educations.isNotEmpty) ...[
                  _sectionHeader('EDUCATION', accent),
                  const SizedBox(height: 10),
                  ...cv.educations.map((e) => _educationItem(e, accent)),
                  const SizedBox(height: 12),
                ],
                if (cv.skills.isNotEmpty) ...[
                  _sectionHeader('SKILLS', accent),
                  const SizedBox(height: 10),
                  _skillsWidget(cv.skills, accent),
                  const SizedBox(height: 16),
                ],
                if (cv.projects.isNotEmpty) ...[
                  _sectionHeader('PROJECTS', accent),
                  const SizedBox(height: 10),
                  ...cv.projects.map((p) => _projectItem(p, accent)),
                  const SizedBox(height: 12),
                ],
                if (cv.certifications.isNotEmpty) ...[
                  _sectionHeader('CERTIFICATIONS', accent),
                  const SizedBox(height: 10),
                  ...cv.certifications.map((c) => _certItem(c, accent)),
                  const SizedBox(height: 12),
                ],
                if (cv.languages.isNotEmpty) ...[
                  _sectionHeader('LANGUAGES', accent),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    children: cv.languages
                        .map((l) => Text(
                              '${l.name} — ${l.proficiency}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF374151)),
                            ))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── HELPERS — UI ONLY ─────────────────────────────────────────────────────
  Widget _contactChip(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: _white.withOpacity(0.7), size: 11),
          const SizedBox(width: 4),
          Text(text,
              style: TextStyle(color: _white.withOpacity(0.85), fontSize: 11)),
        ],
      );

  Widget _sectionHeader(String title, Color accent) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: accent,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 5),
          Container(height: 1, color: accent.withOpacity(0.25)),
        ],
      );

  Widget _experienceItem(WorkExperience exp, Color accent) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(exp.position,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: Color(0xFF111827))),
                Text(
                  exp.isCurrent
                      ? '${exp.startDate} – Present'
                      : '${exp.startDate} – ${exp.endDate ?? ""}',
                  style:
                      const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                ),
              ],
            ),
            const SizedBox(height: 1),
            Text(exp.company,
                style: TextStyle(
                    color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
            if (exp.description.isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(exp.description,
                  style: const TextStyle(
                      fontSize: 11, height: 1.6, color: Color(0xFF4B5563))),
            ],
          ],
        ),
      );

  Widget _educationItem(Education edu, Color accent) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${edu.degree} in ${edu.fieldOfStudy}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: Color(0xFF111827))),
                Text(
                  edu.isCurrent
                      ? '${edu.startDate} – Present'
                      : '${edu.startDate} – ${edu.endDate ?? ""}',
                  style:
                      const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                ),
              ],
            ),
            const SizedBox(height: 1),
            Text(edu.institution,
                style: TextStyle(
                    color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
            if (edu.gpa != null)
              Text('GPA: ${edu.gpa}',
                  style:
                      const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
          ],
        ),
      );

  Widget _skillsWidget(List<Skill> skills, Color accent) {
    final grouped = <String, List<Skill>>{};
    for (final s in skills) {
      grouped.putIfAbsent(s.category, () => []).add(s);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries
          .map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(entry.key,
                          style: TextStyle(
                              fontSize: 11,
                              color: accent,
                              fontWeight: FontWeight.w600)),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: entry.value
                            .map((s) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: accent.withOpacity(0.07),
                                    border: Border.all(
                                        color: accent.withOpacity(0.2)),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(s.name,
                                      style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF374151))),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  Widget _projectItem(Project p, Color accent) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(p.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: Color(0xFF111827))),
            const SizedBox(height: 3),
            Text(p.description,
                style: const TextStyle(
                    fontSize: 11, height: 1.55, color: Color(0xFF4B5563))),
            if (p.technologies.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text('Tech: ${p.technologies.join(', ')}',
                  style: TextStyle(
                      fontSize: 10,
                      color: accent,
                      fontWeight: FontWeight.w600)),
            ],
          ],
        ),
      );

  Widget _certItem(Certification c, Color accent) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Color(0xFF111827))),
                Text(c.issuer, style: TextStyle(color: accent, fontSize: 11)),
              ],
            ),
            if (c.date != null)
              Text(c.date!,
                  style:
                      const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
          ],
        ),
      );
}
