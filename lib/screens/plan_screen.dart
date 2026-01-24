import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import '../services/subscription_service.dart';
import '../services/theme_service.dart';
import '../widgets/plan_card.dart';
// Temporarily disabled - will re-enable when AdMob package is added back
// import '../widgets/plan_banner_ad_widget.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionService>();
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
      child: Column(
        children: [
          Expanded(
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
                  _buildFeatures(theme),
                  const SizedBox(height: 32),
                  PlanCard(
                    title: 'Monthly Plan',
                    description: '\$4.99 / month',
                    productId: 'geg_vpn_monthly',
                    selected: sub.selectedProductId == 'geg_vpn_monthly',
                    highlight: false,
                    features: const ['Unlimited bandwidth', 'All server locations', 'Premium support', 'Ad-free experience'],
                    onSelect: () {
                      sub.select('geg_vpn_monthly');
                    },
                  ),
                  const SizedBox(height: 20),
                  PlanCard(
                    title: 'Yearly Plan',
                    description: '\$29.99 / year',
                    productId: 'geg_vpn_yearly',
                    selected: sub.selectedProductId == 'geg_vpn_yearly',
                    highlight: true,
                    badge: 'Most Popular',
                    features: const ['Everything in Monthly', '50% savings', 'Priority support', 'Ad-free experience'],
                    onSelect: () {
                      sub.select('geg_vpn_yearly');
                    },
                  ),
                  const SizedBox(height: 20),
                  PlanCard(
                    title: 'Lifetime Plan',
                    description: '\$99.99 one-time',
                    productId: 'gegvpn_lifetime_plan',
                    selected: sub.selectedProductId == 'gegvpn_lifetime_plan',
                    highlight: false,
                    badge: 'Best Value',
                    features: const ['Everything included', 'Lifetime updates', 'VIP support', 'Ad-free forever'],
                    onSelect: () {
                      sub.select('gegvpn_lifetime_plan');
                    },
                  ),
                  const SizedBox(height: 32),
                  _buildSubscribeButton(context, sub, theme),
                  const SizedBox(height: 24),
                  _buildFooterInfo(theme),
                  const SizedBox(height: 20), // Extra padding at bottom
                ],
              ),
            ),
          ),
            // Temporarily disabled - will re-enable when AdMob package is added back
            // const PlanBannerAdWidget(),
        ],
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
            color: const Color(0xFFFBBF24).withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            // Premium 3D glow
            BoxShadow(
              color: const Color(0xFFFBBF24).withValues(alpha: 0.2),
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
                  colors: [Color(0xFFFBBF24), Color(0xFFF59E0B), Color(0xFFD97706)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFBBF24).withValues(alpha: 0.5),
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
                Icons.workspace_premium,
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
                    'Premium Plans',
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
                          color: const Color(0xFFFBBF24).withValues(alpha: 0.2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Unlock the full potential of GEG VPN',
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

  Widget _buildFeatures(ThemeService theme) {
    final features = [
      {'icon': Icons.flash_on, 'title': 'Lightning Fast', 'description': 'Optimized servers worldwide'},
      {'icon': Icons.security, 'title': 'Military Grade', 'description': 'AES-256 encryption'},
      {'icon': Icons.devices, 'title': 'Multi-Device', 'description': 'Connect up to 10 devices'},
      {'icon': Icons.support_agent, 'title': '24/7 Support', 'description': 'Expert assistance anytime'},
    ];

    return Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // 3D perspective
        ..rotateX(-0.005), // Subtle 3D tilt
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.all(24),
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
          borderRadius: BorderRadius.circular(24),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF22C55E).withValues(alpha: 0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.star,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  'Why Choose Premium?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: theme.isDarkMode ? Colors.white : Colors.black,
                    letterSpacing: 0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...features.asMap().entries.map((entry) {
            final index = entry.key;
            final feature = entry.value;
            return AnimatedContainer(
              duration: Duration(milliseconds: 300 + (index * 50)),
              curve: Curves.easeOut,
              margin: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF22C55E).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      feature['icon'] as IconData,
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
                          feature['title'] as String,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: theme.isDarkMode ? Colors.white : Colors.black,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          feature['description'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.isDarkMode ? Colors.white60 : Colors.black54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
      ),
    );
  }

  Widget _buildSubscribeButton(BuildContext context, SubscriptionService sub, ThemeService theme) {
    return Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // 3D perspective
        ..rotateX(-0.008), // Subtle 3D tilt
      alignment: Alignment.center,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFBBF24), Color(0xFFF59E0B), Color(0xFFD97706)],
            stops: [0.0, 0.5, 1.0],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1.5,
          ),
          boxShadow: [
            // Premium 3D glow
            BoxShadow(
              color: const Color(0xFFFBBF24).withValues(alpha: 0.5),
              blurRadius: 30,
              spreadRadius: -5,
              offset: const Offset(0, 12),
            ),
            // Depth shadow
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: sub.selectedProductId == null 
              ? null 
              : () async {
                  HapticFeedback.mediumImpact();
                  await sub.subscribe(context);
                },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      sub.selectedProductId == null ? Icons.lock : Icons.workspace_premium,
                      color: Colors.white,
                      size: 26,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    sub.selectedProductId == null ? 'Select a Plan' : 'Subscribe Now',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.8,
                      shadows: [
                        Shadow(
                          color: Colors.black38,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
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

  Widget _buildFooterInfo(ThemeService theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.isDarkMode 
          ? const Color(0xFF21262D).withValues(alpha: 0.5)
          : Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.verified_user,
                color: const Color(0xFF22C55E),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                '30-day money-back guarantee',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.isDarkMode ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Cancel anytime • No hidden fees • Instant activation',
            style: TextStyle(
              fontSize: 12,
              color: theme.isDarkMode ? Colors.white60 : Colors.black54,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}


