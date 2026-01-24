import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../services/theme_service.dart';

class PlanCard extends StatefulWidget {
  final String title;
  final String description;
  final String productId;
  final bool selected;
  final bool highlight;
  final String? badge;
  final List<String>? features;
  final VoidCallback onSelect;

  const PlanCard({
    super.key, 
    required this.title, 
    required this.description, 
    required this.productId, 
    required this.selected, 
    required this.highlight, 
    this.badge, 
    this.features,
    required this.onSelect,
  });

  @override
  State<PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<PlanCard> with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    
    _glowAnimation = Tween<double>(
      begin: 0.3,
      end: 0.6,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeService>();
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        widget.onSelect();
      },
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (context, child) {
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // 3D perspective
              ..rotateX(widget.selected ? -0.01 : 0) // Subtle 3D tilt when selected
              ..scale(widget.selected ? 1.02 : 1.0), // Scale up when selected
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                // Premium glassmorphism gradient
                gradient: widget.selected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF22C55E).withValues(alpha: 0.15),
                        const Color(0xFF16A34A).withValues(alpha: 0.1),
                        theme.isDarkMode ? const Color(0xFF21262D) : Colors.white,
                      ],
                      stops: const [0.0, 0.3, 1.0],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: theme.isDarkMode 
                        ? [const Color(0xFF21262D), const Color(0xFF161B22)]
                        : [Colors.white, const Color(0xFFF8FAFC)],
                    ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: widget.selected 
                    ? const Color(0xFF22C55E).withValues(alpha: 0.8)
                    : (theme.isDarkMode ? const Color(0xFF30363D) : const Color(0xFFE2E8F0)),
                  width: widget.selected ? 2.5 : 1.5,
                ),
                boxShadow: [
                  // Premium 3D glow - only show when selected
                  if (widget.selected)
                    BoxShadow(
                      color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                      blurRadius: 30.0.clamp(0.0, 100.0),
                      spreadRadius: -5.0.clamp(-10.0, 0.0),
                      offset: const Offset(0, 12),
                    ),
                  // Depth shadow
                  BoxShadow(
                    color: theme.isDarkMode 
                      ? Colors.black.withValues(alpha: 0.4)
                      : Colors.grey.withValues(alpha: 0.15),
                    blurRadius: 20.0.clamp(0.0, 100.0),
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: widget.onSelect,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (widget.badge != null)
                              Expanded(
                                flex: 3,
                                child: Transform.rotate(
                                  angle: -0.1,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      gradient: widget.highlight 
                                        ? const LinearGradient(
                                            colors: [Color(0xFFFBBF24), Color(0xFFF59E0B), Color(0xFFD97706)],
                                          )
                                        : LinearGradient(
                                            colors: [
                                              const Color(0xFF22C55E).withValues(alpha: 0.9),
                                              const Color(0xFF16A34A),
                                            ],
                                          ),
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: (widget.highlight ? const Color(0xFFFBBF24) : const Color(0xFF22C55E)).withValues(alpha: 0.5),
                                          blurRadius: 12.0.clamp(0.0, 100.0),
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          widget.highlight ? Icons.star : Icons.workspace_premium,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            widget.badge!,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.5,
                                              shadows: [
                                                Shadow(
                                                  color: Colors.black38,
                                                  blurRadius: 4.0,
                                                  offset: Offset(0, 1),
                                                ),
                                              ],
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            else
                              const Spacer(),
                            const SizedBox(width: 8),
                            // Premium checkmark with animation
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                gradient: widget.selected
                                  ? const LinearGradient(
                                      colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                                    )
                                  : null,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: widget.selected 
                                    ? const Color(0xFF22C55E)
                                    : (theme.isDarkMode ? Colors.white30 : Colors.black26),
                                  width: 2,
                                ),
                                boxShadow: widget.selected
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF22C55E).withValues(alpha: 0.6),
                                        blurRadius: 12.0.clamp(0.0, 100.0),
                                        spreadRadius: 2.0.clamp(0.0, 50.0),
                                      ),
                                    ]
                                  : null,
                              ),
                              child: Transform.scale(
                                scale: widget.selected ? 1.2 : 1.0,
                                child: Icon(
                                  widget.selected ? Icons.check_circle : Icons.radio_button_unchecked,
                                  color: widget.selected ? Colors.white : Colors.transparent,
                                  size: 18,
                                  shadows: widget.selected
                                    ? [
                                        Shadow(
                                          color: Colors.black.withValues(alpha: 0.3),
                                          blurRadius: 4.0.clamp(0.0, 100.0),
                                        ),
                                      ]
                                    : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Premium title with glow
                        Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: widget.selected 
                              ? const Color(0xFF22C55E)
                              : (theme.isDarkMode ? Colors.white : Colors.black),
                            letterSpacing: 0.5,
                            shadows: widget.selected
                              ? [
                                  Shadow(
                                    color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                                    blurRadius: 12.0.clamp(0.0, 100.0),
                                  ),
                                ]
                              : null,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        // Premium price with gradient
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF22C55E).withValues(alpha: 0.2),
                                const Color(0xFF16A34A).withValues(alpha: 0.15),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF22C55E).withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              widget.description,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF22C55E),
                                letterSpacing: 0.5,
                                shadows: [
                                  Shadow(
                                    color: const Color(0xFF22C55E).withValues(alpha: 0.3),
                                    blurRadius: 8.0.clamp(0.0, 100.0),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        if (widget.features != null) ...[
                          const SizedBox(height: 20),
                          ...widget.features!.asMap().entries.map((entry) {
                            final index = entry.key;
                            final feature = entry.value;
                            return AnimatedContainer(
                              duration: Duration(milliseconds: 200 + (index * 50)),
                              curve: Curves.easeOut,
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF22C55E).withValues(alpha: 0.4),
                                          blurRadius: 8.0.clamp(0.0, 100.0),
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.check_circle,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      feature,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: theme.isDarkMode ? Colors.white70 : Colors.black87,
                                        letterSpacing: 0.2,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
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
