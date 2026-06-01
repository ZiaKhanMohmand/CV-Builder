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
          IconButton(
            icon: Icon(
              Icons.ios_share_outlined,
              size: 20,
              color: _isGenerating ? _gray400 : _gray600,
            ),
            onPressed: _isGenerating ? null : () => _shareCV(context),
          ),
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

// ─── ROUTER ───────────────────────────────────────────────────────────────────
class _CVPreviewWidget extends StatelessWidget {
  final CVModel cv;
  const _CVPreviewWidget({required this.cv});

  @override
  Widget build(BuildContext context) {
    switch (cv.templateId) {
      case 'minimal':
        return _MinimalPreview(cv: cv);
      case 'two_column':
        return _TwoColumnPreview(cv: cv);
      case 'creative':
        return _CreativePreview(cv: cv);
      case 'executive':
        return _ExecutivePreview(cv: cv);
      case 'infographic':
        return _InfographicPreview(cv: cv);
      case 'academic':
        return _AcademicPreview(cv: cv);
      case 'ats_friendly':
        return _AtsPreview(cv: cv);
      default:
        return _ModernPreview(cv: cv);
    }
  }
}

// ─── SHARED HELPERS (file-scope) ──────────────────────────────────────────────
Widget _previewShell({required Widget child}) => Container(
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
      child: child,
    );

Widget _sharedSectionHeader(String title, Color accent) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: accent,
                letterSpacing: 1.8)),
        const SizedBox(height: 5),
        Container(height: 1, color: accent.withOpacity(0.25)),
      ],
    );

Widget _sharedContactChip(IconData icon, String text, Color textColor) =>
    Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: textColor.withOpacity(0.7), size: 11),
      const SizedBox(width: 4),
      Text(text,
          style: TextStyle(color: textColor.withOpacity(0.85), fontSize: 11)),
    ]);

Widget _sharedExperience(WorkExperience exp, Color accent) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
            child: Text(exp.position,
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: Color(0xFF111827))),
          ),
          Text(
            exp.isCurrent
                ? '${exp.startDate} – Present'
                : '${exp.startDate} – ${exp.endDate ?? ""}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
          ),
        ]),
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
      ]),
    );

Widget _sharedEducation(Education edu, Color accent) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
            child: Text('${edu.degree} in ${edu.fieldOfStudy}',
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: Color(0xFF111827))),
          ),
          Text(
            edu.isCurrent
                ? '${edu.startDate} – Present'
                : '${edu.startDate} – ${edu.endDate ?? ""}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
          ),
        ]),
        const SizedBox(height: 1),
        Text(edu.institution,
            style: TextStyle(
                color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
        if (edu.gpa != null)
          Text('GPA: ${edu.gpa}',
              style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
      ]),
    );

Widget _sharedSkills(List<Skill> skills, Color accent) {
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

Widget _sharedProject(Project p, Color accent) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                  fontSize: 10, color: accent, fontWeight: FontWeight.w600)),
        ],
      ]),
    );

Widget _sharedCert(Certification c, Color accent) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: Color(0xFF111827))),
            Text(c.issuer, style: TextStyle(color: accent, fontSize: 11)),
          ]),
          if (c.date != null)
            Text(c.date!,
                style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
        ],
      ),
    );

// ─── MODERN ───────────────────────────────────────────────────────────────────
class _ModernPreview extends StatelessWidget {
  final CVModel cv;
  const _ModernPreview({required this.cv});

