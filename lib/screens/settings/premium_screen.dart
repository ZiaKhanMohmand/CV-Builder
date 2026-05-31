// lib/screens/settings/premium_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../services/premium_service.dart';
import '../../theme/app_theme.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Consumer<PremiumService>(
        builder: (context, premium, _) {
          if (premium.isPremium) return _buildAlreadyPremium(context);
          return _buildPaywall(context, premium);
        },
      ),
    );
  }

  Widget _buildPaywall(BuildContext context, PremiumService premium) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white54),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => premium.restorePurchases(),
                    child: const Text('Restore',
                        style: TextStyle(color: Colors.white54, fontSize: 13)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Crown icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.accentGold, AppTheme.premiumGold],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: AppTheme.accentGold.withAlpha((0.4 * 255).round()),
                      blurRadius: 20,
                      spreadRadius: 4)
                ],
              ),
              child: const Icon(Icons.workspace_premium,
                  color: Colors.white, size: 40),
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

            const SizedBox(height: 20),

            Text(
              'Upgrade to Pro',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 8),
            Text(
              'Create unlimited stunning resumes\nthat get you hired',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.white60),
            ).animate().fadeIn(delay: 300.ms),

            const SizedBox(height: 32),

            // Features list
            ..._features.map((f) => _FeatureRow(icon: f.$1, text: f.$2)
                .animate()
                .fadeIn(delay: (400 + _features.indexOf(f) * 60).ms)
                .slideX(begin: -0.1)),

            const SizedBox(height: 32),

            // Pricing cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: premiumPlans
                    .map((plan) => _PlanCard(
                          plan: plan,
                          onTap: () {
                            // Find matching product and buy
                            final product = premium.products
                                .where((p) => p.id == plan.id)
                                .firstOrNull;
                            if (product != null) {
                              premium.buyPremium(product);
                            } else {
                              // Dev: debug unlock if products not loaded (sandbox)
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                      'Products loading... Try again or debug unlock.'),
                                  action: SnackBarAction(
                                    label: 'Debug Unlock',
                                    onPressed: () async {
                                      final navigator = Navigator.of(context);
                                      await premium.debugUnlockPremium();
                                      navigator.pop();
                                    },
                                  ),
                                ),
                              );
                            }
                          },
                          isLoading: premium.isLoading,
                        ))
                    .toList(),
              ),
            ),

            const SizedBox(height: 16),
            Text(
              'Cancel anytime • Secure payment via Google Play',
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: Colors.white38),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildAlreadyPremium(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.workspace_premium,
              color: AppTheme.accentGold, size: 64),
          const SizedBox(height: 16),
          Text('You\'re Pro! 🎉',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('All features unlocked',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.white60)),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white30)),
            child: const Text('Back'),
          ),
        ],
      ),
    );
  }

  static const List<(IconData, String)> _features = [
    (Icons.grid_view_rounded, '8 Professional Templates'),
    (Icons.all_inclusive, 'Unlimited Resumes'),
    (Icons.picture_as_pdf, 'PDF Export without watermark'),
    (Icons.color_lens_outlined, 'All accent color themes'),
    (Icons.update, 'All future templates included'),
    (Icons.support_agent, 'Priority customer support'),
  ];
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _FeatureRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppTheme.accentGold.withAlpha((0.15 * 255).round()),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.accentGold, size: 14),
          ),
          const SizedBox(width: 14),
          Text(text,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final PremiumPlan plan;
  final VoidCallback onTap;
  final bool isLoading;

  const _PlanCard(
      {required this.plan, required this.onTap, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: plan.isPopular
              ? const LinearGradient(
                  colors: [AppTheme.primaryBlue, Color(0xFF1D4ED8)])
              : null,
          color: plan.isPopular ? null : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: plan.isPopular
              ? Border.all(color: AppTheme.accentGold, width: 2)
              : Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (plan.isPopular)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGold,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('MOST POPULAR',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700)),
                    ),
                  Text(plan.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
                  Text(plan.features.last,
                      style: TextStyle(
                          color: Colors.white.withAlpha((0.6 * 255).round()),
                          fontSize: 11)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(plan.price,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 20)),
                Text(plan.period,
                    style: TextStyle(
                        color: Colors.white.withAlpha((0.6 * 255).round()),
                        fontSize: 11)),
              ],
            ),
            const SizedBox(width: 12),
            if (isLoading)
              const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
            else
              const Icon(Icons.arrow_forward_ios,
                  color: Colors.white54, size: 16),
          ],
        ),
      ),
    );
  }
}
