import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import '../services/openvpn_service.dart';
import '../services/theme_service.dart';
import '../widgets/connect_button.dart';
import '../widgets/premium_banner.dart';
import '../models/server_model.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onNavigateToPlans;
  const HomeScreen({super.key, this.onNavigateToPlans});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Reset VPN service to ensure it starts in DISCONNECTED state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vpn = context.read<OpenVpnService>();
      vpn.resetToInitialState();
      // Force set status to DISCONNECTED to ensure Connect button shows
      vpn.setStatus('DISCONNECTED');
      debugPrint('[HomeScreen] 🔄 VPN status forced to DISCONNECTED on startup');
      
      // Double check after a short delay
      Future.delayed(const Duration(milliseconds: 500), () {
        if (vpn.status != 'DISCONNECTED') {
          debugPrint('[HomeScreen] 🔄 Forcing status to DISCONNECTED again');
          vpn.setStatus('DISCONNECTED');
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final vpn = context.watch<OpenVpnService>();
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SelectedServerCard(),
            const SizedBox(height: 32),
            Center(
              child: ConnectButton(
                isConnecting: vpn.status == 'CONNECTING',
                isConnected: vpn.status == 'CONNECTED',
                onPressed: () async {
                  debugPrint('[HomeScreen] 🔥 Connect button pressed - Current status: ${vpn.status}');
                  HapticFeedback.mediumImpact();
                  if (vpn.status == 'CONNECTED') {
                    // Disconnect with 1 tap
                    debugPrint('[HomeScreen] 🔥 Disconnecting...');
                    vpn.disconnect();
                  } else {
                    // Connect instantly - no dialog
                    debugPrint('[HomeScreen] 🔥 Connecting instantly...');
                    vpn.connect();
                  }
                },
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.3),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          )),
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      vpn.status == 'CONNECTED' ? 'Connected' : 
                      vpn.status == 'CONNECTING' ? 'Connecting...' : 'Disconnected',
                      key: ValueKey(vpn.status),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                        letterSpacing: 0.8,
                        shadows: [
                          Shadow(
                            color: vpn.status == 'CONNECTED' 
                              ? const Color(0xFF22C55E).withValues(alpha: 0.3)
                              : Colors.transparent,
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _PremiumTimer(),
            const SizedBox(height: 28),
            // Always show premium banner
            PremiumBanner(
              onTap: widget.onNavigateToPlans,
            ),
            const SizedBox(height: 20), // Extra padding at bottom
            
          ],
        ),
      ),
    );
  }

  // Premium Connect Dialog
}

class _SelectedServerCard extends StatefulWidget {
  @override
  _SelectedServerCardState createState() => _SelectedServerCardState();
}

class _SelectedServerCardState extends State<_SelectedServerCard> with TickerProviderStateMixin {
  late AnimationController _tiltController;
  late AnimationController _shimmerController; // Premium shimmer effect
  
