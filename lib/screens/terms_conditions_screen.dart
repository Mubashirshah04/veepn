import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Service'),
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
                    _buildAcceptance(theme),
                    const SizedBox(height: 24),
                    _buildServiceDescription(theme),
                    const SizedBox(height: 24),
                    _buildUserObligations(theme),
                    const SizedBox(height: 24),
                    _buildProhibitedUses(theme),
                    const SizedBox(height: 24),
                    _buildPaymentTerms(theme),
                    const SizedBox(height: 24),
                    _buildTermination(theme),
                    const SizedBox(height: 24),
                    _buildLiability(theme),
                    const SizedBox(height: 24),
                    _buildGooglePlayCompliance(theme),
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
          'Terms of Service',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Please read these terms carefully before using GEG VPN. By using our service, you agree to be bound by these terms.',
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

  Widget _buildAcceptance(ThemeService theme) {
    return _buildSection(
      theme,
      'Acceptance of Terms',
      'By accessing and using GEG VPN, you accept and agree to be bound by the terms and provision of this agreement. If you do not agree to abide by the above, please do not use this service.',
    );
  }

  Widget _buildServiceDescription(ThemeService theme) {
    return _buildSection(
      theme,
      'Service Description',
      'GEG VPN is a mobile VPN application available on Google Play Store:\n\n• Secure VPN connection services for Android devices\n• Access to global server locations\n• Data encryption and privacy protection\n• In-app purchases through Google Play Billing\n• Customer support through Google Play Console\n• Regular app updates via Google Play Store\n\nWe comply with all Google Play Store policies and guidelines.',
    );
  }

  Widget _buildUserObligations(ThemeService theme) {
    return _buildSection(
      theme,
      'User Obligations',
      'As a user of GEG VPN, you agree to:\n\n• Provide accurate and complete information\n• Maintain the security of your account\n• Use the service in compliance with applicable laws\n• Not share your account with others\n• Report any security breaches immediately\n• Respect the rights of other users',
    );
  }

  Widget _buildProhibitedUses(ThemeService theme) {
    return _buildSection(
      theme,
      'Prohibited Uses',
      'You may not use GEG VPN for:\n\n• Illegal activities or violations of local laws\n• Harassment, abuse, or harmful behavior\n• Spreading malware or malicious software\n• Attempting to gain unauthorized access\n• Interfering with service operations\n• Commercial use without permission\n\nViolation of these terms may result in immediate account termination.',
    );
  }

  Widget _buildPaymentTerms(ThemeService theme) {
    return _buildSection(
      theme,
      'Payment Terms',
      'Google Play Store payment terms:\n\n• All payments processed through Google Play Billing\n• Subscription fees charged to your Google Play account\n• Refunds handled through Google Play Store refund policy\n• Prices may change with 30 days notice\n• Failed payments may result in service suspension\n• Cancel subscriptions through Google Play Store settings\n• Refunds subject to Google Play Store terms and conditions',
    );
  }

  Widget _buildTermination(ThemeService theme) {
    return _buildSection(
      theme,
      'Termination',
      'Either party may terminate this agreement:\n\n• You may cancel your subscription at any time\n• We may suspend or terminate accounts for violations\n• Service will continue until the end of your billing period\n• Upon termination, your right to use the service ceases\n• We may delete your account data after termination',
    );
  }

  Widget _buildLiability(ThemeService theme) {
    return _buildSection(
      theme,
      'Limitation of Liability',
      'GEG VPN complies with Google Play Store requirements:\n\n• App provided "as is" without warranties\n• Liability limited to amount paid through Google Play Store\n• No guarantee of uninterrupted service availability\n• Use at your own risk and discretion\n• Not responsible for third-party content or services\n• Compliance with Google Play Store developer policies\n• Subject to Google Play Store terms and conditions',
    );
  }

  Widget _buildGooglePlayCompliance(ThemeService theme) {
    return _buildSection(
      theme,
      'Google Play Store Compliance',
      'GEG VPN complies with all Google Play Store policies:\n\n• Content Policy: No harmful or inappropriate content\n• Privacy Policy: Transparent data collection and usage\n• Payment Policy: Secure in-app purchases through Google Play Billing\n• Security Policy: Regular security updates and vulnerability patches\n• User Data Policy: Minimal data collection and secure storage\n• Advertising Policy: Compliant with Google AdMob policies\n• Accessibility Policy: App accessible to users with disabilities\n• Target API Level: Compatible with latest Android versions',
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
            'If you have any questions about these Terms of Service, please contact us:',
            style: TextStyle(
              fontSize: 14,
              color: theme.isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
          const SizedBox(height: 16),
          _buildContactItem(theme, Icons.email, 'Email', 'gegvpnsupprt@gmail.com'),
          _buildContactItem(theme, Icons.phone, 'Phone', '03178822126'),
          _buildContactItem(theme, Icons.location_on, 'Address', 'GEG VPN Support Team\nCustomer Support Office\nPakistan'),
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
