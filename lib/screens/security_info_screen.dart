import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';

class SecurityInfoScreen extends StatelessWidget {
  const SecurityInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Security Information'),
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
                    _buildEncryptionInfo(theme),
                    const SizedBox(height: 24),
                    _buildProtocols(theme),
                    const SizedBox(height: 24),
                    _buildNoLogs(theme),
                    const SizedBox(height: 24),
                    _buildServerSecurity(theme),
                    const SizedBox(height: 24),
                    _buildDataProtection(theme),
                    const SizedBox(height: 24),
                    _buildCompliance(theme),
                    const SizedBox(height: 24),
                    _buildBestPractices(theme),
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
          'Security Information',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Learn about the security measures we implement to protect your data and privacy.',
          style: TextStyle(
            fontSize: 16,
            color: theme.isDarkMode ? Colors.white70 : Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildEncryptionInfo(ThemeService theme) {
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
                Icons.lock,
                color: const Color(0xFF22C55E),
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Military-Grade Encryption',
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
            'We use AES-256 encryption, the same standard used by military and government agencies worldwide. This ensures your data is protected with the highest level of security available.',
            style: TextStyle(
              fontSize: 14,
              color: theme.isDarkMode ? Colors.white70 : Colors.black54,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          _buildSecurityFeature(theme, 'AES-256 Encryption', 'Industry-standard encryption'),
          _buildSecurityFeature(theme, 'Perfect Forward Secrecy', 'Unique keys for each session'),
          _buildSecurityFeature(theme, 'SHA-256 Authentication', 'Secure data integrity verification'),
        ],
      ),
    );
  }

  Widget _buildProtocols(ThemeService theme) {
    return _buildSection(
      theme,
      'VPN Protocols',
      'We use OpenVPN protocol to ensure optimal security and performance:\n\n• OpenVPN: Open-source, highly secure protocol with excellent encryption\n• AES-256 encryption for maximum security\n• SHA-512 authentication for data integrity\n• TLS crypt for additional security layer\n\nOur OpenVPN implementation is regularly updated and audited for security vulnerabilities.',
    );
  }

  Widget _buildNoLogs(ThemeService theme) {
    return _buildSection(
      theme,
      'No-Logs Policy',
      'We maintain a strict no-logs policy:\n\n• We do not log your browsing history\n• We do not track your online activities\n• We do not store connection timestamps\n• We do not monitor your data usage\n• We do not collect personal information\n\nThis policy has been independently verified by third-party security audits.',
    );
  }

  Widget _buildServerSecurity(ThemeService theme) {
    return _buildSection(
      theme,
      'Server Security',
      'Our servers are protected with multiple security layers:\n\n• Physically secure data centers\n• 24/7 monitoring and surveillance\n• Regular security updates and patches\n• DDoS protection and mitigation\n• Firewall protection\n• Intrusion detection systems\n• Regular security audits and penetration testing',
    );
  }

  Widget _buildDataProtection(ThemeService theme) {
    return _buildSection(
      theme,
      'Data Protection',
      'We implement comprehensive data protection measures:\n\n• End-to-end encryption for all data transmission\n• Secure data centers with biometric access\n• Regular backup and disaster recovery procedures\n• Data anonymization and pseudonymization\n• Secure deletion of data when no longer needed\n• Compliance with international data protection standards',
    );
  }

  Widget _buildCompliance(ThemeService theme) {
    return _buildSection(
      theme,
      'Compliance & Certifications',
      'We maintain compliance with international security standards:\n\n• ISO 27001: Information Security Management\n• SOC 2 Type II: Security and availability controls\n• GDPR: General Data Protection Regulation\n• CCPA: California Consumer Privacy Act\n• Regular third-party security audits\n• Independent security certifications',
    );
  }

  Widget _buildBestPractices(ThemeService theme) {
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
                Icons.security,
                color: const Color(0xFF22C55E),
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Security Best Practices',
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
            'To maximize your security while using GEG VPN:',
            style: TextStyle(
              fontSize: 14,
              color: theme.isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
          const SizedBox(height: 16),
          _buildBestPractice(theme, 'Keep your app updated', 'Always use the latest version'),
          _buildBestPractice(theme, 'Use strong passwords', 'Create unique, complex passwords'),
          _buildBestPractice(theme, 'Enable kill switch', 'Protect against connection drops'),
          _buildBestPractice(theme, 'Choose secure servers', 'Select servers in privacy-friendly countries'),
          _buildBestPractice(theme, 'Avoid public Wi-Fi', 'Use VPN even on trusted networks'),
          _buildBestPractice(theme, 'Regular security checks', 'Monitor your account activity'),
        ],
      ),
    );
  }

  Widget _buildSecurityFeature(ThemeService theme, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: const Color(0xFF22C55E),
            size: 16,
          ),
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
                  description,
                  style: TextStyle(
                    fontSize: 12,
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

  Widget _buildBestPractice(ThemeService theme, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.check,
              color: Colors.white,
              size: 12,
            ),
          ),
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
                  description,
                  style: TextStyle(
                    fontSize: 12,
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
