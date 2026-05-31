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

// ─── DESIGN TOKENS ────────────────────────────────────────────────────────────
const _teal600 = Color(0xFF0F6E56);
const _teal400 = Color(0xFF1D9E75);
const _teal50 = Color(0xFFE1F5EE);
const _gray900 = Color(0xFF1A1A1A);
const _gray600 = Color(0xFF4B5563);
const _gray400 = Color(0xFF9CA3AF);
const _gray200 = Color(0xFFE5E7EB);
const _gray100 = Color(0xFFF3F4F6);
const _gray50 = Color(0xFFF9FAFB);
const _white = Color(0xFFFFFFFF);
// ─────────────────────────────────────────────────────────────────────────────

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  int _currentSection = 0;

  final List<_Section> _sections = const [
    _Section('Personal', Icons.person_outline),
    _Section('Summary', Icons.notes),
    _Section('Experience', Icons.work_outline),
    _Section('Education', Icons.school_outlined),
    _Section('Skills', Icons.psychology_outlined),
    _Section('Projects', Icons.code_outlined),
    _Section('Certs', Icons.verified_outlined),
    _Section('Languages', Icons.language_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _gray50,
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

  // ── APP BAR ────────────────────────────────────────────────────────────────
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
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
        onPressed: () async {
          final cv = context.read<CVProvider>().currentCV;
          if (cv != null) await context.read<CVProvider>().saveCV(cv);
          if (context.mounted) Navigator.pop(context);
        },
      ),
      title: Consumer<CVProvider>(
        builder: (context, provider, _) {
          final cv = provider.currentCV;
          return GestureDetector(
            onTap: () => _renameCV(context, cv?.title ?? ''),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    cv?.title ?? 'Resume',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _gray900,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(Icons.edit_outlined, size: 13, color: _gray400),
              ],
            ),
          );
        },
      ),
      actions: [
        // Template picker
        IconButton(
          icon: const Icon(Icons.auto_awesome_outlined,
              size: 20, color: _gray600),
          tooltip: 'Change Template',
          onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const TemplateSelectorScreen())),
        ),
        // Save
        Consumer<CVProvider>(
          builder: (context, provider, _) => GestureDetector(
            onTap: () async {
              if (provider.currentCV != null) {
                await provider.saveCV(provider.currentCV!);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(children: [
                        Icon(Icons.check_circle_outline,
                            color: _white, size: 16),
                        SizedBox(width: 8),
                        Text('Saved'),
                      ]),
                      backgroundColor: _teal600,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              }
            },
            child: Container(
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _teal50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Save',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _teal600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── SECTION NAV ────────────────────────────────────────────────────────────
  Widget _buildSectionNav() {
    return Container(
      color: _white,
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        itemCount: _sections.length,
        itemBuilder: (context, index) {
          final selected = _currentSection == index;
          return GestureDetector(
            onTap: () => setState(() => _currentSection = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: selected ? _teal600 : _gray100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _sections[index].icon,
                    size: 13,
                    color: selected ? _white : _gray400,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _sections[index].label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: selected ? _white : _gray600,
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

  // ── SECTION BODY — UNTOUCHED ───────────────────────────────────────────────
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

  // ── BOTTOM BAR ─────────────────────────────────────────────────────────────
  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: const BoxDecoration(
        color: _white,
        border: Border(top: BorderSide(color: _gray200, width: 0.5)),
      ),
      child: Row(
        children: [
          // Preview button
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PreviewScreen())),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: _gray100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.visibility_outlined, size: 17, color: _gray600),
                    SizedBox(width: 7),
                    Text(
                      'Preview',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _gray600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Export PDF button
          Expanded(
            child: GestureDetector(
              onTap: () => _exportPDF(context),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: _teal600,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.picture_as_pdf_outlined,
                        size: 17, color: _white),
                    SizedBox(width: 7),
                    Text(
                      'Export PDF',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── LOGIC — UNTOUCHED ──────────────────────────────────────────────────────
  void _exportPDF(BuildContext context) async {
    final provider = context.read<CVProvider>();
    final premium = context.read<PremiumService>();
    final cv = provider.currentCV;
    if (cv == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: _white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: const Row(children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: _teal600),
          ),
          SizedBox(width: 16),
          Text('Generating PDF…',
              style: TextStyle(fontSize: 14, color: _gray600)),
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
            content: Text('Saved to: $path'),
            backgroundColor: _teal600,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            action: SnackBarAction(
                label: 'Open', textColor: _white, onPressed: () {}),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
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
    }
  }

  void _renameCV(BuildContext context, String current) {
    final controller = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Rename Resume',
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.w600, color: _gray900)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(fontSize: 14, color: _gray900),
          decoration: InputDecoration(
            hintText: 'Resume title',
            hintStyle: const TextStyle(color: _gray400),
            filled: true,
            fillColor: _gray100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _teal400, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: _gray400)),
          ),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: _teal600,
              foregroundColor: _white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Save',
                style: TextStyle(fontWeight: FontWeight.w600)),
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
