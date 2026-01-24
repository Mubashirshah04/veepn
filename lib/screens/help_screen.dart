import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import '../services/theme_service.dart';
import 'chatbot_screen.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeService>();

    return Container(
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
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).padding.bottom + 20, // Safe area padding
        ),
        physics: const BouncingScrollPhysics(), // Premium bounce effect
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(theme),
            const SizedBox(height: 28),
            _buildAppInfo(theme),
            const SizedBox(height: 24),
            _buildSupportSection(theme),
            const SizedBox(height: 24),
            _buildLegalSection(theme),
            const SizedBox(height: 24),
            _buildChatBotSection(theme), // Add chatbot section
            const SizedBox(height: 24),
            _buildFeedbackSection(theme),
            const SizedBox(height: 20), // Extra padding at bottom
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeService theme) {
    return Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // 3D perspective
        ..rotateX(-0.008), // Subtle 3D tilt
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          // Premium glassmorphism gradient
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.isDarkMode 
              ? [
                  const Color(0xFF21262D).withValues(alpha: 0.6),
                  const Color(0xFF161B22).withValues(alpha: 0.8),
                ]
              : [
                  Colors.white.withValues(alpha: 0.8),
                  const Color(0xFFF8FAFC).withValues(alpha: 0.9),
                ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF22C55E).withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            // Premium 3D glow
            BoxShadow(
              color: const Color(0xFF22C55E).withValues(alpha: 0.2),
              blurRadius: 30,
              spreadRadius: -5,
              offset: const Offset(0, 12),
            ),
            // Depth shadow
            BoxShadow(
              color: theme.isDarkMode 
                ? Colors.black.withValues(alpha: 0.4)
                : Colors.grey.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF22C55E), Color(0xFF16A34A), Color(0xFF15803D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                    blurRadius: 16,
                    spreadRadius: -2,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.help_outline,
                color: Colors.white,
                size: 28,
                shadows: [
                  Shadow(
                    color: Colors.black54,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Help & Support',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: theme.isDarkMode ? Colors.white : Colors.black,
                      letterSpacing: 0.6,
                      height: 1.1,
                      shadows: [
                        Shadow(
                          color: theme.isDarkMode 
                            ? Colors.black.withValues(alpha: 0.4)
                            : Colors.grey.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                        Shadow(
                          color: const Color(0xFF22C55E).withValues(alpha: 0.2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Get help and learn more about GEG VPN',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: theme.isDarkMode ? Colors.white.withValues(alpha: 0.8) : Colors.black.withValues(alpha: 0.7),
                      height: 1.4,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfo(ThemeService theme) {
    return Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // 3D perspective
        ..rotateX(-0.005), // Subtle 3D tilt
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          // Premium glassmorphism gradient
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.isDarkMode 
              ? [
                  const Color(0xFF21262D).withValues(alpha: 0.8),
                  const Color(0xFF161B22).withValues(alpha: 0.9),
                ]
              : [
                  Colors.white,
                  const Color(0xFFF8FAFC),
                ],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: const Color(0xFF22C55E).withValues(alpha: 0.2),
            width: 1.5,
          ),
          boxShadow: [
            // Premium 3D glow
            BoxShadow(
              color: const Color(0xFF22C55E).withValues(alpha: 0.15),
              blurRadius: 30,
              spreadRadius: -5,
              offset: const Offset(0, 12),
            ),
            // Depth shadow
            BoxShadow(
              color: theme.isDarkMode 
                ? Colors.black.withValues(alpha: 0.4)
                : Colors.grey.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 2,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shield,
                color: Colors.white,
                size: 52,
                shadows: [
                  Shadow(
                    color: Colors.black38,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'GEG VPN',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: theme.isDarkMode ? Colors.white : Colors.black,
                letterSpacing: 0.8,
                shadows: [
                  Shadow(
                    color: theme.isDarkMode 
                      ? Colors.black.withValues(alpha: 0.3)
                      : Colors.grey.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF22C55E).withValues(alpha: 0.15),
                    const Color(0xFF16A34A).withValues(alpha: 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              child: Text(
                'Version 1.0.1',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF22C55E),
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Secure, fast, and reliable VPN protection for all your devices',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                height: 1.5,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportSection(ThemeService theme) {
    final supportItems = [
      {
        'icon': Icons.email_outlined,
        'title': 'Email Support',
        'subtitle': 'gegvpnsupprt@gmail.com',
        'onTap': () => _open('mailto:gegvpnsupprt@gmail.com'),
      },
      {
        'icon': Icons.phone_outlined,
        'title': 'Phone Support',
        'subtitle': '03178822126',
        'onTap': () => _open('tel:03178822126'),
      },
      {
        'icon': Icons.help_outline,
        'title': 'FAQ & Guides',
        'subtitle': 'Common questions and setup guides',
        'onTap': () => Navigator.pushNamed(context, '/faq'),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Get Support',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        ...supportItems.map((item) => _buildMenuItem(
          theme,
          item['icon'] as IconData,
          item['title'] as String,
          item['subtitle'] as String,
          item['onTap'] as VoidCallback,
        )),
      ],
    );
  }

  Widget _buildLegalSection(ThemeService theme) {
    final legalItems = [
      {
        'icon': Icons.privacy_tip_outlined,
        'title': 'Privacy Policy',
        'subtitle': 'How we protect your data',
        'onTap': () => Navigator.pushNamed(context, '/privacy'),
      },
      {
        'icon': Icons.description_outlined,
        'title': 'Terms of Service',
        'subtitle': 'Usage terms and conditions',
        'onTap': () => Navigator.pushNamed(context, '/terms'),
      },
      {
        'icon': Icons.security_outlined,
        'title': 'Security Information',
        'subtitle': 'Learn about our security measures',
        'onTap': () => Navigator.pushNamed(context, '/security'),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Legal & Security',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        ...legalItems.map((item) => _buildMenuItem(
          theme,
          item['icon'] as IconData,
          item['title'] as String,
          item['subtitle'] as String,
          item['onTap'] as VoidCallback,
        )),
      ],
    );
  }

  // Add the new chatbot section with enhanced design
  Widget _buildChatBotSection(ThemeService theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chat Support',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: theme.isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            gradient: theme.isDarkMode
              ? const LinearGradient(
                  colors: [Color(0xFF21262D), Color(0xFF30363D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : const LinearGradient(
                  colors: [Colors.white, Color(0xFFF8FAFC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: theme.isDarkMode 
                  ? const Color(0xFF000000).withValues(alpha: 0.3)
                  : const Color(0xFF808080).withValues(alpha: 0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
            border: Border.all(
              color: theme.isDarkMode 
                ? const Color(0xFF30363D)
                : const Color(0xFFE2E8F0),
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                HapticFeedback.lightImpact();
                // Navigate to chatbot screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ChatBotScreen(),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0x4D22C55E), // 30% opacity
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.support_agent,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '24/7 AI Chat Support',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: theme.isDarkMode ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Get instant help from our AI assistant',
                            style: TextStyle(
                              fontSize: 14,
                              color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0x1A22C55E), // 10% opacity
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0x4D22C55E), // 30% opacity
                              ),
                            ),
                            child: const Text(
                              '🌟 Premium Support',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF22C55E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: theme.isDarkMode ? Colors.white54 : Colors.black38,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackSection(ThemeService theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFBBF24).withValues(alpha:0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha:0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.star_outline,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rate Our App',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Help us improve by leaving a review',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.white.withValues(alpha:0.2),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                HapticFeedback.lightImpact();
                _open('https://play.google.com/store/apps/details?id=com.gegvpn.app');
              },
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(ThemeService theme, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // 3D perspective
        ..rotateX(-0.003), // Subtle 3D tilt
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          // Premium glassmorphism gradient
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.isDarkMode 
              ? [const Color(0xFF21262D), const Color(0xFF161B22)]
              : [Colors.white, const Color(0xFFF8FAFC)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF22C55E).withValues(alpha: 0.15),
            width: 1.5,
          ),
          boxShadow: [
            // Premium 3D glow
            BoxShadow(
              color: const Color(0xFF22C55E).withValues(alpha: 0.1),
              blurRadius: 20,
              spreadRadius: -3,
              offset: const Offset(0, 8),
            ),
            // Depth shadow
            BoxShadow(
              color: theme.isDarkMode 
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.grey.withValues(alpha: 0.12),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF22C55E).withValues(alpha: 0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 22,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: theme.isDarkMode ? Colors.white : Colors.black,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: theme.isDarkMode ? Colors.white60 : Colors.black54,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      color: const Color(0xFF22C55E),
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}


