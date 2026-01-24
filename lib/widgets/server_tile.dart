import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/server_model.dart';

class ServerTile extends StatefulWidget {
  final Server server;
  final bool selected;
  final VoidCallback onTap;
  const ServerTile({super.key, required this.server, required this.selected, required this.onTap});

  @override
  State<ServerTile> createState() => _ServerTileState();
}

class _ServerTileState extends State<ServerTile> with SingleTickerProviderStateMixin {
  late AnimationController _tiltController;

  @override
  void initState() {
    super.initState();
    _tiltController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _tiltController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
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
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      child: AnimatedBuilder(
        animation: _tiltController,
        builder: (context, child) {
          final tiltValue = _tiltController.value;
          final scaleValue = 1.0 - (tiltValue * 0.02);
          
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // Perspective
              ..rotateX(-0.015 * tiltValue) // 3D tilt
              ..scale(scaleValue),
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                // Premium glassmorphism
                gradient: widget.selected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF22C55E).withValues(alpha: 0.15),
                        const Color(0xFF16A34A).withValues(alpha: 0.1),
                        isDark ? const Color(0xFF21262D) : Colors.white,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                        ? [const Color(0xFF21262D), const Color(0xFF161B22)]
                        : [Colors.white, const Color(0xFFF8FAFC)],
                    ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: widget.selected 
                    ? const Color(0xFF22C55E).withValues(alpha: 0.6)
                    : (isDark ? const Color(0xFF30363D) : const Color(0xFFE2E8F0)),
                  width: widget.selected ? 2 : 1.5,
                ),
                boxShadow: [
                  // Premium 3D glow
                  if (widget.selected)
                    BoxShadow(
                      color: const Color(0xFF22C55E).withValues(alpha: 0.3),
                      blurRadius: 25,
                      spreadRadius: -3,
                      offset: const Offset(0, 8),
                    ),
                  // Depth shadow
                  BoxShadow(
                    color: isDark 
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
                  onTap: widget.onTap,
                  child: Row(
                    children: [
                      // Premium flag with glow
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF22C55E).withValues(alpha: widget.selected ? 0.3 : 0.1),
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
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            widget.server.flagAssetPath,
                            width: 48,
                            height: 32,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 48,
                              height: 32,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.flag, size: 20, color: Colors.white),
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
                                    widget.server.name,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: widget.selected 
                                        ? const Color(0xFF22C55E)
                                        : (isDark ? Colors.white : Colors.black),
                                      letterSpacing: 0.3,
                                      shadows: widget.selected
                                        ? [
                                            Shadow(
                                              color: const Color(0xFF22C55E).withValues(alpha: 0.4),
                                              blurRadius: 8,
                                            ),
                                          ]
                                        : null,
                                    ),
                                  ),
                                ),
                                if (widget.selected)
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.check_circle,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                              widget.server.location,
                              style: TextStyle(
                                fontSize: 14,
                                color: widget.selected 
                                  ? const Color(0xFF22C55E).withValues(alpha: 0.8)
                                  : (isDark ? Colors.white60 : Colors.black54),
                                fontWeight: FontWeight.w500,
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
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Premium stats with gradient
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF22C55E).withValues(alpha: 0.15),
                              const Color(0xFF16A34A).withValues(alpha: 0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF22C55E).withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.speed,
                                  size: 14,
                                  color: const Color(0xFF22C55E),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${widget.server.pingMs}ms',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF22C55E),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.analytics,
                                  size: 14,
                                  color: const Color(0xFF22C55E),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${widget.server.loadPercent}%',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF22C55E),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