  @override
  Widget build(BuildContext context) {
    final accent = Color(int.parse(cv.accentColor.replaceAll('#', '0xFF')));
    final info = cv.personalInfo;

    return _previewShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
          decoration: BoxDecoration(
            color: accent,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(info.fullName.isEmpty ? 'Your Name' : info.fullName,
                style: const TextStyle(
                    color: _white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3)),
            if (info.jobTitle.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(info.jobTitle,
                  style:
                      TextStyle(color: _white.withOpacity(0.8), fontSize: 13)),
            ],
            const SizedBox(height: 14),
            Wrap(spacing: 16, runSpacing: 5, children: [
              if (info.email.isNotEmpty)
                _sharedContactChip(Icons.email_outlined, info.email, _white),
              if (info.phone.isNotEmpty)
                _sharedContactChip(Icons.phone_outlined, info.phone, _white),
              if (info.city.isNotEmpty)
                _sharedContactChip(Icons.location_on_outlined,
                    '${info.city}, ${info.country}', _white),
              if (info.linkedin != null && info.linkedin!.isNotEmpty)
                _sharedContactChip(Icons.link, info.linkedin!, _white),
            ]),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (cv.summary != null && cv.summary!.isNotEmpty) ...[
              _sharedSectionHeader('PROFESSIONAL SUMMARY', accent),
              const SizedBox(height: 10),
              Text(cv.summary!,
                  style: const TextStyle(
                      fontSize: 12, height: 1.65, color: Color(0xFF374151))),
              const SizedBox(height: 20),
            ],
            if (cv.workExperiences.isNotEmpty) ...[
              _sharedSectionHeader('WORK EXPERIENCE', accent),
              const SizedBox(height: 10),
              ...cv.workExperiences.map((e) => _sharedExperience(e, accent)),
              const SizedBox(height: 12),
            ],
            if (cv.educations.isNotEmpty) ...[
              _sharedSectionHeader('EDUCATION', accent),
              const SizedBox(height: 10),
              ...cv.educations.map((e) => _sharedEducation(e, accent)),
              const SizedBox(height: 12),
            ],
            if (cv.skills.isNotEmpty) ...[
              _sharedSectionHeader('SKILLS', accent),
              const SizedBox(height: 10),
              _sharedSkills(cv.skills, accent),
              const SizedBox(height: 16),
            ],
            if (cv.projects.isNotEmpty) ...[
              _sharedSectionHeader('PROJECTS', accent),
              const SizedBox(height: 10),
              ...cv.projects.map((p) => _sharedProject(p, accent)),
              const SizedBox(height: 12),
            ],
            if (cv.certifications.isNotEmpty) ...[
              _sharedSectionHeader('CERTIFICATIONS', accent),
              const SizedBox(height: 10),
              ...cv.certifications.map((c) => _sharedCert(c, accent)),
              const SizedBox(height: 12),
            ],
            if (cv.languages.isNotEmpty) ...[
              _sharedSectionHeader('LANGUAGES', accent),
              const SizedBox(height: 10),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: cv.languages
                    .map((l) => Text('${l.name} — ${l.proficiency}',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF374151))))
                    .toList(),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}

// ─── MINIMAL ──────────────────────────────────────────────────────────────────
class _MinimalPreview extends StatelessWidget {
  final CVModel cv;
  const _MinimalPreview({required this.cv});

  @override
  Widget build(BuildContext context) {
    final accent = Color(int.parse(cv.accentColor.replaceAll('#', '0xFF')));
    final info = cv.personalInfo;

    return _previewShell(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 36, 36, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(info.fullName.isEmpty ? 'Your Name' : info.fullName,
              style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF111827),
                  letterSpacing: -0.5)),
          if (info.jobTitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(info.jobTitle,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7280),
                    letterSpacing: 1.2)),
          ],
          const SizedBox(height: 12),
          Wrap(spacing: 14, runSpacing: 4, children: [
            if (info.email.isNotEmpty)
              _sharedContactChip(
                  Icons.email_outlined, info.email, const Color(0xFF6B7280)),
            if (info.phone.isNotEmpty)
              _sharedContactChip(
                  Icons.phone_outlined, info.phone, const Color(0xFF6B7280)),
            if (info.city.isNotEmpty)
              _sharedContactChip(Icons.location_on_outlined,
                  '${info.city}, ${info.country}', const Color(0xFF6B7280)),
          ]),
          const SizedBox(height: 20),
          Container(height: 0.5, color: const Color(0xFF9CA3AF)),
          const SizedBox(height: 20),
          if (cv.summary != null && cv.summary!.isNotEmpty) ...[
            _minSection('SUMMARY'),
            const SizedBox(height: 8),
            Text(cv.summary!,
                style: const TextStyle(
                    fontSize: 12, height: 1.7, color: Color(0xFF4B5563))),
            const SizedBox(height: 20),
          ],
          if (cv.workExperiences.isNotEmpty) ...[
            _minSection('EXPERIENCE'),
            const SizedBox(height: 10),
            ...cv.workExperiences.map((e) => _sharedExperience(e, accent)),
            const SizedBox(height: 12),
          ],
          if (cv.educations.isNotEmpty) ...[
            _minSection('EDUCATION'),
            const SizedBox(height: 10),
            ...cv.educations.map((e) => _sharedEducation(e, accent)),
            const SizedBox(height: 12),
          ],
          if (cv.skills.isNotEmpty) ...[
            _minSection('SKILLS'),
            const SizedBox(height: 10),
            _sharedSkills(cv.skills, accent),
          ],
          if (cv.projects.isNotEmpty) ...[
            const SizedBox(height: 12),
            _minSection('PROJECTS'),
            const SizedBox(height: 10),
            ...cv.projects.map((p) => _sharedProject(p, accent)),
          ],
          if (cv.certifications.isNotEmpty) ...[
            const SizedBox(height: 12),
            _minSection('CERTIFICATIONS'),
            const SizedBox(height: 10),
            ...cv.certifications.map((c) => _sharedCert(c, accent)),
          ],
          if (cv.languages.isNotEmpty) ...[
            const SizedBox(height: 12),
            _minSection('LANGUAGES'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              children: cv.languages
                  .map((l) => Text('${l.name} — ${l.proficiency}',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF374151))))
                  .toList(),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _minSection(String title) => Text(title,
      style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          letterSpacing: 2.5,
          color: Color(0xFF9CA3AF)));
}

