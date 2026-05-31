// lib/screens/editor/template_selector_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cv_provider.dart';
import '../../services/premium_service.dart';
import '../../services/template_service.dart';
import '../../theme/app_theme.dart';
import '../settings/premium_screen.dart';

class TemplateSelectorScreen extends StatelessWidget {
  const TemplateSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(title: const Text('Choose Template')),
      body: Consumer2<CVProvider, PremiumService>(
        builder: (context, cvProvider, premium, _) {
          final currentTemplate = cvProvider.currentCV?.templateId ?? 'modern';
          final currentColor = cvProvider.currentCV?.accentColor ?? '#2563EB';

          return CustomScrollView(
            slivers: [
              // Color picker
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Accent Color',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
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
                              child: Container(
                                width: 40,
                                height: 40,
                                margin: const EdgeInsets.only(right: 10),
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: selected
                                      ? Border.all(
                                          color: Colors.white, width: 3)
                                      : null,
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                              color: color.withAlpha(
                                                  (0.6 * 255).round()),
                                              blurRadius: 8,
                                              spreadRadius: 2)
                                        ]
                                      : [],
                                ),
                                child: selected
                                    ? const Icon(Icons.check,
                                        color: Colors.white, size: 18)
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text('Templates',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('Free plan includes 1 template. Upgrade for all.',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
              ),

              // Template grid
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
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
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? accent : AppTheme.border,
          width: isSelected ? 2.5 : 1,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                    color: accent.withAlpha((0.2 * 255).round()),
                    blurRadius: 12,
                    spreadRadius: 2)
              ]
            : [],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Template preview mock
              Expanded(
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(14)),
                  child:
                      _TemplateMockPreview(template: template, accent: accent),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(template.name,
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    Text(template.category,
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          if (isLocked)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppTheme.accentGold, AppTheme.premiumGold]),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock, color: Colors.white, size: 10),
                    SizedBox(width: 3),
                    Text('PRO',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          if (isSelected)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                width: 24,
                height: 24,
                decoration:
                    BoxDecoration(color: accent, shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 14),
              ),
            ),
        ],
      ),
    );
  }
}

class _TemplateMockPreview extends StatelessWidget {
  final CVTemplate template;
  final Color accent;

  const _TemplateMockPreview({required this.template, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[50],
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header mock
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                    height: 6,
                    width: 80,
                    color: Colors.white.withAlpha((0.9 * 255).round()),
                    margin: const EdgeInsets.only(bottom: 4)),
                Container(
                    height: 4,
                    width: 50,
                    color: Colors.white.withAlpha((0.6 * 255).round())),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Body mock lines
          ...List.generate(
              6,
              (i) => Container(
                    height: 3,
                    width: i % 3 == 0
                        ? double.infinity
                        : (i % 2 == 0 ? 90.0 : 60.0),
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: i % 3 == 0
                          ? accent.withAlpha((0.3 * 255).round())
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  )),
          const SizedBox(height: 4),
          Row(
            children: List.generate(
                3,
                (i) => Container(
                      height: 14,
                      width: 30,
                      margin: const EdgeInsets.only(right: 4),
                      decoration: BoxDecoration(
                        color: accent.withAlpha((0.15 * 255).round()),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    )),
          ),
        ],
      ),
    );
  }
}
