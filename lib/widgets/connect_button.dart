import 'package:flutter/material.dart';
import 'dart:math' as math;

class ConnectButton extends StatefulWidget {
  final bool isConnecting;
  final bool isConnected;
  final VoidCallback onPressed;
  const ConnectButton({super.key, required this.isConnecting, required this.isConnected, required this.onPressed});

  @override
  State<ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<ConnectButton> with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _rotationController;
  late final AnimationController _floatController; // Premium floating animation
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _floatAnimation; // Premium floating effect

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    
    // Premium floating animation
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
    
    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    // Premium smooth floating animation
    _floatAnimation = Tween<double>(
      begin: -8.0,
      end: 8.0,
    ).animate(CurvedAnimation(
      parent: _floatController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(ConnectButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isConnecting && !oldWidget.isConnecting) {
      _rotationController.repeat();
    } else if (!widget.isConnecting && oldWidget.isConnecting) {
      _rotationController.stop();
      _rotationController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotationController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color baseColor = widget.isConnected 
      ? const Color(0xFF10B981) 
      : widget.isConnecting 
        ? const Color(0xFF3B82F6)
        : const Color(0xFF22C55E);
    
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseController, _rotationController]),
      builder: (context, child) {
        final double pulse = widget.isConnecting 
          ? (0.3 + 0.7 * math.sin(2 * math.pi * _pulseController.value))
          : 1.0;
        
        return AnimatedBuilder(
          animation: _floatAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _floatAnimation.value),
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    // Premium 3D outer glow
                    BoxShadow(
                      color: baseColor.withValues(alpha:(0.4 * pulse).clamp(0.0, 1.0)),
                      blurRadius: 70,
                      spreadRadius: 25,
                    ),
                    // Premium inner glow
                    BoxShadow(
                      color: baseColor.withValues(alpha:(0.7 * pulse).clamp(0.0, 1.0)),
                      blurRadius: 40,
                      spreadRadius: 8,
                    ),
                    // 3D depth shadow
                    BoxShadow(
                      color: Colors.black.withValues(alpha:0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: AnimatedScale(
                  scale: _scaleAnimation.value,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.002) // 3D perspective
                      ..rotateX(-0.05) // Slight 3D tilt
                      ..rotateY(0.02),
                    alignment: Alignment.center,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        // Premium radial gradient with depth
                        gradient: RadialGradient(
                          colors: [
                            baseColor.withValues(alpha:1.0),
                            baseColor.withValues(alpha:0.95),
                            baseColor.withValues(alpha:0.85),
                            baseColor.withValues(alpha:0.9),
                          ],
                          stops: const [0.0, 0.5, 0.8, 1.0],
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha:0.2),
                          width: 2,
                        ),
                        boxShadow: [
                          // Inner highlight
                          BoxShadow(
                            color: Colors.white.withValues(alpha:0.3),
                            blurRadius: 20,
                            offset: const Offset(-5, -5),
                          ),
                          // 3D depth shadow
                          BoxShadow(
                            color: Colors.black.withValues(alpha:0.4),
                            blurRadius: 25,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(120),
                          onTap: () {
                            widget.onPressed();
                          },
                          child: Container(
                            decoration: const BoxDecoration(shape: BoxShape.circle),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (widget.isConnecting)
                                  Transform.rotate(
                                    angle: _rotationController.value * 2 * math.pi,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            Colors.white.withValues(alpha: 0.3),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.sync,
                                        size: 60,
                                        color: Colors.white,
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          Colors.white.withValues(alpha: 0.2),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                    child: Icon(
                                      widget.isConnected 
                                        ? Icons.shield
                                        : Icons.power_settings_new,
                                      size: 60,
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black.withValues(alpha: 0.3),
                                          blurRadius: 10,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 16),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 400),
                                  transitionBuilder: (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0, 0.1),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Text(
                                    widget.isConnecting 
                                      ? 'Connecting...'
                                      : widget.isConnected 
                                        ? 'Disconnect' 
                                        : 'Connect',
                                    key: ValueKey(widget.isConnecting ? 'connecting' : widget.isConnected ? 'connected' : 'disconnected'),
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: 1.0,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black.withValues(alpha: 0.5),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                        Shadow(
                                          color: baseColor.withValues(alpha: 0.8),
                                          blurRadius: 15,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