// ─── TWO COLUMN ───────────────────────────────────────────────────────────────
class _TwoColumnPreview extends StatelessWidget {
  final CVModel cv;
  const _TwoColumnPreview({required this.cv});

  @override
  Widget build(BuildContext context) {
    final accent = Color(int.parse(cv.accentColor.replaceAll('#', '0xFF')));
    final info = cv.personalInfo;

    return _previewShell(
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // LEFT SIDEBAR
          Container(
            width: 180,
            decoration: BoxDecoration(
              color: accent,
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(6)),
            ),
            padding: const EdgeInsets.fromLTRB(18, 28, 18, 28),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                    color: _white.withOpacity(0.25), shape: BoxShape.circle),
                child: const Icon(Icons.person, color: _white, size: 30),
              ),
              const SizedBox(height: 14),
              Text(info.fullName.isEmpty ? 'Your Name' : info.fullName,
                  style: const TextStyle(
                      color: _white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.3)),
              if (info.jobTitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(info.jobTitle,
                    style: TextStyle(
                        color: _white.withOpacity(0.75), fontSize: 10)),
              ],
              const SizedBox(height: 18),
              _sidebarSection('CONTACT'),
              const SizedBox(height: 6),
              if (info.email.isNotEmpty)
                _sidebarItem(Icons.email_outlined, info.email),
              if (info.phone.isNotEmpty)
                _sidebarItem(Icons.phone_outlined, info.phone),
              if (info.city.isNotEmpty)
                _sidebarItem(Icons.location_on_outlined,
                    '${info.city}, ${info.country}'),
              if (cv.skills.isNotEmpty) ...[
                const SizedBox(height: 16),
                _sidebarSection('SKILLS'),
                const SizedBox(height: 6),
                ...cv.skills.take(8).map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(s.name,
                          style: TextStyle(
                              color: _white.withOpacity(0.85), fontSize: 10)),
                    )),
              ],
              if (cv.languages.isNotEmpty) ...[
                const SizedBox(height: 16),
                _sidebarSection('LANGUAGES'),
                const SizedBox(height: 6),
                ...cv.languages.map((l) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('${l.name}\n${l.proficiency}',
                          style: TextStyle(
                              color: _white.withOpacity(0.85), fontSize: 10)),
                    )),
              ],
            ]),
          ),
          // RIGHT CONTENT
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (cv.summary != null && cv.summary!.isNotEmpty) ...[
                      _sharedSectionHeader('ABOUT ME', accent),
                      const SizedBox(height: 8),
                      Text(cv.summary!,
                          style: const TextStyle(
                              fontSize: 11,
                              height: 1.65,
                              color: Color(0xFF4B5563))),
                      const SizedBox(height: 18),
                    ],
                    if (cv.workExperiences.isNotEmpty) ...[
                      _sharedSectionHeader('WORK EXPERIENCE', accent),
                      const SizedBox(height: 10),
                      ...cv.workExperiences
                          .map((e) => _sharedExperience(e, accent)),
                      const SizedBox(height: 12),
                    ],
                    if (cv.educations.isNotEmpty) ...[
                      _sharedSectionHeader('EDUCATION', accent),
                      const SizedBox(height: 10),
                      ...cv.educations.map((e) => _sharedEducation(e, accent)),
                      const SizedBox(height: 12),
                    ],
                    if (cv.projects.isNotEmpty) ...[
                      _sharedSectionHeader('PROJECTS', accent),
                      const SizedBox(height: 10),
                      ...cv.projects.map((p) => _sharedProject(p, accent)),
                    ],
                    if (cv.certifications.isNotEmpty) ...[
                      _sharedSectionHeader('CERTIFICATIONS', accent),
                      const SizedBox(height: 10),
                      ...cv.certifications.map((c) => _sharedCert(c, accent)),
                    ],
                  ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _sidebarSection(String title) => Text(title,
      style: TextStyle(
          color: _white.withOpacity(0.55),
          fontSize: 8,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.8));

  Widget _sidebarItem(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(children: [
          Icon(icon, color: _white.withOpacity(0.65), size: 10),
          const SizedBox(width: 5),
          Expanded(
            child: Text(text,
                style: TextStyle(color: _white.withOpacity(0.85), fontSize: 9),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ),
        ]),
      );
}

