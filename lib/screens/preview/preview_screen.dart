// lib/screens/preview/preview_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/cv_provider.dart';
import '../../services/pdf_service.dart';
import '../../services/premium_service.dart';
import '../../theme/app_theme.dart';
import '../../models/cv_model.dart';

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
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text('Preview'),
        backgroundColor: AppTheme.bgCard,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: _isGenerating ? null : () => _shareCV(context),
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: _isGenerating ? null : () => _exportPDF(context),
              icon: _isGenerating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.picture_as_pdf, size: 18),
              label: Text(_isGenerating ? 'Generating...' : 'Export PDF'),
              style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
            ),
          ),
        ],
      ),
      body: Consumer<CVProvider>(
        builder: (context, provider, _) {
          final cv = provider.currentCV;
          if (cv == null) return const Center(child: Text('No CV selected'));
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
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
            action: SnackBarAction(
                label: 'Share',
                onPressed: () => Share.shareXFiles([XFile(path)])),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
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

/// Live in-app CV preview widget
class _CVPreviewWidget extends StatelessWidget {
  final CVModel cv;
  const _CVPreviewWidget({required this.cv});

  @override
  Widget build(BuildContext context) {
    final accentHex = cv.accentColor;
    final accent = Color(int.parse(accentHex.replaceAll('#', '0xFF')));
    final info = cv.personalInfo;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha((0.15 * 255).round()),
              blurRadius: 20,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
            color: accent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.fullName.isEmpty ? 'Your Name' : info.fullName,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700),
                ),
                if (info.jobTitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(info.jobTitle,
                      style: TextStyle(
                          color: Colors.white.withAlpha((0.85 * 255).round()),
                          fontSize: 14)),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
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

          // Body
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (cv.summary != null && cv.summary!.isNotEmpty) ...[
                  _sectionHeader('PROFESSIONAL SUMMARY', accent),
                  const SizedBox(height: 10),
                  Text(cv.summary!,
                      style: const TextStyle(
                          fontSize: 12, height: 1.6, color: Color(0xFF374151))),
                  const SizedBox(height: 20),
                ],
                if (cv.workExperiences.isNotEmpty) ...[
                  _sectionHeader('WORK EXPERIENCE', accent),
                  const SizedBox(height: 10),
                  ...cv.workExperiences
                      .map((exp) => _experienceItem(exp, accent)),
                  const SizedBox(height: 12),
                ],
                if (cv.educations.isNotEmpty) ...[
                  _sectionHeader('EDUCATION', accent),
                  const SizedBox(height: 10),
                  ...cv.educations.map((edu) => _educationItem(edu, accent)),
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
                    children: cv.languages
                        .map((l) => Text(
                              '${l.name} — ${l.proficiency}',
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w500),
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

  Widget _contactChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 12),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(
                color: Colors.white.withAlpha((0.85 * 255).round()),
                fontSize: 11)),
      ],
    );
  }

  Widget _sectionHeader(String title, Color accent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: accent,
                letterSpacing: 1.5)),
        const SizedBox(height: 4),
        Container(height: 1.5, color: accent),
      ],
    );
  }

  Widget _experienceItem(WorkExperience exp, Color accent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(exp.position,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
              Text(
                exp.isCurrent
                    ? '${exp.startDate} – Present'
                    : '${exp.startDate} – ${exp.endDate ?? ""}',
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
            ],
          ),
          Text(exp.company,
              style: TextStyle(
                  color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
          if (exp.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(exp.description,
                style: const TextStyle(
                    fontSize: 11, height: 1.5, color: Color(0xFF4B5563))),
          ],
        ],
      ),
    );
  }

  Widget _educationItem(Education edu, Color accent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${edu.degree} in ${edu.fieldOfStudy}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
              Text(
                edu.isCurrent
                    ? '${edu.startDate} – Present'
                    : '${edu.startDate} – ${edu.endDate ?? ""}',
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
            ],
          ),
          Text(edu.institution,
              style: TextStyle(
                  color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
          if (edu.gpa != null)
            Text('GPA: ${edu.gpa}',
                style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        ],
      ),
    );
  }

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
                        spacing: 6,
                        runSpacing: 4,
                        children: entry.value
                            .map((s) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: accent
                                            .withAlpha((0.3 * 255).round())),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(s.name,
                                      style: const TextStyle(fontSize: 10)),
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

  Widget _projectItem(Project p, Color accent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p.name,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          Text(p.description,
              style: const TextStyle(
                  fontSize: 11, height: 1.5, color: Color(0xFF4B5563))),
          if (p.technologies.isNotEmpty)
            Text('Tech: ${p.technologies.join(', ')}',
                style: TextStyle(
                    fontSize: 10, color: accent, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _certItem(Certification c, Color accent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 12)),
              Text(c.issuer, style: TextStyle(color: accent, fontSize: 11)),
            ],
          ),
          if (c.date != null)
            Text(c.date!,
                style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        ],
      ),
    );
  }
}
