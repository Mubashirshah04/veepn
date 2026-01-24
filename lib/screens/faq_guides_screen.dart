import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';

class FaqGuidesScreen extends StatelessWidget {
  const FaqGuidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQ & Guides'),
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
                    _buildFaqSection(theme),
                    const SizedBox(height: 24),
                    _buildGuidesSection(theme),
                    const SizedBox(height: 24),
                    _buildTroubleshootingSection(theme),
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
          'Frequently Asked Questions',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Find answers to common questions and learn how to use GEG VPN effectively.',
          style: TextStyle(
            fontSize: 16,
            color: theme.isDarkMode ? Colors.white70 : Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildFaqSection(ThemeService theme) {
    final faqs = [
      {
        'question': 'What is GEG VPN?',
        'answer': 'GEG VPN is a premium VPN service that provides secure, fast, and reliable internet access. It encrypts your internet connection to protect your privacy and allows you to access content from anywhere in the world.',
      },
      {
        'question': 'How do I connect to a server?',
        'answer': 'Simply tap the connect button on the home screen. The app will automatically select the best server for you, or you can choose a specific server from the Servers tab.',
      },
      {
        'question': 'Is my data secure?',
        'answer': 'Yes! GEG VPN uses military-grade encryption to protect your data. We have a strict no-logs policy, meaning we don\'t track or store your online activities.',
      },
      {
        'question': 'Can I use GEG VPN on multiple devices?',
        'answer': 'Yes! Your premium subscription allows you to use GEG VPN on up to 5 devices simultaneously.',
      },
      {
        'question': 'Why is my connection slow?',
        'answer': 'Connection speed can vary based on your internet service provider, server location, and network congestion. Try connecting to a server closer to your location for better speeds.',
      },
      {
        'question': 'How do I cancel my subscription?',
        'answer': 'You can cancel your subscription anytime from the Manage Subscription page in the app menu. Your access will continue until the end of your current billing period.',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'General Questions',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        ...faqs.map((faq) => _buildFaqItem(theme, faq['question']!, faq['answer']!)),
      ],
    );
  }

  Widget _buildFaqItem(ThemeService theme, String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: ExpansionTile(
        title: Text(
          question,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        iconColor: const Color(0xFF22C55E),
        collapsedIconColor: theme.isDarkMode ? Colors.white70 : Colors.black54,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: TextStyle(
                fontSize: 14,
                color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuidesSection(ThemeService theme) {
    final guides = [
      {
        'title': 'Getting Started',
        'description': 'Learn how to set up and use GEG VPN for the first time',
        'steps': [
          'Download and install GEG VPN from the app store',
          'Create your account or sign in',
          'Choose a subscription plan that suits your needs',
          'Tap the connect button to start using VPN',
        ],
      },
      {
        'title': 'Server Selection',
        'description': 'How to choose the best server for your needs',
        'steps': [
          'Go to the Servers tab',
          'Browse available server locations',
          'Select a server based on your needs (speed, location, etc.)',
          'Tap to connect to the selected server',
        ],
      },
      {
        'title': 'Troubleshooting Connection Issues',
        'description': 'Common solutions for connection problems',
        'steps': [
          'Check your internet connection',
          'Try connecting to a different server',
          'Restart the app',
          'Contact support if issues persist',
        ],
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Setup Guides',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        ...guides.map((guide) => _buildGuideItem(theme, guide)),
      ],
    );
  }

  Widget _buildGuideItem(ThemeService theme, Map<String, dynamic> guide) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            guide['title'],
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: theme.isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            guide['description'],
            style: TextStyle(
              fontSize: 14,
              color: theme.isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
          const SizedBox(height: 12),
          ...(guide['steps'] as List<String>).asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        '${entry.key + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTroubleshootingSection(ThemeService theme) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.support_agent,
                color: const Color(0xFF22C55E),
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Still Need Help?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: theme.isDarkMode ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'If you can\'t find the answer you\'re looking for, our support team is here to help.',
            style: TextStyle(
              fontSize: 14,
              color: theme.isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Email support
                  },
                  icon: const Icon(Icons.email, size: 18),
                  label: const Text('Email Support'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // Contact support
                  },
                  icon: const Icon(Icons.chat, size: 18),
                  label: const Text('Live Chat'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF22C55E),
                    side: const BorderSide(color: Color(0xFF22C55E)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