// ─── CREATIVE ─────────────────────────────────────────────────────────────────
class _CreativePreview extends StatelessWidget {
  final CVModel cv;
  const _CreativePreview({required this.cv});

  @override
  Widget build(BuildContext context) {
    final accent = Color(int.parse(cv.accentColor.replaceAll('#', '0xFF')));
    final info = cv.personalInfo;

    return _previewShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(32, 32, 32, 28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [accent, accent.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child: Row(children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                  color: _white.withOpacity(0.25),
                  shape: BoxShape.circle,
                  border: Border.all(color: _white.withOpacity(0.6), width: 2)),
              child: const Icon(Icons.person, color: _white, size: 34),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(info.fullName.isEmpty ? 'Your Name' : info.fullName,
                        style: const TextStyle(
                            color: _white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3)),
                    if (info.jobTitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(info.jobTitle,
                          style: TextStyle(
                              color: _white.withOpacity(0.8), fontSize: 12)),
                    ],
                    const SizedBox(height: 10),
                    Wrap(spacing: 12, runSpacing: 4, children: [
                      if (info.email.isNotEmpty)
                        _sharedContactChip(
                            Icons.email_outlined, info.email, _white),
                      if (info.phone.isNotEmpty)
                        _sharedContactChip(
                            Icons.phone_outlined, info.phone, _white),
                    ]),
                  ]),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (cv.summary != null && cv.summary!.isNotEmpty) ...[
              _creativeHeader('ABOUT', accent),
              const SizedBox(height: 8),
              Text(cv.summary!,
                  style: const TextStyle(
                      fontSize: 12, height: 1.65, color: Color(0xFF374151))),
              const SizedBox(height: 20),
            ],
            if (cv.workExperiences.isNotEmpty) ...[
              _creativeHeader('EXPERIENCE', accent),
              const SizedBox(height: 10),
              ...cv.workExperiences.map((e) => _sharedExperience(e, accent)),
              const SizedBox(height: 12),
            ],
            if (cv.educations.isNotEmpty) ...[
              _creativeHeader('EDUCATION', accent),
              const SizedBox(height: 10),
              ...cv.educations.map((e) => _sharedEducation(e, accent)),
              const SizedBox(height: 12),
            ],
            if (cv.skills.isNotEmpty) ...[
              _creativeHeader('SKILLS', accent),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: cv.skills
                    .map((s) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: accent.withOpacity(0.3)),
                          ),
                          child: Text(s.name,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: accent,
                                  fontWeight: FontWeight.w500)),
                        ))
                    .toList(),
              ),
            ],
            if (cv.projects.isNotEmpty) ...[
              const SizedBox(height: 16),
              _creativeHeader('PROJECTS', accent),
              const SizedBox(height: 10),
              ...cv.projects.map((p) => _sharedProject(p, accent)),
            ],
            if (cv.certifications.isNotEmpty) ...[
              const SizedBox(height: 12),
              _creativeHeader('CERTIFICATIONS', accent),
              const SizedBox(height: 10),
              ...cv.certifications.map((c) => _sharedCert(c, accent)),
            ],
            if (cv.languages.isNotEmpty) ...[
              const SizedBox(height: 12),
              _creativeHeader('LANGUAGES', accent),
              const SizedBox(height: 10),
              Wrap(
                spacing: 16,
                children: cv.languages
                    .map((l) => Text('${l.name} — ${l.proficiency}',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF374151))))
                    .toList(),
              ),
            ],
          ]),
        ),
      ]),
    );
  }

  Widget _creativeHeader(String title, Color accent) => Row(children: [
        Container(
            width: 4,
            height: 16,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
                color: accent, borderRadius: BorderRadius.circular(2))),
        Text(title,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: accent,
                letterSpacing: 1.5)),
      ]);
}

