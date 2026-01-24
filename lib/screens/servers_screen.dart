import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import '../services/openvpn_service.dart';
import '../services/theme_service.dart';
import '../widgets/server_tile.dart';
import '../models/server_model.dart';

class ServersScreen extends StatelessWidget {
  const ServersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vpn = context.watch<OpenVpnService>();
    final theme = context.watch<ThemeService>();
    final servers = vpn.servers;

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Transform(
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
                                  Icons.dns,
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
                                      'Server Locations',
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
                                      'Choose the best server for your connection',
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
                      ),
                      const SizedBox(height: 20),
                      _buildQuickStats(theme, servers),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.only(
                      left: 20,
                      right: 20,
                      bottom: MediaQuery.of(context).padding.bottom + 20, // Safe area padding
                    ),
                    physics: const BouncingScrollPhysics(), // Premium bounce effect
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        // Auto option at the top
                        return _buildAutoOption(context, vpn, theme);
                      }
                      final server = servers[i - 1]; // Adjust index for auto option
                      return ServerTile(
                        server: server,
                        selected: server.id == vpn.selectedServer.id,
                        onTap: () async {
                          final success = await vpn.selectServer(server);
                          if (context.mounted) {
                            if (success) {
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
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemCount: servers.length + 1, // +1 for auto option
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoOption(BuildContext context, OpenVpnService vpn, ThemeService theme) {
    final bestServer = _findBestServer(vpn.servers);
    final isAutoSelected = vpn.selectedServer.id == 'auto';
    
    return Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // 3D perspective
        ..rotateX(isAutoSelected ? -0.01 : 0), // Subtle 3D tilt when selected
      alignment: Alignment.center,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          // Premium glassmorphism gradient
          gradient: isAutoSelected 
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF22C55E),
                  const Color(0xFF16A34A),
                  theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
                ],
                stops: const [0.0, 0.7, 1.0],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: theme.isDarkMode 
                  ? [const Color(0xFF21262D), const Color(0xFF30363D)]
                  : [Colors.white, const Color(0xFFF8FAFC)],
              ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isAutoSelected 
              ? const Color(0xFF22C55E).withValues(alpha: 0.6)
              : theme.isDarkMode 
                ? const Color(0xFF30363D)
                : const Color(0xFFE2E8F0),
            width: isAutoSelected ? 2.5 : 1.5,
          ),
          boxShadow: [
            // Premium 3D glow
            if (isAutoSelected)
              BoxShadow(
                color: const Color(0xFF22C55E).withValues(alpha: 0.4),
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
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              HapticFeedback.lightImpact();
              final success = await vpn.selectAutoServer();
              if (context.mounted) {
                if (success) {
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
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isAutoSelected 
                          ? [Colors.white, Colors.white70]
                          : [const Color(0xFF22C55E), const Color(0xFF16A34A)],
                      ),
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: (isAutoSelected ? Colors.white : const Color(0xFF22C55E)).withValues(alpha: 0.4),
                          blurRadius: 15,
                          spreadRadius: 2,
                          offset: const Offset(0, 6),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: isAutoSelected ? const Color(0xFF22C55E) : Colors.white,
                      size: 30,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Auto',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: isAutoSelected ? Colors.white : (theme.isDarkMode ? Colors.white : Colors.black),
                                letterSpacing: 0.5,
                                shadows: isAutoSelected
                                  ? [
                                      Shadow(
                                        color: Colors.black.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                gradient: isAutoSelected
                                  ? LinearGradient(
                                      colors: [
                                        Colors.white.withValues(alpha: 0.25),
                                        Colors.white.withValues(alpha: 0.15),
                                      ],
                                    )
                                  : LinearGradient(
                                      colors: [
                                        const Color(0xFF22C55E).withValues(alpha: 0.15),
                                        const Color(0xFF16A34A).withValues(alpha: 0.1),
                                      ],
                                    ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isAutoSelected 
                                    ? Colors.white.withValues(alpha: 0.3)
                                    : const Color(0xFF22C55E).withValues(alpha: 0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star,
                                    size: 14,
                                    color: isAutoSelected ? Colors.white : const Color(0xFF22C55E),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'BEST',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: isAutoSelected ? Colors.white : const Color(0xFF22C55E),
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Automatically select the best server',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: isAutoSelected 
                              ? Colors.white.withValues(alpha: 0.9)
                              : (theme.isDarkMode ? Colors.white70 : Colors.black54),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF22C55E).withValues(alpha: isAutoSelected ? 0.2 : 0.15),
                                const Color(0xFF16A34A).withValues(alpha: isAutoSelected ? 0.15 : 0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFF22C55E).withValues(alpha: isAutoSelected ? 0.4 : 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.speed,
                                size: 16,
                                color: isAutoSelected ? Colors.white : const Color(0xFF22C55E),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${bestServer.pingMs}ms',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isAutoSelected ? Colors.white : const Color(0xFF22C55E),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Icon(
                                Icons.analytics,
                                size: 16,
                                color: isAutoSelected ? Colors.white : const Color(0xFF22C55E),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${bestServer.loadPercent}% load',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isAutoSelected ? Colors.white : const Color(0xFF22C55E),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isAutoSelected)
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.white, Colors.white70],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.5),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Color(0xFF22C55E),
                        size: 24,
                        shadows: [
                          Shadow(
                            color: Colors.black38,
                            blurRadius: 4,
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

  Widget _buildQuickStats(ThemeService theme, List<dynamic> servers) {
    return Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001) // 3D perspective
        ..rotateX(-0.005), // Subtle 3D tilt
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: _buildStatItem(
                theme,
                Icons.dns,
                '${servers.length}',
                'Servers',
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: const Color(0xFF22C55E).withValues(alpha: 0.2),
            ),
            Expanded(
              child: _buildStatItem(
                theme,
                Icons.speed,
                '< 50ms',
                'Avg Ping',
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: const Color(0xFF22C55E).withValues(alpha: 0.2),
            ),
            Expanded(
              child: _buildStatItem(
                theme,
                Icons.security,
                '100%',
                'Uptime',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(ThemeService theme, IconData icon, String value, String label) {
    return Column(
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
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: theme.isDarkMode ? Colors.white : Colors.black,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: theme.isDarkMode ? Colors.white60 : Colors.black54,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}


