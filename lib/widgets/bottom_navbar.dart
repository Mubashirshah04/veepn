import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BottomNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const BottomNavBar({super.key, required this.currentIndex, required this.onTap});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
    
    _shimmerAnimation = Tween<double>(
      begin: -1.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.4,
      end: 0.7,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _glowController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark 
                ? [
                    const Color(0xFF161B22).withValues(alpha: 0.98),
                    const Color(0xFF0D1117).withValues(alpha: 0.99),
                  ]
                : [
                    Colors.white.withValues(alpha: 0.99),
                    const Color(0xFFF8FAFC).withValues(alpha: 0.99),
                  ],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF22C55E).withValues(alpha: (0.08 + (0.04 * (1 - (_shimmerAnimation.value.abs() / 1.0)))).clamp(0.0, 1.0)),
                blurRadius: 25.0.clamp(0.0, 100.0),
                spreadRadius: -6.0.clamp(-12.0, 0.0),
                offset: Offset(0, -3 + (_shimmerAnimation.value.abs() * 1.5)),
              ),
              BoxShadow(
                color: const Color(0xFF22C55E).withValues(alpha: isDark ? 0.18 : 0.1),
                blurRadius: 30.0.clamp(0.0, 100.0),
                spreadRadius: -8.0.clamp(-15.0, 0.0),
                offset: const Offset(0, -4),
              ),
              BoxShadow(
                color: isDark ? Colors.black.withValues(alpha: 0.35) : Colors.grey.withValues(alpha: 0.18),
                blurRadius: 15.0.clamp(0.0, 100.0),
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: ClipRRect(
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: const Color(0xFF22C55E).withValues(alpha: (0.25 + (_shimmerAnimation.value.abs() * 0.04)).clamp(0.0, 1.0)),
                    width: 1.5,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavItem(
                        icon: Icons.home_outlined,
                        selectedIcon: Icons.home_rounded,
                        label: 'Home',
                        index: 0,
                        isDark: isDark,
                      ),
                      _buildNavItem(
                        icon: Icons.star_border_rounded,
                        selectedIcon: Icons.star_rounded,
                        label: 'Plan',
                        index: 1,
                        isDark: isDark,
                      ),
                      _buildNavItem(
                        icon: Icons.dns_outlined,
                        selectedIcon: Icons.dns_rounded,
                        label: 'Servers',
                        index: 2,
                        isDark: isDark,
                      ),
                      _buildNavItem(
                        icon: Icons.speed_outlined,
                        selectedIcon: Icons.speed_rounded,
                        label: 'Speed',
                        index: 3,
                        isDark: isDark,
                      ),
                      _buildNavItem(
                        icon: Icons.help_outline_rounded,
                        selectedIcon: Icons.help_rounded,
                        label: 'Help',
                        index: 4,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
    required bool isDark,
  }) {
    final isSelected = widget.currentIndex == index;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          widget.onTap(index);
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            final glowValue = _glowAnimation.value.clamp(0.0, 1.0);
            
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              decoration: BoxDecoration(
                gradient: isSelected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF22C55E).withValues(alpha: (0.22 + (glowValue * 0.08)).clamp(0.0, 1.0)),
                        const Color(0xFF16A34A).withValues(alpha: (0.18 + (glowValue * 0.06)).clamp(0.0, 1.0)),
                      ],
                    )
                  : null,
                borderRadius: BorderRadius.circular(18),
                border: isSelected
                  ? Border.all(
                      color: const Color(0xFF22C55E).withValues(alpha: (0.5 + (glowValue * 0.08)).clamp(0.0, 1.0)),
                      width: 2,
                    )
                  : null,
                boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF22C55E).withValues(alpha: (0.35 + (glowValue * 0.15)).clamp(0.0, 1.0)),
                        blurRadius: 15.0.clamp(0.0, 100.0),
                        spreadRadius: -2.0.clamp(-6.0, 0.0),
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.12),
                        blurRadius: 8.0.clamp(0.0, 100.0),
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isSelected
                        ? RadialGradient(
                            colors: [
                              const Color(0xFF22C55E).withValues(alpha: (0.35 + (glowValue * 0.12)).clamp(0.0, 1.0)),
                              const Color(0xFF16A34A).withValues(alpha: (0.18 + (glowValue * 0.08)).clamp(0.0, 1.0)),
                              Colors.transparent,
                            ],
                          )
                        : null,
                      boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(0xFF22C55E).withValues(alpha: (0.45 + (glowValue * 0.15)).clamp(0.0, 1.0)),
                              blurRadius: 8.0.clamp(0.0, 100.0),
                              spreadRadius: -1.0.clamp(-4.0, 0.0),
                            ),
                          ]
                        : null,
                    ),
                    child: Icon(
                      isSelected ? selectedIcon : icon,
                      size: 20,
                      color: isSelected 
                        ? Colors.white
                        : (isDark ? Colors.white.withValues(alpha: 0.7) : Colors.black.withValues(alpha: 0.7)),
                      shadows: isSelected
                        ? [
                            Shadow(
                              color: const Color(0xFF22C55E).withValues(alpha: (0.75 + (glowValue * 0.08)).clamp(0.0, 1.0)),
                              blurRadius: 5.0.clamp(0.0, 100.0),
                            ),
                          ]
                        : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // Text - Compact and fully visible
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: isSelected ? 10 : 9.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.white.withValues(alpha: 0.75) : Colors.black.withValues(alpha: 0.75)),
                      letterSpacing: 0.05,
                      height: 1.0,
                      shadows: isSelected
                        ? [
                            Shadow(
                              color: const Color(0xFF22C55E).withValues(alpha: (0.75 + (glowValue * 0.08)).clamp(0.0, 1.0)),
                              blurRadius: 5.0.clamp(0.0, 100.0),
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
