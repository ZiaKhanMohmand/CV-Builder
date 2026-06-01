// lib/screens/editor/template_selector_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cv_provider.dart';
import '../../services/premium_service.dart';
import '../../services/template_service.dart';
import '../../theme/app_theme.dart';
import '../settings/premium_screen.dart';

// ─── DESIGN TOKENS ────────────────────────────────────────────────────────────
const _teal600 = Color(0xFF0F6E56);
const _teal50 = Color(0xFFE1F5EE);
const _gray900 = Color(0xFF1A1A1A);
const _gray600 = Color(0xFF4B5563);
const _gray400 = Color(0xFF9CA3AF);
const _gray200 = Color(0xFFE5E7EB);
const _gray100 = Color(0xFFF3F4F6);
const _gray50 = Color(0xFFF9FAFB);
const _white = Color(0xFFFFFFFF);
const _gold = Color(0xFFBA7517);
const _goldBg = Color(0xFFFAEEDA);
// ─────────────────────────────────────────────────────────────────────────────

class TemplateSelectorScreen extends StatelessWidget {
  const TemplateSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _gray50,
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
          'Choose Template',
          style: TextStyle(
              fontSize: 17, fontWeight: FontWeight.w600, color: _gray900),
        ),
      ),
      body: Consumer2<CVProvider, PremiumService>(
        builder: (context, cvProvider, premium, _) {
          final currentTemplate = cvProvider.currentCV?.templateId ?? 'modern';
          final currentColor = cvProvider.currentCV?.accentColor ?? '#0F6E56';

          return CustomScrollView(
            slivers: [
              // ── COLOR PICKER ───────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Accent Color',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: _gray900),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 44,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: accentColors.map((hex) {
                            final color =
                                Color(int.parse(hex.replaceAll('#', '0xFF')));
                            final selected = currentColor == hex;
                            return GestureDetector(
                              onTap: () => cvProvider.updateAccentColor(hex),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: 36,
                                height: 36,
                                margin: const EdgeInsets.only(right: 10),
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: selected
                                      ? Border.all(color: _white, width: 2.5)
                                      : Border.all(
                                          color: Colors.transparent,
                                          width: 2.5),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                              color: color.withOpacity(0.45),
                                              blurRadius: 8,
                                              spreadRadius: 1)
                                        ]
                                      : [],
                                ),
                                child: selected
                                    ? const Icon(Icons.check,
                                        color: _white, size: 16)
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Templates header
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Templates',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _gray900),
                          ),
                          const Spacer(),
                          if (!premium.isPremium)
                            GestureDetector(
                              onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const PremiumScreen())),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _goldBg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  '⭐ Unlock all',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _gold),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Free plan includes 1 template. Upgrade for all.',
                        style: TextStyle(fontSize: 12, color: _gray400),
                      ),
                    ],
                  ),
                ),
              ),

              // ── TEMPLATE GRID ──────────────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final template = TemplateService.templates[index];
                      final isSelected = currentTemplate == template.id;
                      final isLocked = template.isPremium && !premium.isPremium;

                      return GestureDetector(
                        onTap: () {
                          if (isLocked) {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const PremiumScreen()));
                            return;
                          }
                          cvProvider.updateTemplate(template.id);
                          Navigator.pop(context);
                        },
                        child: _TemplateCard(
                          template: template,
                          isSelected: isSelected,
                          isLocked: isLocked,
                          accentColor: currentColor,
                        ),
                      );
                    },
                    childCount: TemplateService.templates.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── TEMPLATE CARD ────────────────────────────────────────────────────────────
class _TemplateCard extends StatelessWidget {
  final CVTemplate template;
  final bool isSelected;
  final bool isLocked;
  final String accentColor;

  const _TemplateCard({
    required this.template,
    required this.isSelected,
    required this.isLocked,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Color(int.parse(accentColor.replaceAll('#', '0xFF')));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? accent : _gray200,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mock preview area
              Expanded(
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(13)),
                  child:
                      _TemplateMockPreview(template: template, accent: accent),
                ),
              ),
              // Label
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _gray900),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      template.category,
                      style: const TextStyle(fontSize: 11, color: _gray400),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // PRO badge
          if (isLocked)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: _goldBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline_rounded, color: _gold, size: 9),
                    SizedBox(width: 3),
                    Text('PRO',
                        style: TextStyle(
                            color: _gold,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3)),
                  ],
                ),
              ),
            ),

          // Selected checkmark
          if (isSelected)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                width: 22,
                height: 22,
                decoration:
                    BoxDecoration(color: accent, shape: BoxShape.circle),
                child: const Icon(Icons.check, color: _white, size: 13),
              ),
            ),

          // Locked overlay
          if (isLocked)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  color: _white.withOpacity(0.45),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── MOCK PREVIEW ─────────────────────────────────────────────────────────────
