// lib/screens/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/premium_service.dart';
import '../../theme/app_theme.dart';
import 'premium_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<PremiumService>(
        builder: (context, premium, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Premium card
              if (!premium.isPremium)
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const PremiumScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF1E3A5F), Color(0xFF2563EB)]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.workspace_premium,
                            color: AppTheme.accentGold, size: 36),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Upgrade to Pro',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16)),
                              Text('Unlock all templates & features',
                                  style: TextStyle(
                                      color: Colors.white
                                          .withAlpha((0.7 * 255).round()),
                                      fontSize: 12)),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios,
                            color: Colors.white54, size: 16),
                      ],
                    ),
                  ),
                ),

              if (premium.isPremium)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold.withAlpha((0.1 * 255).round()),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color:
                            AppTheme.accentGold.withAlpha((0.3 * 255).round())),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.workspace_premium, color: AppTheme.accentGold),
                      SizedBox(width: 12),
                      Text('Pro Plan Active 🎉',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),

              const _SectionLabel('Account'),
              _SettingsTile(
                  icon: Icons.restore,
                  title: 'Restore Purchases',
                  onTap: () => premium.restorePurchases()),
              _SettingsTile(
                  icon: Icons.rate_review_outlined,
                  title: 'Rate the App',
                  onTap: () {}),
              _SettingsTile(
                  icon: Icons.share_outlined, title: 'Share App', onTap: () {}),

              const SizedBox(height: 16),
              const _SectionLabel('Support'),
              _SettingsTile(
                  icon: Icons.help_outline, title: 'Help & FAQ', onTap: () {}),
              _SettingsTile(
                  icon: Icons.bug_report_outlined,
                  title: 'Report a Bug',
                  onTap: () {}),
              _SettingsTile(
                  icon: Icons.email_outlined,
                  title: 'Contact Us',
                  onTap: () {}),

              const SizedBox(height: 16),
              const _SectionLabel('Legal'),
              _SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () {}),
              _SettingsTile(
                  icon: Icons.gavel_outlined,
                  title: 'Terms of Service',
                  onTap: () {}),

              const SizedBox(height: 32),
              Center(
                child: Text('CV/Resume Builder v1.0.0',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: AppTheme.textSecondary)),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              )),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SettingsTile(
      {required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryBlue, size: 22),
        title: Text(title,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios,
            size: 14, color: AppTheme.textSecondary),
        tileColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      ),
    );
  }
}
