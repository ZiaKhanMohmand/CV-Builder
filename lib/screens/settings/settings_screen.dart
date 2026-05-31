// lib/screens/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/premium_service.dart';
import '../../theme/app_theme.dart';
import 'premium_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _teal = Color(0xFF0D9488);
  static const _tealBg = Color(0x1A0D9488);
  static const _gold = Color(0xFFF59E0B);
  static const _goldBg = Color(0x1AF59E0B);
  static const _divider = Color(0x40E2E8F0); // 25% opacity
  static const _textSec = Color(0xFF64748B);
  static const _error = Color(0xFFEF4444);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(0.5),
          child: Divider(height: 0.5, thickness: 0.5, color: _divider),
        ),
      ),
      body: Consumer<PremiumService>(
        builder: (context, premium, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            children: [
              // ── Premium banner ──────────────────────────────
              if (!premium.isPremium)
                _PremiumBanner(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const PremiumScreen())),
                )
              else
                _ProActiveBadge(),

              const SizedBox(height: 28),

              // ── Account ─────────────────────────────────────
              _SectionLabel('Account'),
              const SizedBox(height: 8),
              _SettingsCard(tiles: [
                _Tile(
                  icon: Icons.restore_rounded,
                  iconColor: _teal,
                  iconBg: _tealBg,
                  title: 'Restore Purchases',
                  onTap: () async {
                    await premium.restorePurchases();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        _snackbar('Purchases restored', _teal),
                      );
                    }
                  },
                ),
                _Tile(
                  icon: Icons.star_rounded,
                  iconColor: _gold,
                  iconBg: _goldBg,
                  title: 'Rate the App',
                  onTap: () {},
                ),
                _Tile(
                  icon: Icons.share_rounded,
                  iconColor: AppTheme.primaryBlue,
                  iconBg: const Color(0x1A2563EB),
                  title: 'Share App',
                  onTap: () {},
                  isLast: true,
                ),
              ]),

              const SizedBox(height: 20),

              // ── Support ──────────────────────────────────────
              _SectionLabel('Support'),
              const SizedBox(height: 8),
              _SettingsCard(tiles: [
                _Tile(
                  icon: Icons.help_outline_rounded,
                  iconColor: AppTheme.primaryBlue,
                  iconBg: const Color(0x1A2563EB),
                  title: 'Help & FAQ',
                  onTap: () {},
                ),
                _Tile(
                  icon: Icons.bug_report_outlined,
                  iconColor: _error,
                  iconBg: const Color(0x1AEF4444),
                  title: 'Report a Bug',
                  onTap: () {},
                ),
                _Tile(
                  icon: Icons.email_outlined,
                  iconColor: _teal,
                  iconBg: _tealBg,
                  title: 'Contact Us',
                  onTap: () {},
                  isLast: true,
                ),
              ]),

              const SizedBox(height: 20),

              // ── Legal ────────────────────────────────────────
              _SectionLabel('Legal'),
              const SizedBox(height: 8),
              _SettingsCard(tiles: [
                _Tile(
                  icon: Icons.privacy_tip_outlined,
                  iconColor: _textSec,
                  iconBg: const Color(0x1064748B),
                  title: 'Privacy Policy',
                  onTap: () {},
                ),
                _Tile(
                  icon: Icons.gavel_outlined,
                  iconColor: _textSec,
                  iconBg: const Color(0x1064748B),
                  title: 'Terms of Service',
                  onTap: () {},
                  isLast: true,
                ),
              ]),

              const SizedBox(height: 36),
              Center(
                child: Text(
                  'CV/Resume Builder  ·  v1.0.0',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: _textSec),
                ),
              ),
            ],
          );
        },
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
}

// ── Widgets ──────────────────────────────────────────────────────────────────

class _PremiumBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _PremiumBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E3A5F), Color(0xFF2563EB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2563EB).withOpacity(0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.workspace_premium,
                  color: Color(0xFFF59E0B), size: 24),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Upgrade to Pro',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
                  SizedBox(height: 2),
                  Text('Unlock all templates & features',
                      style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Color(0x80FFFFFF), size: 15),
          ],
        ),
      ),
    );
  }
}

class _ProActiveBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0x1AF59E0B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x33F59E0B)),
      ),
      child: const Row(
        children: [
          Icon(Icons.workspace_premium, color: Color(0xFFF59E0B), size: 22),
          SizedBox(width: 12),
          Text('Pro Plan Active 🎉',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        color: Color(0xFF94A3B8),
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<_Tile> tiles;
  const _SettingsCard({required this.tiles});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x40E2E8F0)),
      ),
      child: Column(children: tiles),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final VoidCallback onTap;
  final bool isLast;

  const _Tile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: isLast
              ? const BorderRadius.vertical(bottom: Radius.circular(16))
              : BorderRadius.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                      color: iconBg, borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 14)),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF94A3B8), size: 20),
              ],
            ),
          ),
        ),
        if (!isLast)
          const Divider(
              height: 0, indent: 64, thickness: 0.5, color: Color(0x40E2E8F0)),
      ],
    );
  }
}
