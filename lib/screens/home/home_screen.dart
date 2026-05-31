// lib/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/cv_model.dart';
import '../../providers/cv_provider.dart';
import '../../services/premium_service.dart';
import '../../theme/app_theme.dart';
import '../editor/editor_screen.dart';
import '../settings/premium_screen.dart';

// ─── DESIGN TOKENS ────────────────────────────────────────────────────────────
const _teal600 = Color(0xFF0F6E56);
const _teal400 = Color(0xFF1D9E75);
const _teal50 = Color(0xFFE1F5EE);
const _gray900 = Color(0xFF1A1A1A);
const _gray600 = Color(0xFF4B5563);
const _gray400 = Color(0xFF9CA3AF);
const _gray100 = Color(0xFFF3F4F6);
const _gray50 = Color(0xFFF9FAFB);
const _white = Color(0xFFFFFFFF);
const _gold = Color(0xFFBA7517);
const _goldBg = Color(0xFFFAEEDA);
const _errorRed = Color(0xFFDC2626);

// ─────────────────────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _gray50,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildHeader(context),
            _buildHeroBanner(context),
            _buildStatsRow(context),
            _buildSectionLabel(context),
            _buildCVList(context),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  // ── HEADER ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Row(
          children: [
            // Logo wordmark
            RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'CV',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: _teal600,
                      letterSpacing: -0.5,
                    ),
                  ),
                  TextSpan(
                    text: 'Pro',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w400,
                      color: _gray900,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Premium badge — same logic, new look
            Consumer<PremiumService>(
              builder: (context, premium, _) => premium.isPremium
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _goldBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.workspace_premium,
                              color: _gold, size: 13),
                          const SizedBox(width: 4),
                          Text(
                            'PRO',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: _gold,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                          ),
                        ],
                      ),
                    )
                  : GestureDetector(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const PremiumScreen())),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          border: Border.all(color: _gold.withOpacity(0.5)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '⭐ Go Pro',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: _gold,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ── HERO BANNER ────────────────────────────────────────────────────────────
  Widget _buildHeroBanner(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _teal50,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _teal600.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'ATS-READY TEMPLATES',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: _teal600,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Land your next\njob faster',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: _gray900,
                            height: 1.25,
                          ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => _createNewCV(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: _teal600,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '+ Create CV',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: _white,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Decorative mini CV illustration
              _MiniCVIllustration(),
            ],
          ),
        )
            .animate()
            .fadeIn(duration: 400.ms)
            .slideY(begin: 0.06, curve: Curves.easeOut),
      ),
    );
  }

  // ── STATS ──────────────────────────────────────────────────────────────────
  Widget _buildStatsRow(BuildContext context) {
    return SliverToBoxAdapter(
      child: Consumer<CVProvider>(
        builder: (context, provider, _) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                _statCard(context, '${provider.cvList.length}', 'Resumes'),
                const SizedBox(width: 10),
                _statCard(context, '8', 'Templates'),
                const SizedBox(width: 10),
                _statCard(context, '∞', 'Exports'),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statCard(BuildContext context, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: _white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _teal600,
                    fontSize: 22,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _gray400,
                    fontSize: 11,
                  ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1),
    );
  }

  // ── SECTION LABEL ──────────────────────────────────────────────────────────
  Widget _buildSectionLabel(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
        child: Text(
          'Recent Resumes',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: _gray900,
              ),
        ),
      ),
    );
  }

  // ── CV LIST ────────────────────────────────────────────────────────────────
  Widget _buildCVList(BuildContext context) {
    return Consumer<CVProvider>(
      builder: (context, provider, _) {
        if (provider.cvList.isEmpty) {
          return SliverFillRemaining(child: _buildEmptyState(context));
        }
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final cv = provider.cvList[index];
                return CVCard(
                  cv: cv,
                  onTap: () => _openCV(context, cv),
                  onDelete: () => _deleteCV(context, cv),
                  onDuplicate: () => provider.duplicateCV(cv),
                )
                    .animate()
                    .fadeIn(duration: 300.ms, delay: (index * 60).ms)
                    .slideX(begin: -0.04, curve: Curves.easeOut);
              },
              childCount: provider.cvList.length,
            ),
          ),
        );
      },
    );
  }

  // ── EMPTY STATE ────────────────────────────────────────────────────────────
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: _teal50,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.description_outlined,
                size: 40, color: _teal400),
          ),
          const SizedBox(height: 20),
          Text(
            'No resumes yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _gray900,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap + to create your first resume',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: _gray400),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: () => _createNewCV(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: _teal600,
              foregroundColor: _white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Create Resume',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      )
          .animate()
          .fadeIn(duration: 500.ms)
          .scale(begin: const Offset(0.95, 0.95)),
    );
  }

  // ── FAB ────────────────────────────────────────────────────────────────────
  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _createNewCV(context),
      backgroundColor: _teal600,
      foregroundColor: _white,
      elevation: 2,
      icon: const Icon(Icons.add, size: 20),
      label: const Text('New Resume',
          style: TextStyle(fontWeight: FontWeight.w600)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ).animate().scale(delay: 300.ms);
  }

  // ── LOGIC — UNTOUCHED ──────────────────────────────────────────────────────
  void _createNewCV(BuildContext context) async {
    final provider = context.read<CVProvider>();
    final premium = context.read<PremiumService>();

    if (!premium.canCreateMoreCVs(provider.cvList.length)) {
      _showUpgradeDialog(context);
      return;
    }

    await provider.createCV();
    if (context.mounted) {
      Navigator.push(
          context, MaterialPageRoute(builder: (_) => const EditorScreen()));
    }
  }

  void _openCV(BuildContext context, CVModel cv) {
    context.read<CVProvider>().selectCV(cv);
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const EditorScreen()));
  }

  void _deleteCV(BuildContext context, CVModel cv) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Resume',
            style: TextStyle(
                fontWeight: FontWeight.w600, fontSize: 17, color: _gray900)),
        content: Text('Delete "${cv.title}"? This cannot be undone.',
            style: const TextStyle(color: _gray600, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: _gray400)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<CVProvider>().deleteCV(cv.id);
            },
            style: TextButton.styleFrom(foregroundColor: _errorRed),
            child: const Text('Delete',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showUpgradeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.workspace_premium, color: _gold, size: 20),
          SizedBox(width: 8),
          Text('Upgrade to Pro',
              style: TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 17, color: _gray900)),
        ]),
        content: const Text(
          'Free plan allows up to 2 resumes. Upgrade to create unlimited resumes with all premium templates.',
          style: TextStyle(color: _gray600, fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Later', style: TextStyle(color: _gray400)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PremiumScreen()));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _teal600,
              foregroundColor: _white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Upgrade',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ─── CV CARD ──────────────────────────────────────────────────────────────────
class CVCard extends StatelessWidget {
  final CVModel cv;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;

  const CVCard({
    super.key,
    required this.cv,
    required this.onTap,
    required this.onDelete,
    required this.onDuplicate,
  });

  @override
  Widget build(BuildContext context) {
    final accentHex = cv.accentColor;
    final accent = Color(int.parse(accentHex.replaceAll('#', '0xFF')));
    final completeness = _calcCompleteness();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: _white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Accent top strip
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: accent,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: doc icon + text
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.description_outlined,
                            color: accent, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cv.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: _gray900,
                                    fontSize: 15,
                                  ),
                            ),
                            if (cv.personalInfo.jobTitle.isNotEmpty)
                              Text(
                                cv.personalInfo.jobTitle,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: _gray400, fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert,
                            color: _gray400, size: 20),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        onSelected: (val) {
                          if (val == 'delete') onDelete();
                          if (val == 'duplicate') onDuplicate();
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'duplicate',
                            child: Text('Duplicate',
                                style: TextStyle(fontSize: 14)),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete',
                                style:
                                    TextStyle(color: _errorRed, fontSize: 14)),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Completeness bar
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: completeness / 100,
                            backgroundColor: const Color(0xFFE5E7EB),
                            valueColor: AlwaysStoppedAnimation<Color>(accent),
                            minHeight: 5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$completeness%',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Footer row
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 12, color: _gray400),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('MMM d, yyyy').format(cv.updatedAt),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: _gray400,
                              fontSize: 11,
                            ),
                      ),
                      const Spacer(),
                      // Template badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _teal50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          cv.templateId.toUpperCase(),
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: _teal600,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10,
                                    letterSpacing: 0.3,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // LOGIC — UNTOUCHED
  int _calcCompleteness() {
    int score = 0;
    if (cv.personalInfo.firstName.isNotEmpty) score += 15;
    if (cv.personalInfo.email.isNotEmpty) score += 10;
    if (cv.personalInfo.phone.isNotEmpty) score += 5;
    if (cv.summary != null && cv.summary!.isNotEmpty) score += 15;
    if (cv.workExperiences.isNotEmpty) score += 25;
    if (cv.educations.isNotEmpty) score += 15;
    if (cv.skills.isNotEmpty) score += 10;
    if (cv.projects.isNotEmpty || cv.certifications.isNotEmpty) score += 5;
    return score.clamp(0, 100);
  }
}

// ─── MINI CV ILLUSTRATION ─────────────────────────────────────────────────────
class _MiniCVIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 90,
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _teal400.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
              color: _teal600.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar circle
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration:
                    const BoxDecoration(color: _teal50, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bar(30, _gray900, 2.5),
                  const SizedBox(height: 2),
                  _bar(22, _gray400, 2),
                ],
              ),
            ],
          ),
          const SizedBox(height: 7),
          _bar(double.infinity, _teal400, 1.5),
          const SizedBox(height: 5),
          _bar(double.infinity, _gray100, 4),
          const SizedBox(height: 3),
          _bar(48, _gray100, 4),
          const SizedBox(height: 5),
          _bar(double.infinity, _teal400, 1.5),
          const SizedBox(height: 5),
          _bar(double.infinity, _gray100, 4),
          const SizedBox(height: 3),
          _bar(40, _gray100, 4),
        ],
      ),
    );
  }

  Widget _bar(double w, Color c, double h) => Container(
        width: w,
        height: h,
        decoration:
            BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
      );
}
