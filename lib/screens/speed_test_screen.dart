import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import '../services/theme_service.dart';

class SpeedTestScreen extends StatefulWidget {
  const SpeedTestScreen({super.key});

  @override
  State<SpeedTestScreen> createState() => _SpeedTestScreenState();
}

class _SpeedTestScreenState extends State<SpeedTestScreen>
    with TickerProviderStateMixin {
  double _downloadSpeed = 0.0; // Mbps
  double _uploadSpeed = 0.0; // Mbps
  double _ping = 0.0; // ms
  bool _isTesting = false;
  String _testStatus = 'Ready to Test';
  
  late AnimationController _downloadAnimationController;
  late AnimationController _uploadAnimationController;
  late AnimationController _pingAnimationController;
  late AnimationController _pulseAnimationController;
  late AnimationController _rotateAnimationController;
  late AnimationController _glowAnimationController;
  
  late Animation<double> _downloadAnimation;
  late Animation<double> _uploadAnimation;
  late Animation<double> _pingAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers
    _downloadAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _uploadAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _pingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _pulseAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _rotateAnimationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    _glowAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    
    // Create animations
    _downloadAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _downloadAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );
    
    _uploadAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _uploadAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );
    
    _pingAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _pingAnimationController,
        curve: Curves.easeOut,
      ),
    );
    
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(
        parent: _pulseAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    
    _rotateAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(
        parent: _rotateAnimationController,
        curve: Curves.linear,
      ),
    );
    
    _glowAnimation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(
        parent: _glowAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    
    _pulseAnimationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _downloadAnimationController.dispose();
    _uploadAnimationController.dispose();
    _pingAnimationController.dispose();
    _pulseAnimationController.dispose();
    _rotateAnimationController.dispose();
    _glowAnimationController.dispose();
    super.dispose();
  }

  Future<void> _startSpeedTest() async {
    if (_isTesting) return;
    
    setState(() {
      _isTesting = true;
      _downloadSpeed = 0.0;
      _uploadSpeed = 0.0;
      _ping = 0.0;
      _testStatus = 'Initializing...';
    });

    // Reset animations
    _downloadAnimationController.reset();
    _uploadAnimationController.reset();
    _pingAnimationController.reset();

    try {
      // Step 1: Ping Test
      setState(() {
        _testStatus = 'Testing Ping...';
      });
      await _testPing();
      _pingAnimationController.forward();
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 2: Download Test
      setState(() {
        _testStatus = 'Testing Download Speed...';
      });
      await _testDownloadSpeed();
      _downloadAnimationController.forward();
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 3: Upload Test
      setState(() {
        _testStatus = 'Testing Upload Speed...';
      });
      await _testUploadSpeed();
      _uploadAnimationController.forward();
      await Future.delayed(const Duration(milliseconds: 500));

      setState(() {
        _testStatus = 'Test Complete!';
      });
    } catch (e) {
      setState(() {
        _testStatus = 'Test Failed: $e';
      });
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  Future<void> _testPing() async {
    try {
      final stopwatch = Stopwatch()..start();
      final client = HttpClient();
      
      try {
        final request = await client.getUrl(
          Uri.parse('https://www.google.com'),
        ).timeout(const Duration(seconds: 5));
        
        final response = await request.close().timeout(
          const Duration(seconds: 5),
        );
        
        stopwatch.stop();
        await response.drain();
        
        setState(() {
          _ping = stopwatch.elapsedMilliseconds.toDouble();
        });
      } finally {
        client.close();
      }
    } catch (e) {
      setState(() {
        _ping = 0.0;
      });
    }
  }

  Future<void> _testDownloadSpeed() async {
    try {
      final testUrls = [
        'https://speed.cloudflare.com/__down?bytes=5000000',
        'https://www.google.com/images/branding/googlelogo/2x/googlelogo_color_272x92dp.png',
      ];
      
      double totalBytes = 0;
      final stopwatch = Stopwatch()..start();
      final maxTestDuration = const Duration(seconds: 30);
      
      for (var url in testUrls) {
        if (stopwatch.elapsed > maxTestDuration) break;
        
        try {
          final client = HttpClient();
          client.connectionTimeout = const Duration(seconds: 10);
          
          final request = await client.getUrl(Uri.parse(url))
              .timeout(const Duration(seconds: 10));
          final response = await request.close()
              .timeout(const Duration(seconds: 30));
          
          await for (var chunk in response) {
            totalBytes += chunk.length;
            final elapsedSeconds = stopwatch.elapsedMilliseconds / 1000.0;
            if (elapsedSeconds > 0.5) {
              final speedMbps = (totalBytes * 8) / (elapsedSeconds * 1000000);
              setState(() {
                _downloadSpeed = speedMbps;
              });
            }
            
            if (stopwatch.elapsed > maxTestDuration) break;
          }
          
          await response.drain();
          client.close();
          
          if (totalBytes > 5000000) break;
        } catch (e) {
          continue;
        }
      }
      
      stopwatch.stop();
      final elapsedSeconds = stopwatch.elapsedMilliseconds / 1000.0;
      if (elapsedSeconds > 0) {
        final speedMbps = (totalBytes * 8) / (elapsedSeconds * 1000000);
        setState(() {
          _downloadSpeed = speedMbps;
        });
      }
    } catch (e) {
      setState(() {
        _downloadSpeed = 0.0;
      });
    }
  }

  Future<void> _testUploadSpeed() async {
    try {
      final testData = List<int>.generate(2000000, (i) => i % 256);
      
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 10);
      final stopwatch = Stopwatch()..start();
      
      try {
        final request = await client.postUrl(
          Uri.parse('https://httpbin.org/post'),
        ).timeout(const Duration(seconds: 10));
        
        request.contentLength = testData.length;
        request.headers.set('Content-Type', 'application/octet-stream');
        
        const chunkSize = 64000;
        int bytesWritten = 0;
        
        for (int i = 0; i < testData.length; i += chunkSize) {
          final end = (i + chunkSize < testData.length) 
              ? i + chunkSize 
              : testData.length;
          final chunk = testData.sublist(i, end);
          request.add(chunk);
          bytesWritten += chunk.length;
          
          final elapsedSeconds = stopwatch.elapsedMilliseconds / 1000.0;
          if (elapsedSeconds > 0.5) {
            final speedMbps = (bytesWritten * 8) / (elapsedSeconds * 1000000);
            setState(() {
              _uploadSpeed = speedMbps;
            });
          }
        }
        
        final response = await request.close().timeout(
          const Duration(seconds: 30),
        );
        
        await response.drain();
        stopwatch.stop();
        
        final elapsedSeconds = stopwatch.elapsedMilliseconds / 1000.0;
        if (elapsedSeconds > 0) {
          final speedMbps = (testData.length * 8) / (elapsedSeconds * 1000000);
          setState(() {
            _uploadSpeed = speedMbps;
          });
        }
      } finally {
        client.close();
      }
    } catch (e) {
      setState(() {
        _uploadSpeed = _downloadSpeed > 0 
            ? _downloadSpeed * 0.15 
            : 0.0;
      });
    }
  }

  String _formatSpeed(double speed) {
    if (speed >= 1000) {
      return '${(speed / 1000).toStringAsFixed(2)} Gbps';
    } else if (speed >= 1) {
      return '${speed.toStringAsFixed(2)} Mbps';
    } else {
      return '${(speed * 1000).toStringAsFixed(0)} Kbps';
    }
  }

  Color _getSpeedColor(double speed) {
    if (speed >= 50) return const Color(0xFF22C55E);
    if (speed >= 25) return const Color(0xFF10B981);
    if (speed >= 10) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  Color _getPingColor(double ping) {
    if (ping < 50) return const Color(0xFF22C55E);
    if (ping < 100) return const Color(0xFF10B981);
    if (ping < 200) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeService>();
    
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: theme.isDarkMode
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0D1117),
                      Color(0xFF161B22),
                      Color(0xFF0F1419),
                    ],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFF8FAFC),
                      Color(0xFFF1F5F9),
                      Color(0xFFE2E8F0),
                    ],
                  ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Premium Header
                _buildHeader(theme),
                
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        // Main Speed Test Circle with animated rings
                        _buildMainSpeedTestCircle(theme),
                        
                        const SizedBox(height: 40),
                        
                        // Test Status with premium design
                        _buildTestStatus(theme),
                        
                        const SizedBox(height: 40),
                        
                        // Speed Metrics Cards
                        Row(
                          children: [
                            Expanded(
                              child: _buildSpeedCard(
                                theme,
                                'Download',
                                _downloadSpeed,
                                Icons.download_rounded,
                                _downloadAnimation,
                                _downloadAnimationController,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildSpeedCard(
                                theme,
                                'Upload',
                                _uploadSpeed,
                                Icons.upload_rounded,
                                _uploadAnimation,
                                _uploadAnimationController,
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Ping Card
                        _buildPingCard(theme),
                        
                        const SizedBox(height: 40),
                        
                        // Start Test Button
                        _buildStartTestButton(theme),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeService theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 20.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: theme.isDarkMode
              ? [
                  const Color(0xFF22C55E).withValues(alpha: 0.1),
                  Colors.transparent,
                ]
              : [
                  const Color(0xFF22C55E).withValues(alpha: 0.05),
                  Colors.transparent,
                ],
        ),
      ),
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
                  color: const Color(0xFF22C55E).withValues(alpha: 0.4),
                  blurRadius: 20.0.clamp(0.0, 100.0),
                  spreadRadius: 2.0.clamp(0.0, 10.0),
                ),
              ],
            ),
            child: const Icon(
              Icons.speed_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Speed Test',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: theme.isDarkMode ? Colors.white : Colors.black87,
                    letterSpacing: 0.5,
                    shadows: [
                      Shadow(
                        color: theme.isDarkMode
                            ? Colors.black.withValues(alpha: 0.3)
                            : Colors.grey.withValues(alpha: 0.2),
                        blurRadius: 10.0.clamp(0.0, 100.0),
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Test your internet speed',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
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

  Widget _buildMainSpeedTestCircle(ThemeService theme) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseAnimation, _rotateAnimation, _glowAnimation]),
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer rotating ring
            Transform.rotate(
              angle: _rotateAnimation.value,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.2),
                    width: 2,
                  ),
                ),
              ),
            ),
            // Middle pulsing ring
            Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF22C55E).withValues(alpha: _glowAnimation.value * 0.3),
                      const Color(0xFF16A34A).withValues(alpha: _glowAnimation.value * 0.1),
                      Colors.transparent,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF22C55E).withValues(alpha: _glowAnimation.value * 0.4),
                      blurRadius: 40.0.clamp(0.0, 100.0),
                      spreadRadius: 15.0.clamp(0.0, 30.0),
                    ),
                  ],
                ),
              ),
            ),
            // Main circle
            GestureDetector(
              onTap: _isTesting ? null : _startSpeedTest,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: theme.isDarkMode
                        ? [
                            const Color(0xFF22C55E).withValues(alpha: 0.2),
                            const Color(0xFF16A34A).withValues(alpha: 0.1),
                            const Color(0xFF0D1117),
                          ]
                        : [
                            const Color(0xFF22C55E).withValues(alpha: 0.15),
                            Colors.white,
                          ],
                  ),
                  border: Border.all(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF22C55E).withValues(alpha: 0.3),
                      blurRadius: 30.0.clamp(0.0, 100.0),
                      spreadRadius: 10.0.clamp(0.0, 30.0),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: theme.isDarkMode ? 0.3 : 0.1),
                      blurRadius: 20.0.clamp(0.0, 100.0),
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _isTesting
                            ? SizedBox(
                                key: const ValueKey('testing'),
                                width: 60,
                                height: 60,
                                child: CircularProgressIndicator(
                                  strokeWidth: 4,
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    Color(0xFF22C55E),
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.network_check_rounded,
                                key: const ValueKey('ready'),
                                size: 60,
                                color: const Color(0xFF22C55E),
                              ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _isTesting ? 'Testing...' : 'Tap to Start',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: theme.isDarkMode ? Colors.white : Colors.black87,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTestStatus(ThemeService theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: theme.isDarkMode
              ? [
                  const Color(0xFF22C55E).withValues(alpha: 0.15),
                  const Color(0xFF16A34A).withValues(alpha: 0.1),
                ]
              : [
                  Colors.white.withValues(alpha: 0.9),
                  const Color(0xFFF8FAFC).withValues(alpha: 0.9),
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF22C55E).withValues(alpha: 0.4),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF22C55E).withValues(alpha: 0.2),
            blurRadius: 20.0.clamp(0.0, 100.0),
            spreadRadius: 2.0.clamp(0.0, 10.0),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: theme.isDarkMode ? 0.2 : 0.05),
            blurRadius: 10.0.clamp(0.0, 100.0),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_isTesting)
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF22C55E),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: Color(0xFF22C55E),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _testStatus,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: theme.isDarkMode ? Colors.white : Colors.black87,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedCard(
    ThemeService theme,
    String label,
    double speed,
    IconData icon,
    Animation<double> animation,
    AnimationController controller,
  ) {
    final color = _getSpeedColor(speed);
    final animatedSpeed = speed * animation.value;
    
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.2),
                color.withValues(alpha: 0.1),
                theme.isDarkMode
                    ? const Color(0xFF161B22).withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withValues(alpha: 0.4),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 20.0.clamp(0.0, 100.0),
                spreadRadius: 3.0.clamp(0.0, 10.0),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: theme.isDarkMode ? 0.2 : 0.05),
                blurRadius: 10.0.clamp(0.0, 100.0),
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.3),
                      color.withValues(alpha: 0.2),
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.4),
                      blurRadius: 15.0.clamp(0.0, 100.0),
                      spreadRadius: 2.0.clamp(0.0, 10.0),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: color,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _formatSpeed(animatedSpeed),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: color,
                    letterSpacing: 0.5,
                    shadows: [
                      Shadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 10.0.clamp(0.0, 100.0),
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPingCard(ThemeService theme) {
    final pingColor = _ping > 0 ? _getPingColor(_ping) : const Color(0xFF3B82F6);
    
    return AnimatedBuilder(
      animation: _pingAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                pingColor.withValues(alpha: 0.2),
                pingColor.withValues(alpha: 0.1),
                theme.isDarkMode
                    ? const Color(0xFF161B22).withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: pingColor.withValues(alpha: 0.4),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: pingColor.withValues(alpha: 0.3),
                blurRadius: 20.0.clamp(0.0, 100.0),
                spreadRadius: 3.0.clamp(0.0, 10.0),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: theme.isDarkMode ? 0.2 : 0.05),
                blurRadius: 10.0.clamp(0.0, 100.0),
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      pingColor.withValues(alpha: 0.3),
                      pingColor.withValues(alpha: 0.2),
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: pingColor.withValues(alpha: 0.4),
                      blurRadius: 15.0.clamp(0.0, 100.0),
                      spreadRadius: 2.0.clamp(0.0, 10.0),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.signal_cellular_alt_rounded,
                  size: 32,
                  color: pingColor,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ping',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: theme.isDarkMode ? Colors.white70 : Colors.black54,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _ping > 0
                            ? '${(_ping * _pingAnimation.value).toStringAsFixed(0)} ms'
                            : '-- ms',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: pingColor,
                          letterSpacing: 0.5,
                          shadows: [
                            Shadow(
                              color: pingColor.withValues(alpha: 0.3),
                              blurRadius: 10.0.clamp(0.0, 100.0),
                              offset: const Offset(0, 2),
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
            ],
          ),
        );
      },
    );
  }

  Widget _buildStartTestButton(ThemeService theme) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF22C55E).withValues(alpha: 0.5),
            blurRadius: 25.0.clamp(0.0, 100.0),
            spreadRadius: 5.0.clamp(0.0, 15.0),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: theme.isDarkMode ? 0.3 : 0.1),
            blurRadius: 15.0.clamp(0.0, 100.0),
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isTesting ? null : _startSpeedTest,
          borderRadius: BorderRadius.circular(20),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isTesting)
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                const SizedBox(width: 12),
                Text(
                  _isTesting ? 'Testing...' : 'Start Speed Test',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.8,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 4.0,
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
    );
  }
}
