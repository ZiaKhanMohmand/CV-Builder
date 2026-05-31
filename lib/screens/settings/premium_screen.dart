// lib/screens/settings/premium_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../services/premium_service.dart';
import '../../theme/app_theme.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  // Design tokens matching polished session
  static const _bg = Color(0xFF0A0F1E);
  static const _cardDark = Color(0xFF141B2D);
  static const _cardBorder = Color(0xFF1E2A42);
  static const _teal = Color(0xFF0D9488);
  static const _tealLight = Color(0xFF14B8A6);
  static const _gold = Color(0xFFF59E0B);
  static const _goldDark = Color(0xFFD97706);
  static const _textPri = Color(0xFFF1F5F9);
  static const _textSec = Color(0xFF94A3B8);
  static const _divider = Color(0x401E2A42); // 25% opacity

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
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
            // AppBar row — white bg, 0.5px divider bottom
            Container(
              decoration: const BoxDecoration(
                color: _bg,
                border: Border(bottom: BorderSide(color: _divider, width: 0.5)),
              ),
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: _textSec, size: 22),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () async {
                      await premium.restorePurchases();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          _snackbar('Purchases restored', _teal),
                        );
                      }
                    },
                    child: const Text(
                      'Restore',
                      style: TextStyle(
                          color: _textSec,
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Crown
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_gold, _goldDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: _gold.withOpacity(0.35),
                      blurRadius: 24,
                      spreadRadius: 4),
                ],
              ),
              child: const Icon(Icons.workspace_premium,
                  color: Colors.white, size: 42),
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

            const SizedBox(height: 22),

            Text(
              'Upgrade to Pro',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: _textPri,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
            ).animate().fadeIn(delay: 150.ms),

            const SizedBox(height: 8),
            Text(
              'Create unlimited stunning resumes\nthat get you hired faster',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(color: _textSec, fontSize: 14, height: 1.5),
            ).animate().fadeIn(delay: 220.ms),

            const SizedBox(height: 36),

            // Features
            ..._features.asMap().entries.map((e) => _FeatureRow(
                  icon: e.value.$1,
                  text: e.value.$2,
                )
                    .animate()
                    .fadeIn(delay: Duration(milliseconds: 300 + e.key * 55))
                    .slideX(begin: -0.08)),

            const SizedBox(height: 32),

            // Plan cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: premiumPlans
                    .asMap()
                    .entries
                    .map((e) => _PlanCard(
                          plan: e.value,
                          onTap: () =>
                              _handlePurchase(context, premium, e.value),
                          isLoading: premium.isLoading,
                        ).animate().fadeIn(
                            delay: Duration(milliseconds: 500 + e.key * 80)))
                    .toList(),
              ),
            ),

            const SizedBox(height: 16),
            const Text(
              'Cancel anytime  ·  Secure via Google Play',
              style: TextStyle(color: _textSec, fontSize: 11),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _handlePurchase(
      BuildContext context, PremiumService premium, PremiumPlan plan) {
    final product = premium.products.where((p) => p.id == plan.id).firstOrNull;
    if (product != null) {
      premium.buyPremium(product);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _cardDark,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: const Text('Loading products…',
              style: TextStyle(color: _textPri)),
          action: SnackBarAction(
            label: 'Dev Unlock',
            textColor: _tealLight,
            onPressed: () {
              premium.debugUnlockPremium();
              Navigator.pop(context);
            },
          ),
        ),
      );
    }
  }

  Widget _buildAlreadyPremium(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_gold, _goldDark]),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: _gold.withOpacity(0.35), blurRadius: 24)
              ],
            ),
            child: const Icon(Icons.workspace_premium,
                color: Colors.white, size: 42),
          ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
          const SizedBox(height: 20),
          const Text('You\'re Pro! 🎉',
              style: TextStyle(
                  color: _textPri, fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('All features unlocked',
              style: TextStyle(color: _textSec, fontSize: 14)),
          const SizedBox(height: 28),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: _textPri,
              side: const BorderSide(color: _cardBorder),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Back'),
          ),
        ],
      ),
    );
  }

  static SnackBar _snackbar(String msg, Color color) => SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(msg,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w500)),
      );

  static const List<(IconData, String)> _features = [
    (Icons.grid_view_rounded, '8 Professional Templates'),
    (Icons.all_inclusive_rounded, 'Unlimited Resumes'),
    (Icons.picture_as_pdf_rounded, 'PDF Export — no watermark'),
    (Icons.palette_outlined, 'All accent color themes'),
    (Icons.update_rounded, 'All future templates included'),
    (Icons.support_agent_rounded, 'Priority customer support'),
  ];
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _FeatureRow({required this.icon, required this.text});

  static const _teal = Color(0xFF0D9488);
  static const _tealBg = Color(0x1A0D9488); // 10% teal
  static const _textSec = Color(0xFF94A3B8);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 5),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration:
                const BoxDecoration(color: _tealBg, shape: BoxShape.circle),
            child: Icon(icon, color: _teal, size: 15),
          ),
          const SizedBox(width: 14),
          Text(text, style: const TextStyle(color: _textSec, fontSize: 14)),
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

  static const _teal = Color(0xFF0D9488);
  static const _tealLight = Color(0xFF14B8A6);
  static const _gold = Color(0xFFF59E0B);
  static const _cardDark = Color(0xFF141B2D);
  static const _cardBorder = Color(0xFF1E2A42);
  static const _textPri = Color(0xFFF1F5F9);
  static const _textSec = Color(0xFF94A3B8);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          gradient: plan.isPopular
              ? const LinearGradient(
                  colors: [Color(0xFF0D4F4A), Color(0xFF0A3D38)])
              : null,
          color: plan.isPopular ? null : _cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: plan.isPopular ? _teal : _cardBorder,
            width: plan.isPopular ? 1.5 : 1,
          ),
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
                        color: _teal,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('MOST POPULAR',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8)),
                    ),
                  Text(plan.name,
                      style: const TextStyle(
                          color: _textPri,
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
                  Text(plan.features.last,
                      style: const TextStyle(color: _textSec, fontSize: 11)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(plan.price,
                    style: TextStyle(
                      color: plan.isPopular ? _tealLight : _textPri,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    )),
                Text(plan.period,
                    style: const TextStyle(color: _textSec, fontSize: 11)),
              ],
            ),
            const SizedBox(width: 12),
            if (isLoading)
              const SizedBox(
                  width: 20,
                  height: 20,
                  child:
                      CircularProgressIndicator(strokeWidth: 2, color: _teal))
            else
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: _textSec, size: 14),
          ],
        ),
      ),
    );
  }
}