// ─── EXECUTIVE ────────────────────────────────────────────────────────────────
class _ExecutivePreview extends StatelessWidget {
  final CVModel cv;
  const _ExecutivePreview({required this.cv});

  @override
  Widget build(BuildContext context) {
    final accent = Color(int.parse(cv.accentColor.replaceAll('#', '0xFF')));
    final info = cv.personalInfo;

    return _previewShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(36, 32, 36, 28),
          decoration: BoxDecoration(
            color: accent,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(info.fullName.isEmpty ? 'Your Name' : info.fullName,
                style: const TextStyle(
                    color: _white,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5)),
            if (info.jobTitle.isNotEmpty) ...[
              const SizedBox(height: 5),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  border: Border.all(color: _white.withOpacity(0.5)),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(info.jobTitle,
                    style: TextStyle(
                        color: _white.withOpacity(0.9),
                        fontSize: 11,
                        letterSpacing: 1.5)),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(spacing: 0, children: [
              if (info.email.isNotEmpty) ...[
                Text(info.email,
                    style: TextStyle(
                        color: _white.withOpacity(0.8), fontSize: 10)),
                if (info.phone.isNotEmpty || info.city.isNotEmpty)
                  Text('  ·  ',
                      style: TextStyle(color: _white.withOpacity(0.5))),
              ],
              if (info.phone.isNotEmpty) ...[
                Text(info.phone,
                    style: TextStyle(
                        color: _white.withOpacity(0.8), fontSize: 10)),
                if (info.city.isNotEmpty)
                  Text('  ·  ',
                      style: TextStyle(color: _white.withOpacity(0.5))),
              ],
              if (info.city.isNotEmpty)
                Text('${info.city}, ${info.country}',
                    style: TextStyle(
                        color: _white.withOpacity(0.8), fontSize: 10)),
            ]),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(36, 28, 36, 36),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (cv.summary != null && cv.summary!.isNotEmpty) ...[
              _execSection('EXECUTIVE SUMMARY', accent),
              const SizedBox(height: 10),
              Text(cv.summary!,
                  style: const TextStyle(
                      fontSize: 12, height: 1.7, color: Color(0xFF374151))),
              const SizedBox(height: 24),
            ],
            if (cv.workExperiences.isNotEmpty) ...[
              _execSection('PROFESSIONAL EXPERIENCE', accent),
              const SizedBox(height: 10),
              ...cv.workExperiences.map((e) => _sharedExperience(e, accent)),
              const SizedBox(height: 16),
            ],
            if (cv.educations.isNotEmpty) ...[
              _execSection('EDUCATION', accent),
              const SizedBox(height: 10),
              ...cv.educations.map((e) => _sharedEducation(e, accent)),
              const SizedBox(height: 16),
            ],
            if (cv.skills.isNotEmpty) ...[
              _execSection('CORE COMPETENCIES', accent),
              const SizedBox(height: 10),
              _sharedSkills(cv.skills, accent),
            ],
            if (cv.projects.isNotEmpty) ...[
              const SizedBox(height: 16),
              _execSection('PROJECTS', accent),
              const SizedBox(height: 10),
              ...cv.projects.map((p) => _sharedProject(p, accent)),
            ],
            if (cv.certifications.isNotEmpty) ...[
              const SizedBox(height: 16),
              _execSection('CERTIFICATIONS', accent),
              const SizedBox(height: 10),
              ...cv.certifications.map((c) => _sharedCert(c, accent)),
            ],
            if (cv.languages.isNotEmpty) ...[
              const SizedBox(height: 16),
              _execSection('LANGUAGES', accent),
              const SizedBox(height: 10),
              Wrap(
                spacing: 16,
                children: cv.languages
                    .map((l) => Text('${l.name} — ${l.proficiency}',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF374151))))
                    .toList(),
              ),
            ],
          ]),
        ),
      ]),
    );
  }

  Widget _execSection(String title, Color accent) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: accent,
                  letterSpacing: 2)),
          const SizedBox(height: 6),
          Container(height: 2, color: accent),
        ],
      );
}

