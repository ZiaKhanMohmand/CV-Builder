// lib/screens/editor/editor_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cv_provider.dart';
import '../../services/pdf_service.dart';
import '../../services/premium_service.dart';
import '../../theme/app_theme.dart';
import '../preview/preview_screen.dart';
import 'sections/personal_info_section.dart';
import 'sections/summary_section.dart';
import 'sections/experience_section.dart';
import 'sections/education_section.dart';
import 'sections/skills_section.dart';
import 'sections/projects_section.dart';
import 'sections/certifications_section.dart';
import 'sections/languages_section.dart';
import 'template_selector_screen.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  int _currentSection = 0;

  final List<_Section> _sections = const [
    _Section('Personal Info', Icons.person_outline),
    _Section('Summary', Icons.notes),
    _Section('Experience', Icons.work_outline),
    _Section('Education', Icons.school_outlined),
    _Section('Skills', Icons.psychology_outlined),
    _Section('Projects', Icons.code_outlined),
    _Section('Certifications', Icons.verified_outlined),
    _Section('Languages', Icons.language_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          _buildSectionNav(),
          Expanded(child: _buildCurrentSection()),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () async {
          final cv = context.read<CVProvider>().currentCV;
          if (cv != null) {
            await context.read<CVProvider>().saveCV(cv);
          }
          if (context.mounted) Navigator.pop(context);
        },
      ),
      title: Consumer<CVProvider>(
        builder: (context, provider, _) {
          final cv = provider.currentCV;
          return GestureDetector(
            onTap: () => _renameCV(context, cv?.title ?? ''),
            child: Row(
              children: [
                Text(cv?.title ?? 'Resume',
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 4),
                const Icon(Icons.edit, size: 14, color: AppTheme.textSecondary),
              ],
            ),
          );
        },
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.color_lens_outlined),
          tooltip: 'Change Template',
          onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const TemplateSelectorScreen())),
        ),
        Consumer<CVProvider>(
          builder: (context, provider, _) => IconButton(
            icon: const Icon(Icons.save_outlined, color: AppTheme.primaryBlue),
            tooltip: 'Save',
            onPressed: () async {
              if (provider.currentCV != null) {
                await provider.saveCV(provider.currentCV!);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Saved ✓'),
                        duration: Duration(seconds: 1)),
                  );
                }
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSectionNav() {
    return Container(
      color: AppTheme.bgCard,
      height: 52,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _sections.length,
        itemBuilder: (context, index) {
          final selected = _currentSection == index;
          return GestureDetector(
            onTap: () => setState(() => _currentSection = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? AppTheme.primaryBlue : AppTheme.bgLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(_sections[index].icon,
                      size: 14,
                      color: selected ? Colors.white : AppTheme.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    _sections[index].label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: selected ? Colors.white : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCurrentSection() {
    switch (_currentSection) {
      case 0:
        return const PersonalInfoSection();
      case 1:
        return const SummarySection();
      case 2:
        return const ExperienceSection();
      case 3:
        return const EducationSection();
      case 4:
        return const SkillsSection();
      case 5:
        return const ProjectsSection();
      case 6:
        return const CertificationsSection();
      case 7:
        return const LanguagesSection();
      default:
        return const SizedBox();
    }
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: const Border(top: BorderSide(color: AppTheme.border)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha((0.05 * 255).round()),
              blurRadius: 8,
              offset: const Offset(0, -2))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PreviewScreen())),
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('Preview'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _exportPDF(context),
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Export PDF'),
            ),
          ),
        ],
      ),
    );
  }

  void _exportPDF(BuildContext context) async {
    final provider = context.read<CVProvider>();
    final premium = context.read<PremiumService>();
    final cv = provider.currentCV;
    if (cv == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(children: [
          CircularProgressIndicator(),
          SizedBox(width: 16),
          Text('Generating PDF...'),
        ]),
      ),
    );

    try {
      final bytes =
          await PDFService.generatePDF(cv, isPremium: premium.isPremium);
      final path =
          await PDFService.savePDFToFile(bytes, cv.title.replaceAll(' ', '_'));
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF saved to: $path'),
            action: SnackBarAction(label: 'Open', onPressed: () {}),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  void _renameCV(BuildContext context, String current) {
    final controller = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename Resume'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Resume title'),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final cv = context.read<CVProvider>().currentCV;
              if (cv != null && controller.text.isNotEmpty) {
                context
                    .read<CVProvider>()
                    .updateCurrentCV(cv.copyWith(title: controller.text));
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _Section {
  final String label;
  final IconData icon;
  const _Section(this.label, this.icon);
}