  @override
  void initState() {
    super.initState();
    _tiltController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    
    // Premium shimmer animation
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _tiltController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vpn = context.watch<OpenVpnService>();
    final server = vpn.selectedServer;
    final theme = context.watch<ThemeService>();

    return GestureDetector(
      onTapDown: (_) {
        _tiltController.forward();
      },
      onTapUp: (_) {
        _tiltController.reverse();
      },
      onTapCancel: () {
        _tiltController.reverse();
      },
      onTap: () => _showServerSelectionDialog(context, vpn, theme),
      child: AnimatedBuilder(
        animation: _tiltController,
        builder: (context, child) {
          final tiltValue = _tiltController.value;
          final scaleValue = 1.0 - (tiltValue * 0.03);
          
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // Perspective
              ..rotateX(-0.02 * tiltValue) // 3D tilt
              ..scale(scaleValue),
            alignment: Alignment.center,
            child: Container(
              decoration: BoxDecoration(
                // Premium glassmorphism
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: theme.isDarkMode
                    ? [
                        const Color(0xFF21262D),
                        const Color(0xFF161B22),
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
                  // Premium 3D shadow
                  BoxShadow(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                    blurRadius: 25,
                    spreadRadius: -5,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: theme.isDarkMode
                      ? Colors.black.withValues(alpha: 0.4)
                      : Colors.grey.withValues(alpha: 0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(22),
              child: Row(
                children: [
                  // Premium flag with glow
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF22C55E).withValues(alpha: 0.3),
                          blurRadius: 12,
                          spreadRadius: -2,
                          offset: const Offset(0, 4),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        server.flagAssetPath,
                        width: 52,
                        height: 36,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 52,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.flag, size: 24, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                server.name,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: theme.isDarkMode ? Colors.white : Colors.black,
                                  letterSpacing: 0.4,
                                  shadows: [
                                    Shadow(
                                      color: const Color(0xFF22C55E).withValues(alpha: 0.2),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_drop_down,
                              color: const Color(0xFF22C55E).withValues(alpha: 0.7),
                              size: 28,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                          server.location,
                          style: TextStyle(
                            fontSize: 15,
                            color: theme.isDarkMode ? Colors.white70 : Colors.black87,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Protocol badge - fixed size to prevent overflow
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xFF3B82F6).withValues(alpha: 0.2),
                                    const Color(0xFF2563EB).withValues(alpha: 0.15),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xFF3B82F6).withValues(alpha: 0.4),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.vpn_key,
                                    size: 10,
                                    color: Color(0xFF3B82F6),
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    'OVPN',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF3B82F6),
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _buildStatChip('Ping', '${server.pingMs}ms', Colors.blue),
                            const SizedBox(width: 12),
                            _buildStatChip('Load', '${server.loadPercent}%', Colors.orange),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showServerSelectionDialog(BuildContext context, OpenVpnService vpn, ThemeService theme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ServerSelectionBottomSheet(vpn: vpn, theme: theme),
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumTimer extends StatefulWidget {
  @override
  _PremiumTimerState createState() => _PremiumTimerState();
}

class _PremiumTimerState extends State<_PremiumTimer> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vpn = context.watch<OpenVpnService>();
    final theme = context.watch<ThemeService>();

    return Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // 3D perspective
        ..rotateX(-0.01), // Subtle 3D tilt
      alignment: Alignment.center,
      child: Container(
        decoration: BoxDecoration(
          // Premium glassmorphism gradient
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: vpn.isConnected ? [
              const Color(0xFF22C55E).withValues(alpha: 0.2),
              const Color(0xFF16A34A).withValues(alpha: 0.12),
              const Color(0xFF059669).withValues(alpha: 0.08),
            ] : [
              const Color(0xFF6B7280).withValues(alpha: 0.15),
              const Color(0xFF4B5563).withValues(alpha: 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: vpn.isConnected 
              ? const Color(0xFF22C55E).withValues(alpha: 0.5)
              : const Color(0xFF6B7280).withValues(alpha: 0.4),
            width: 2,
          ),
          boxShadow: [
            // Premium 3D glow
            BoxShadow(
              color: (vpn.isConnected ? const Color(0xFF22C55E) : const Color(0xFF6B7280)).withValues(alpha: 0.25),
              blurRadius: 30,
              spreadRadius: -3,
              offset: const Offset(0, 15),
            ),
            // Depth shadow
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 25,
              offset: const Offset(0, 12),
            ),
          ],
        ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Timer Header
          Row(
            children: [
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.timer,
                        color: const Color(0xFF22C55E),
                        size: 24,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connection Timer',
                      style: TextStyle(
                        fontSize: 16, // Reduced font size
                        fontWeight: FontWeight.w700,
                        color: theme.isDarkMode ? Colors.white : Colors.black,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Secure & Fast Connection',
                      style: TextStyle(
                        fontSize: 12, // Reduced font size
                        color: theme.isDarkMode ? Colors.white60 : Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Connection Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: vpn.isConnected 
                      ? [const Color(0xFF22C55E), const Color(0xFF16A34A)]
                      : [const Color(0xFF6B7280), const Color(0xFF4B5563)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: (vpn.isConnected ? const Color(0xFF22C55E) : const Color(0xFF6B7280)).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      vpn.isConnected ? Icons.security : Icons.timer,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      vpn.isConnected ? 'SECURED' : 'READY',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Timer Display - Premium 3D Style
          Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // 3D perspective
              ..rotateX(-0.005), // Subtle tilt
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                // Premium glassmorphism gradient
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: vpn.isConnected ? [
                    const Color(0xFF22C55E).withValues(alpha: 0.25),
                    const Color(0xFF16A34A).withValues(alpha: 0.15),
                    const Color(0xFF059669).withValues(alpha: 0.1),
                  ] : [
                    const Color(0xFF6B7280).withValues(alpha: 0.18),
                    const Color(0xFF4B5563).withValues(alpha: 0.12),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: vpn.isConnected 
                    ? const Color(0xFF22C55E).withValues(alpha: 0.4)
                    : const Color(0xFF6B7280).withValues(alpha: 0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  // Premium 3D glow
                  BoxShadow(
                    color: (vpn.isConnected ? const Color(0xFF22C55E) : const Color(0xFF6B7280)).withValues(alpha: 0.2),
                    blurRadius: 20,
                    spreadRadius: -3,
                    offset: const Offset(0, 8),
                  ),
                  // Depth shadow
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
            child: vpn.isConnected 
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      color: const Color(0xFF22C55E),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Connection Time',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: theme.isDarkMode ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          // Premium gradient timer background
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF22C55E).withValues(alpha: 0.3),
                              const Color(0xFF16A34A).withValues(alpha: 0.2),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF22C55E).withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          vpn.connectionTime,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            fontFamily: 'monospace',
                            letterSpacing: 1.5,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                              Shadow(
                                color: const Color(0xFF22C55E).withValues(alpha: 0.8),
                                blurRadius: 15,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.schedule,
                      color: const Color(0xFF6B7280),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Ready to Connect',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: theme.isDarkMode ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          
          const SizedBox(height: 8),
          
          // Premium Status Indicator with glow
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: vpn.isConnected ? [
                  const Color(0xFF22C55E).withValues(alpha: 0.15),
                  const Color(0xFF16A34A).withValues(alpha: 0.1),
                ] : [
                  const Color(0xFF6B7280).withValues(alpha: 0.1),
                  const Color(0xFF4B5563).withValues(alpha: 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (vpn.isConnected ? const Color(0xFF22C55E) : const Color(0xFF6B7280)).withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Premium pulsing indicator
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: vpn.isConnected ? const Color(0xFF22C55E) : const Color(0xFF6B7280),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (vpn.isConnected ? const Color(0xFF22C55E) : const Color(0xFF6B7280)).withValues(
                              alpha: 0.6 + (0.3 * (_pulseAnimation.value.clamp(0.0, 1.0))),
                            ),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 12),
                Text(
                  vpn.isConnected ? 'Secured & Protected' : 'Tap to Connect',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: vpn.isConnected ? const Color(0xFF22C55E) : const Color(0xFF6B7280),
                    letterSpacing: 0.5,
                    shadows: [
                      Shadow(
                        color: (vpn.isConnected ? const Color(0xFF22C55E) : const Color(0xFF6B7280)).withValues(alpha: 0.3),
                        blurRadius: 8,
                      ),
                    ],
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
}

// Removed unused _PremiumConnectDialog class

class _ServerSelectionBottomSheet extends StatelessWidget {
  final OpenVpnService vpn;
  final ThemeService theme;

  const _ServerSelectionBottomSheet({
    required this.vpn,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final servers = vpn.servers;
    final bestServer = _findBestServer(servers);

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: theme.isDarkMode ? const Color(0xFF0D1117) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.isDarkMode ? Colors.white30 : Colors.black26,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  'Select Server',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: theme.isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close,
                    color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          
          // Server list
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemBuilder: (_, i) {
                if (i == 0) {
                  // Auto option at the top
                  return _buildAutoOption(context, bestServer);
                }
                final server = servers[i - 1]; // Adjust index for auto option
                return _buildServerOption(context, server);
              },
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: servers.length + 1, // +1 for auto option
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoOption(BuildContext context, Server bestServer) {
    final isAutoSelected = vpn.selectedServer.id == 'auto';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        gradient: isAutoSelected 
          ? LinearGradient(
              colors: [const Color(0xFF22C55E), const Color(0xFF16A34A)],
            )
          : LinearGradient(
              colors: theme.isDarkMode 
                ? [const Color(0xFF21262D), const Color(0xFF30363D)]
                : [Colors.white, const Color(0xFFF8FAFC)],
            ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAutoSelected 
            ? const Color(0xFF22C55E)
            : theme.isDarkMode 
              ? const Color(0xFF30363D)
              : const Color(0xFFE2E8F0),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.isDarkMode 
              ? Colors.black.withValues(alpha: 0.3)
              : Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            HapticFeedback.lightImpact();
            final success = await vpn.selectAutoServer();
            if (context.mounted) {
              if (success) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                    const SizedBox(width: 12),
                    Text('Auto-selected best server: ${bestServer.name}'),
                  ],
                ),
                backgroundColor: const Color(0xFF22C55E),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
              } else {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.warning, color: Colors.white, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Please disconnect VPN first, then select a new server'),
                        ),
                      ],
                    ),
                    backgroundColor: Colors.orange,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isAutoSelected 
                        ? [Colors.white, Colors.white70]
                        : [const Color(0xFF22C55E), const Color(0xFF16A34A)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: (isAutoSelected ? Colors.white : const Color(0xFF22C55E)).withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.auto_awesome,
                    color: isAutoSelected ? const Color(0xFF22C55E) : Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Auto',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: isAutoSelected ? Colors.white : (theme.isDarkMode ? Colors.white : Colors.black),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isAutoSelected 
                                ? Colors.white.withValues(alpha: 0.2)
                                : const Color(0xFF22C55E).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'BEST',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isAutoSelected ? Colors.white : const Color(0xFF22C55E),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Automatically select the best server',
                        style: TextStyle(
                          fontSize: 14,
                          color: isAutoSelected 
                            ? Colors.white70 
                            : (theme.isDarkMode ? Colors.white70 : Colors.black54),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.speed,
                            size: 16,
                            color: isAutoSelected ? Colors.white70 : const Color(0xFF22C55E),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${bestServer.pingMs}ms',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isAutoSelected ? Colors.white70 : const Color(0xFF22C55E),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.analytics,
                            size: 16,
                            color: isAutoSelected ? Colors.white70 : const Color(0xFF22C55E),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${bestServer.loadPercent}% load',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isAutoSelected ? Colors.white70 : const Color(0xFF22C55E),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isAutoSelected)
                  const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServerOption(BuildContext context, Server server) {
    final isSelected = server.id == vpn.selectedServer.id;
    
    return Container(
      decoration: BoxDecoration(
        color: isSelected 
          ? (theme.isDarkMode ? const Color(0xFF22C55E).withValues(alpha: 0.1) : const Color(0xFF22C55E).withValues(alpha: 0.05))
          : (theme.isDarkMode ? const Color(0xFF21262D) : Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected 
            ? const Color(0xFF22C55E)
            : theme.isDarkMode 
              ? const Color(0xFF30363D)
              : const Color(0xFFE2E8F0),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            HapticFeedback.lightImpact();
            final success = await vpn.selectServer(server);
            if (context.mounted) {
              if (success) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white, size: 20),
                    const SizedBox(width: 12),
                    Text('Selected ${server.name}'),
                  ],
                ),
                backgroundColor: const Color(0xFF22C55E),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
              } else {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.warning, color: Colors.white, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Please disconnect VPN first, then select a new server'),
                        ),
                      ],
                    ),
                    backgroundColor: Colors.orange,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      server.flagAssetPath,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFF22C55E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.flag, size: 24, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                        server.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: theme.isDarkMode ? Colors.white : Colors.black,
                        ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Protocol badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF3B82F6).withValues(alpha: 0.2),
                                  const Color(0xFF2563EB).withValues(alpha: 0.15),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFF3B82F6).withValues(alpha: 0.4),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.vpn_key,
                                  size: 10,
                                  color: Color(0xFF3B82F6),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'OVPN',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF3B82F6),
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        server.location,
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildStatChip('Ping', '${server.pingMs}ms', Colors.blue),
                          const SizedBox(width: 12),
                          _buildStatChip('Load', '${server.loadPercent}%', Colors.orange),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: const Color(0xFF22C55E),
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Server _findBestServer(List<Server> servers) {
    // Find server with lowest ping and load combination
    Server bestServer = servers.first;
    int bestScore = bestServer.pingMs + (bestServer.loadPercent * 2); // Weight load more than ping
    
    for (final server in servers) {
      final score = server.pingMs + (server.loadPercent * 2);
      if (score < bestScore) {
        bestScore = score;
        bestServer = server;
      }
    }
    
    return bestServer;
  }
}