class _TemplateMockPreview extends StatelessWidget {
  final CVTemplate template;
  final Color accent;

  const _TemplateMockPreview({required this.template, required this.accent});

  @override
  Widget build(BuildContext context) {
    switch (template.id) {
      case 'minimal':
        return _buildMinimal();
      case 'two_column':
        return _buildTwoColumn();
      case 'creative':
        return _buildCreative();
      case 'executive':
        return _buildExecutive();
      case 'infographic':
        return _buildInfographic();
      case 'academic':
        return _buildAcademic();
      case 'ats_friendly':
        return _buildAts();
      default:
        return _buildModern(); // 'modern'
    }
  }

  // ── MODERN (default) ──────────────────────────────────────────────────────
  Widget _buildModern() {
    return Container(
      color: _gray50,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(4),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _bar(72, 5, _white.withOpacity(0.9)),
              const SizedBox(height: 4),
              _bar(44, 3, _white.withOpacity(0.55)),
            ]),
          ),
          const SizedBox(height: 7),
          _divider(40),
          const SizedBox(height: 5),
          ...List.generate(5, (i) => _line(i)),
          const SizedBox(height: 4),
          _pillRow(3),
        ],
      ),
    );
  }

  // ── MINIMAL ───────────────────────────────────────────────────────────────
  Widget _buildMinimal() {
    return Container(
      color: _white,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _bar(80, 6, _gray900),
          const SizedBox(height: 3),
          _bar(50, 3, _gray400),
          const SizedBox(height: 8),
          Container(height: 0.5, color: _gray400),
          const SizedBox(height: 6),
          ...List.generate(
              6,
              (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: _bar(i.isEven ? 90 : 60, 3, _gray200),
                  )),
        ],
      ),
    );
  }

  // ── TWO COLUMN ────────────────────────────────────────────────────────────
  Widget _buildTwoColumn() {
    return Container(
      color: _gray50,
      child: Row(
        children: [
          // Left sidebar
          Container(
            width: 38,
            color: accent,
            padding: const EdgeInsets.all(5),
            child: Column(children: [
              Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                      color: _white.withOpacity(0.3), shape: BoxShape.circle)),
              const SizedBox(height: 6),
              ...List.generate(
                  4,
                  (i) => Container(
                        height: 3,
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                            color: _white.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(2)),
                      )),
              const SizedBox(height: 6),
              ...List.generate(
                  3,
                  (i) => Container(
                        height: 8,
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                            color: _white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(2)),
                      )),
            ]),
          ),
          // Right content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(60, 5, _gray900),
                    const SizedBox(height: 3),
                    _bar(40, 3, _gray400),
                    const SizedBox(height: 5),
                    _bar(30, 3, accent),
                    const SizedBox(height: 3),
                    ...List.generate(
                        5,
                        (i) => Container(
                              height: 3,
                              margin: const EdgeInsets.only(bottom: 3),
                              decoration: BoxDecoration(
                                  color: _gray200,
                                  borderRadius: BorderRadius.circular(2)),
                            )),
                  ]),
            ),
          ),
        ],
      ),
    );
  }

  // ── CREATIVE ──────────────────────────────────────────────────────────────
  Widget _buildCreative() {
    return Container(
      color: _gray50,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Big accent block with circle avatar placeholder
          Row(children: [
            Container(
                width: 26,
                height: 26,
                decoration:
                    BoxDecoration(color: accent, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _bar(55, 5, _gray900),
              const SizedBox(height: 3),
              _bar(35, 3, accent),
            ]),
          ]),
          const SizedBox(height: 8),
          Container(
              height: 3,
              decoration: BoxDecoration(
                gradient:
                    LinearGradient(colors: [accent, accent.withOpacity(0.1)]),
                borderRadius: BorderRadius.circular(2),
              )),
          const SizedBox(height: 6),
          ...List.generate(
              4,
              (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(children: [
                      Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                              color: accent, shape: BoxShape.circle)),
                      const SizedBox(width: 4),
                      _bar(i.isEven ? 60 : 45, 3, _gray200),
                    ]),
                  )),
          const SizedBox(height: 4),
          _pillRow(4),
        ],
      ),
    );
  }

  // ── EXECUTIVE ─────────────────────────────────────────────────────────────
  Widget _buildExecutive() {
    return Container(
      color: _white,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 28,
            color: accent,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _bar(70, 5, _white),
                  const SizedBox(height: 3),
                  _bar(45, 3, _white.withOpacity(0.6)),
                ]),
          ),
          const SizedBox(height: 6),
          _bar(35, 3, accent),
          Container(
              height: 1,
              color: accent,
              margin: const EdgeInsets.symmetric(vertical: 3)),
          ...List.generate(
              5,
              (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: _bar(i.isEven ? 85 : 55, 3, _gray200),
                  )),
        ],
      ),
    );
  }

  // ── INFOGRAPHIC ───────────────────────────────────────────────────────────
  Widget _buildInfographic() {
    return Container(
      color: _gray50,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _bar(65, 5, accent),
          const SizedBox(height: 3),
          _bar(40, 3, _gray400),
          const SizedBox(height: 8),
          // Skill bars (progress-bar style)
          ...List.generate(4, (i) {
            final widths = [0.85, 0.65, 0.75, 0.50];
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(35, 3, _gray400),
                    const SizedBox(height: 2),
                    Stack(children: [
                      Container(
                          height: 4,
                          decoration: BoxDecoration(
                              color: _gray200,
                              borderRadius: BorderRadius.circular(2))),
                      FractionallySizedBox(
                        widthFactor: widths[i],
                        child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                                color: accent,
                                borderRadius: BorderRadius.circular(2))),
                      ),
                    ]),
                  ]),
            );
          }),
        ],
      ),
    );
  }

  // ── ACADEMIC ──────────────────────────────────────────────────────────────
  Widget _buildAcademic() {
    return Container(
      color: _white,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
              child: Column(children: [
            _bar(70, 6, _gray900),
            const SizedBox(height: 3),
            _bar(50, 3, _gray600),
            const SizedBox(height: 2),
            _bar(40, 3, _gray400),
          ])),
          const SizedBox(height: 5),
          Container(height: 1.5, color: accent),
          const SizedBox(height: 5),
          ...List.generate(
              2,
              (section) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _bar(40, 4, accent),
                      const SizedBox(height: 3),
                      ...List.generate(
                          2,
                          (i) => Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: _bar(i == 0 ? 75 : 50, 3, _gray200),
                              )),
                      const SizedBox(height: 5),
                    ],
                  )),
        ],
      ),
    );
  }

  // ── ATS-FRIENDLY ──────────────────────────────────────────────────────────
  Widget _buildAts() {
    return Container(
      color: _white,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _bar(80, 6, _gray900),
          const SizedBox(height: 2),
          _bar(55, 3, _gray600),
          const SizedBox(height: 2),
          _bar(60, 3, _gray400),
          const SizedBox(height: 7),
          Container(height: 1, color: _gray200),
          const SizedBox(height: 4),
          ...List.generate(
              3,
              (section) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _bar(45, 4, _gray900),
                      const SizedBox(height: 3),
                      ...List.generate(
                          2,
                          (i) => Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 2, left: 6),
                                child: _bar(i == 0 ? 65 : 45, 3, _gray200),
                              )),
                      const SizedBox(height: 4),
                    ],
                  )),
        ],
      ),
    );
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────
  Widget _bar(double width, double height, Color color) {
    return Container(
      height: height,
      width: width,
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
    );
  }

  Widget _divider(double width) {
    return Container(
      height: 2,
      width: width,
      decoration: BoxDecoration(
          color: accent.withOpacity(0.4),
          borderRadius: BorderRadius.circular(1)),
    );
  }

  Widget _line(int i) {
    final isWide = i % 3 == 0;
    return Container(
      height: 3,
      width: isWide ? double.infinity : (i % 2 == 0 ? 80.0 : 55.0),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isWide ? accent.withOpacity(0.25) : _gray200,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _pillRow(int count) {
    return Row(
      children: List.generate(
          count,
          (i) => Container(
                height: 12,
                width: 26,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                    color: accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6)),
              )),
    );
  }
}