// ─── INFOGRAPHIC ──────────────────────────────────────────────────────────────
class _InfographicPreview extends StatelessWidget {
  final CVModel cv;
  const _InfographicPreview({required this.cv});

  static const _langLevels = {
    'Beginner': 0.15,
    'Elementary': 0.3,
    'Intermediate': 0.55,
    'Upper-Intermediate': 0.7,
    'Advanced': 0.85,
    'Native': 1.0,
  };

  @override
  Widget build(BuildContext context) {
    final accent = Color(int.parse(cv.accentColor.replaceAll('#', '0xFF')));
    final info = cv.personalInfo;

    return _previewShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
          decoration: BoxDecoration(
            color: accent,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(info.fullName.isEmpty ? 'Your Name' : info.fullName,
                style: const TextStyle(
                    color: _white, fontSize: 22, fontWeight: FontWeight.w700)),
            if (info.jobTitle.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(info.jobTitle,
                  style:
                      TextStyle(color: _white.withOpacity(0.8), fontSize: 12)),
            ],
            const SizedBox(height: 10),
            Wrap(spacing: 12, runSpacing: 4, children: [
              if (info.email.isNotEmpty)
                _sharedContactChip(Icons.email_outlined, info.email, _white),
              if (info.phone.isNotEmpty)
                _sharedContactChip(Icons.phone_outlined, info.phone, _white),
              if (info.city.isNotEmpty)
                _sharedContactChip(Icons.location_on_outlined,
                    '${info.city}, ${info.country}', _white),
            ]),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Left: summary + experience + education
            Expanded(
              flex: 3,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (cv.summary != null && cv.summary!.isNotEmpty) ...[
                      _sharedSectionHeader('ABOUT', accent),
                      const SizedBox(height: 8),
                      Text(cv.summary!,
                          style: const TextStyle(
                              fontSize: 11,
                              height: 1.6,
                              color: Color(0xFF4B5563))),
                      const SizedBox(height: 16),
                    ],
                    if (cv.workExperiences.isNotEmpty) ...[
                      _sharedSectionHeader('EXPERIENCE', accent),
                      const SizedBox(height: 10),
                      ...cv.workExperiences
                          .map((e) => _sharedExperience(e, accent)),
                    ],
                    if (cv.educations.isNotEmpty) ...[
                      _sharedSectionHeader('EDUCATION', accent),
                      const SizedBox(height: 10),
                      ...cv.educations.map((e) => _sharedEducation(e, accent)),
                    ],
                    if (cv.projects.isNotEmpty) ...[
                      _sharedSectionHeader('PROJECTS', accent),
                      const SizedBox(height: 10),
                      ...cv.projects.map((p) => _sharedProject(p, accent)),
                    ],
                  ]),
            ),
            const SizedBox(width: 20),
            // Right: skill bars + language bars
            SizedBox(
              width: 140,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (cv.skills.isNotEmpty) ...[
                      _sharedSectionHeader('SKILLS', accent),
                      const SizedBox(height: 10),
                      ...cv.skills.take(8).map((s) => _skillBar(s, accent)),
                    ],
                    if (cv.languages.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _sharedSectionHeader('LANGUAGES', accent),
                      const SizedBox(height: 10),
                      ...cv.languages.map((l) => _langBar(l, accent)),
                    ],
                    if (cv.certifications.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _sharedSectionHeader('CERTS', accent),
                      const SizedBox(height: 10),
                      ...cv.certifications.map((c) => _sharedCert(c, accent)),
                    ],
                  ]),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _skillBar(Skill skill, Color accent) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(skill.name,
              style: const TextStyle(fontSize: 10, color: Color(0xFF374151))),
          const SizedBox(height: 3),
          Stack(children: [
            Container(
                height: 5,
                decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(3))),
            FractionallySizedBox(
              widthFactor: 0.75,
              child: Container(
                  height: 5,
                  decoration: BoxDecoration(
                      color: accent, borderRadius: BorderRadius.circular(3))),
            ),
          ]),
        ]),
      );

  Widget _langBar(Language lang, Color accent) {
    final fill = _langLevels[lang.proficiency] ?? 0.5;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${lang.name} (${lang.proficiency})',
            style: const TextStyle(fontSize: 10, color: Color(0xFF374151))),
        const SizedBox(height: 3),
        Stack(children: [
          Container(
              height: 5,
              decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(3))),
          FractionallySizedBox(
            widthFactor: fill,
            child: Container(
                height: 5,
                decoration: BoxDecoration(
                    color: accent, borderRadius: BorderRadius.circular(3))),
          ),
        ]),
      ]),
    );
  }
}

