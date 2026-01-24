import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        foregroundColor: theme.isDarkMode ? Colors.white : Colors.black,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: theme.isDarkMode 
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0D1117), Color(0xFF161B22)],
              )
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
              ),
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(theme),
                    const SizedBox(height: 24),
                    _buildLastUpdated(theme),
                    const SizedBox(height: 24),
                    _buildIntroduction(theme),
                    const SizedBox(height: 24),
                    _buildDataCollection(theme),
                    const SizedBox(height: 24),
                    _buildDataUsage(theme),
                    const SizedBox(height: 24),
                    _buildDataProtection(theme),
                    const SizedBox(height: 24),
                    _buildCookies(theme),
                    const SizedBox(height: 24),
                    _buildThirdParty(theme),
                    const SizedBox(height: 24),
                    _buildUserRights(theme),
                    const SizedBox(height: 24),
                    _buildContact(theme),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeService theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Privacy Policy',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Your privacy is important to us. This policy explains how we collect, use, and protect your information.',
          style: TextStyle(
            fontSize: 16,
            color: theme.isDarkMode ? Colors.white70 : Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildLastUpdated(ThemeService theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.isDarkMode 
              ? Colors.black.withValues(alpha:0.3)
              : Colors.grey.withValues(alpha:0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.update,
            color: const Color(0xFF22C55E),
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            'Last updated: January 15, 2024',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: theme.isDarkMode ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroduction(ThemeService theme) {
    return _buildSection(
      theme,
      'Introduction',
      'GEG VPN is committed to protecting your privacy and ensuring the security of your personal information. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our VPN service.',
    );
  }

  Widget _buildDataCollection(ThemeService theme) {
    return _buildSection(
      theme,
      'Information We Collect',
      'For Google Play Store compliance, we collect only essential information:\n\n• Account information (email address, subscription status)\n• Device information (device type, Android version)\n• App usage analytics (crash reports, performance data)\n• Payment information (processed through Google Play Billing)\n• Advertising ID (for personalized ads, if applicable)\n\nWe do NOT collect:\n• Your browsing history or websites visited\n• Personal files or communications\n• Location data (except server selection)\n• Personal identification information beyond email',
    );
  }

  Widget _buildDataUsage(ThemeService theme) {
    return _buildSection(
      theme,
      'How We Use Your Information',
      'We use your information for Google Play Store compliance:\n\n• Provide VPN service functionality\n• Process Google Play Billing payments\n• Improve app performance and user experience\n• Provide customer support through Google Play Console\n• Comply with Google Play Store policies\n• Generate anonymous usage statistics\n• Display relevant advertisements (if applicable)\n• Ensure app security and prevent abuse',
    );
  }

  Widget _buildDataProtection(ThemeService theme) {
    return _buildSection(
      theme,
      'Data Protection',
      'We implement industry-standard security measures to protect your information:\n\n• End-to-end encryption for all data transmission\n• Secure servers with regular security audits\n• Limited access to personal information\n• Regular security training for our team\n• Compliance with international security standards',
    );
  }

  Widget _buildCookies(ThemeService theme) {
    return _buildSection(
      theme,
      'Cookies and Tracking',
      'We use minimal cookies and tracking technologies:\n\n• Essential cookies for app functionality\n• Analytics cookies to improve our service\n• No tracking cookies for advertising\n• You can disable cookies in your device settings',
    );
  }

  Widget _buildThirdParty(ThemeService theme) {
    return _buildSection(
      theme,
      'Third-Party Services',
      'We integrate with Google Play Store services:\n\n• Google Play Billing (for subscription payments)\n• Google Analytics (for app performance monitoring)\n• Google AdMob (for advertising, if applicable)\n• Google Play Console (for app management)\n• Firebase (for crash reporting and analytics)\n\nAll Google services comply with Google Play Store policies and maintain high security standards.',
    );
  }

  Widget _buildUserRights(ThemeService theme) {
    return _buildSection(
      theme,
      'Your Rights',
      'You have the right to:\n\n• Access your personal information\n• Correct inaccurate information\n• Delete your account and data\n• Export your data\n• Opt-out of marketing communications\n• Withdraw consent at any time\n\nTo exercise these rights, contact us at gegvpnsupprt@gmail.com',
    );
  }

  Widget _buildContact(ThemeService theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.isDarkMode 
              ? Colors.black.withValues(alpha:0.3)
              : Colors.grey.withValues(alpha:0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.contact_support,
                color: const Color(0xFF22C55E),
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Contact Us',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: theme.isDarkMode ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'If you have any questions about this Privacy Policy or our data practices, please contact us:',
            style: TextStyle(
              fontSize: 14,
              color: theme.isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
          const SizedBox(height: 16),
          _buildContactItem(theme, Icons.email, 'Email', 'gegvpnsupprt@gmail.com'),
          _buildContactItem(theme, Icons.phone, 'Phone', '03178822126'),
          _buildContactItem(theme, Icons.location_on, 'Address', 'GEG VPN Support Team\nPrivacy Protection Office\nPakistan'),
        ],
      ),
    );
  }

  Widget _buildContactItem(ThemeService theme, IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF22C55E), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: theme.isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(ThemeService theme, String title, String content) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.isDarkMode 
              ? Colors.black.withValues(alpha:0.3)
              : Colors.grey.withValues(alpha:0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: theme.isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: theme.isDarkMode ? Colors.white70 : Colors.black54,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
