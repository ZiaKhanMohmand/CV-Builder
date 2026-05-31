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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildHeader(context),
            _buildStatsRow(context),
            _buildCVList(context),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Resumes',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                  ),
                  Text(
                    'Build your career story',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
            Consumer<PremiumService>(
              builder: (context, premium, _) => premium.isPremium
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.accentGold, AppTheme.premiumGold],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.workspace_premium,
                              color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'PRO',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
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
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.accentGold),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '⭐ Go Pro',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppTheme.premiumGold,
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

  Widget _buildStatsRow(BuildContext context) {
    return SliverToBoxAdapter(
      child: Consumer<CVProvider>(
        builder: (context, provider, _) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                _statCard(context, '${provider.cvList.length}', 'Resumes',
                    Icons.description_outlined),
                const SizedBox(width: 12),
                _statCard(context, '3', 'Templates', Icons.grid_view_outlined),
                const SizedBox(width: 12),
                _statCard(
                    context, '∞', 'Exports', Icons.picture_as_pdf_outlined),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statCard(
      BuildContext context, String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryBlue, size: 20),
            const SizedBox(height: 6),
            Text(value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    )),
            Text(label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    )),
          ],
        ),
      ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1),
    );
  }

  Widget _buildCVList(BuildContext context) {
    return Consumer<CVProvider>(
      builder: (context, provider, _) {
        if (provider.cvList.isEmpty) {
          return SliverFillRemaining(child: _buildEmptyState(context));
        }
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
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
                    .slideX(begin: -0.05);
              },
              childCount: provider.cvList.length,
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withAlpha((0.08 * 255).round()),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.description_outlined,
                size: 48, color: AppTheme.primaryBlue),
          ),
          const SizedBox(height: 20),
          Text('No resumes yet',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('Tap + to create your first resume',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.textSecondary)),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: () => _createNewCV(context),
            icon: const Icon(Icons.add),
            label: const Text('Create Resume'),
          ),
        ],
      )
          .animate()
          .fadeIn(duration: 500.ms)
          .scale(begin: const Offset(0.95, 0.95)),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _createNewCV(context),
      icon: const Icon(Icons.add),
      label: const Text('New Resume'),
    ).animate().scale(delay: 300.ms);
  }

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
        title: const Text('Delete Resume'),
        content: Text('Delete "${cv.title}"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<CVProvider>().deleteCV(cv.id);
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showUpgradeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(children: [
          Icon(Icons.workspace_premium, color: AppTheme.accentGold),
          SizedBox(width: 8),
          Text('Upgrade to Pro'),
        ]),
        content: const Text(
            'Free plan allows up to 2 resumes. Upgrade to create unlimited resumes with all premium templates.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Later')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PremiumScreen()));
            },
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }
}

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
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.04 * 255).round()),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Color header strip
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: accent,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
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
                                  ),
                            ),
                            if (cv.personalInfo.jobTitle.isNotEmpty)
                              Text(
                                cv.personalInfo.jobTitle,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                              ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert,
                            color: AppTheme.textSecondary),
                        onSelected: (val) {
                          if (val == 'delete') onDelete();
                          if (val == 'duplicate') onDuplicate();
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                              value: 'duplicate', child: Text('Duplicate')),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete',
                                style: TextStyle(color: AppTheme.error)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Completeness bar
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: completeness / 100,
                            backgroundColor: AppTheme.border,
                            color: accent,
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$completeness%',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 12, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        'Updated ${DateFormat('MMM d, yyyy').format(cv.updatedAt)}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: accent.withAlpha((0.1 * 255).round()),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          cv.templateId.toUpperCase(),
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w600,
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