// ─── ACADEMIC ─────────────────────────────────────────────────────────────────
class _AcademicPreview extends StatelessWidget {
  final CVModel cv;
  const _AcademicPreview({required this.cv});

  @override
  Widget build(BuildContext context) {
    final accent = Color(int.parse(cv.accentColor.replaceAll('#', '0xFF')));
    final info = cv.personalInfo;

    return _previewShell(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 36, 40, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Text(info.fullName.isEmpty ? 'Your Name' : info.fullName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                  letterSpacing: -0.3)),
          if (info.jobTitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(info.jobTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
          ],
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              if (info.email.isNotEmpty)
                _sharedContactChip(
                    Icons.email_outlined, info.email, const Color(0xFF6B7280)),
              if (info.phone.isNotEmpty)
                _sharedContactChip(
                    Icons.phone_outlined, info.phone, const Color(0xFF6B7280)),
              if (info.city.isNotEmpty)
                _sharedContactChip(Icons.location_on_outlined,
                    '${info.city}, ${info.country}', const Color(0xFF6B7280)),
            ],
          ),
          const SizedBox(height: 20),
          Container(height: 2, color: accent),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (cv.summary != null && cv.summary!.isNotEmpty) ...[
                _acadSection('RESEARCH INTERESTS', accent),
                const SizedBox(height: 8),
                Text(cv.summary!,
                    style: const TextStyle(
                        fontSize: 12, height: 1.65, color: Color(0xFF374151))),
                const SizedBox(height: 22),
              ],
              if (cv.educations.isNotEmpty) ...[
                _acadSection('EDUCATION', accent),
                const SizedBox(height: 10),
                ...cv.educations.map((e) => _sharedEducation(e, accent)),
                const SizedBox(height: 22),
              ],
              if (cv.workExperiences.isNotEmpty) ...[
                _acadSection('ACADEMIC POSITIONS', accent),
                const SizedBox(height: 10),
                ...cv.workExperiences.map((e) => _sharedExperience(e, accent)),
                const SizedBox(height: 22),
              ],
              if (cv.skills.isNotEmpty) ...[
                _acadSection('SKILLS & EXPERTISE', accent),
                const SizedBox(height: 10),
                _sharedSkills(cv.skills, accent),
              ],
              if (cv.projects.isNotEmpty) ...[
                const SizedBox(height: 22),
                _acadSection('PUBLICATIONS / PROJECTS', accent),
                const SizedBox(height: 10),
                ...cv.projects.map((p) => _sharedProject(p, accent)),
              ],
              if (cv.certifications.isNotEmpty) ...[
                const SizedBox(height: 22),
                _acadSection('CERTIFICATIONS', accent),
                const SizedBox(height: 10),
                ...cv.certifications.map((c) => _sharedCert(c, accent)),
              ],
              if (cv.languages.isNotEmpty) ...[
                const SizedBox(height: 22),
                _acadSection('LANGUAGES', accent),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 16,
                  children: cv.languages
                      .map((l) => Text('${l.name} (${l.proficiency})',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF374151))))
                      .toList(),
                ),
              ],
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _acadSection(String title, Color accent) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: accent,
                  letterSpacing: 1.5)),
          const SizedBox(height: 4),
          Container(height: 1, color: accent.withOpacity(0.4)),
        ],
      );
}

// ─── ATS-FRIENDLY ─────────────────────────────────────────────────────────────
class _AtsPreview extends StatelessWidget {
  final CVModel cv;
  const _AtsPreview({required this.cv});

  @override
  Widget build(BuildContext context) {
    final accent = Color(int.parse(cv.accentColor.replaceAll('#', '0xFF')));
    final info = cv.personalInfo;

    return _previewShell(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 32, 36, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(info.fullName.isEmpty ? 'Your Name' : info.fullName,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827))),
          if (info.jobTitle.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(info.jobTitle,
                style: const TextStyle(fontSize: 13, color: Color(0xFF374151))),
          ],
          const SizedBox(height: 8),
          Text(
            [
              if (info.email.isNotEmpty) info.email,
              if (info.phone.isNotEmpty) info.phone,
              if (info.city.isNotEmpty) '${info.city}, ${info.country}',
              if (info.linkedin != null && info.linkedin!.isNotEmpty)
                info.linkedin!,
            ].join('  |  '),
            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: const Color(0xFFD1D5DB)),
          const SizedBox(height: 16),
          if (cv.summary != null && cv.summary!.isNotEmpty) ...[
            _atsSection('PROFESSIONAL SUMMARY'),
            const SizedBox(height: 8),
            Text(cv.summary!,
                style: const TextStyle(
                    fontSize: 12, height: 1.65, color: Color(0xFF374151))),
            const SizedBox(height: 16),
            Container(height: 1, color: const Color(0xFFE5E7EB)),
            const SizedBox(height: 16),
          ],
          if (cv.workExperiences.isNotEmpty) ...[
            _atsSection('WORK EXPERIENCE'),
            const SizedBox(height: 10),
            ...cv.workExperiences.map((e) => _sharedExperience(e, accent)),
            Container(height: 1, color: const Color(0xFFE5E7EB)),
            const SizedBox(height: 16),
          ],
          if (cv.educations.isNotEmpty) ...[
            _atsSection('EDUCATION'),
            const SizedBox(height: 10),
            ...cv.educations.map((e) => _sharedEducation(e, accent)),
            Container(height: 1, color: const Color(0xFFE5E7EB)),
            const SizedBox(height: 16),
          ],
          if (cv.skills.isNotEmpty) ...[
            _atsSection('SKILLS'),
            const SizedBox(height: 10),
            Text(cv.skills.map((s) => s.name).join(', '),
                style: const TextStyle(fontSize: 12, color: Color(0xFF374151))),
          ],
          if (cv.projects.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(height: 1, color: const Color(0xFFE5E7EB)),
            const SizedBox(height: 16),
            _atsSection('PROJECTS'),
            const SizedBox(height: 10),
            ...cv.projects.map((p) => _sharedProject(p, accent)),
          ],
          if (cv.certifications.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(height: 1, color: const Color(0xFFE5E7EB)),
            const SizedBox(height: 16),
            _atsSection('CERTIFICATIONS'),
            const SizedBox(height: 10),
            ...cv.certifications.map((c) => _sharedCert(c, accent)),
          ],
          if (cv.languages.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(height: 1, color: const Color(0xFFE5E7EB)),
            const SizedBox(height: 16),
            _atsSection('LANGUAGES'),
            const SizedBox(height: 10),
            Text(
              cv.languages
                  .map((l) => '${l.name} (${l.proficiency})')
                  .join(', '),
              style: const TextStyle(fontSize: 12, color: Color(0xFF374151)),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _atsSection(String title) => Text(title,
      style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF111827),
          letterSpacing: 1));
}
