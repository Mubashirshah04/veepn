import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:developer' as developer;

import 'screens/home_screen.dart';
import 'widgets/custom_page_transition.dart';
import 'screens/plan_screen.dart';
import 'screens/servers_screen.dart';
import 'screens/help_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/manage_subscription_screen.dart';
import 'screens/faq_guides_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/terms_conditions_screen.dart';
import 'screens/security_info_screen.dart';
import 'screens/speed_test_screen.dart';
import 'widgets/bottom_navbar.dart';
import 'services/subscription_service.dart';
import 'services/openvpn_service.dart';
import 'services/theme_service.dart';
import 'services/timer_service.dart';
import 'services/vpn_connection_service.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Add global error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    debugPrint('❌ Flutter Error: ${details.exception}');
    developer.log('Flutter Error', name: 'FlutterError', error: details.exception, stackTrace: details.stack);
  };
  
  try {
    // Start app without AdMob
    debugPrint('✅ Starting app without AdMob');
    runApp(GegVpnApp());
    
    // Initialize Firebase in background
    _initializeServicesInBackground();
  } catch (e) {
    debugPrint('❌ App initialization failed: $e');
    developer.log('App initialization failed', name: 'AppInit', error: e.toString());
    
    // Start app even if initialization fails
    runApp(GegVpnApp());
  }
}

void _initializeServicesInBackground() async {
  try {
    // Initialize Firebase in background
    await Firebase.initializeApp();
  } catch (e) {
    developer.log('Background initialization failed', name: 'AppInit', error: e.toString());
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// Add this missing _Root class to fix the compilation error
class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _particleController;
  late AnimationController _glowController;
  late AnimationController _textController;
  
  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _logoOpacity;
  late Animation<double> _textSlide;
  late Animation<double> _textOpacity;
  late Animation<double> _glowPulse;
  late Animation<double> _particleAnimation;

  @override
  void initState() {
    super.initState();
    
    // Main animation controller
    _mainController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    // Particle animation controller
    _particleController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
    
    // Glow animation controller
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    // Text animation controller
    _textController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    // Logo scale animation
    _logoScale = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
    ));
    
    // Logo rotation animation
    _logoRotation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.2, 0.8, curve: Curves.easeInOut),
    ));
    
    // Logo opacity animation
    _logoOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    ));
    
    // Text slide animation
    _textSlide = Tween<double>(
      begin: 100.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeOutCubic,
    ));
    
    // Text opacity animation
    _textOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeOut,
    ));
    
    // Glow pulse animation
    _glowPulse = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
    
    // Particle animation
    _particleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _particleController,
      curve: Curves.linear,
    ));
    
    // Start animations
    _startAnimations();
  }
  
  void _startAnimations() async {
    _mainController.forward();
    await Future.delayed(const Duration(milliseconds: 500));
    _textController.forward();
    _glowController.repeat(reverse: true);
    _particleController.repeat();
    
    // No need to preload ads here since they're initialized in main()
    
    // Wait for 1.5 seconds then navigate
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const _Root()),
      );
    }
  }
  
  // Removed _preloadAdsDuringSplash as ads are now initialized in main()

  @override
  void dispose() {
    _mainController.dispose();
    _particleController.dispose();
    _glowController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0D1117),
              const Color(0xFF161B22),
              const Color(0xFF0F1419),
              const Color(0xFF0D1117),
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Animated background particles
            ...List.generate(20, (index) => _buildParticle(index)),
            
            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated Logo with multiple effects
                  AnimatedBuilder(
                    animation: Listenable.merge([_mainController, _glowController]),
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _logoScale.value,
                        child: Transform.rotate(
                          angle: _logoRotation.value * 2 * 3.14159,
                          child: Opacity(
                            opacity: _logoOpacity.value,
                            child: AnimatedBuilder(
                              animation: _glowPulse,
                              builder: (context, child) {
                                return Container(
                                  width: 140,
                                  height: 140,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF22C55E).withValues(alpha: 0.4 + (_glowPulse.value * 0.3)),
                                        blurRadius: (30 + (_glowPulse.value * 25)).clamp(5.0, 100.0),
                                        spreadRadius: (8 + (_glowPulse.value * 12)).clamp(0.0, 30.0),
                                      ),
                                      BoxShadow(
                                        color: const Color(0xFF10B981).withValues(alpha: 0.2 + (_glowPulse.value * 0.2)),
                                        blurRadius: (50 + (_glowPulse.value * 30)).clamp(5.0, 100.0),
                                        spreadRadius: (15 + (_glowPulse.value * 15)).clamp(0.0, 30.0),
                                      ),
                                    ],
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          const Color(0xFF22C55E).withValues(alpha: 0.9),
                                          const Color(0xFF16A34A).withValues(alpha: 0.8),
                                          const Color(0xFF059669).withValues(alpha: 0.7),
                                        ],
                                        stops: const [0.0, 0.6, 1.0],
                                      ),
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.2),
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.security,
                                        size: 70,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 50),
                  
                  // Animated App Name with premium effects
                  AnimatedBuilder(
                    animation: _textController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _textSlide.value),
                        child: Opacity(
                          opacity: _textOpacity.value,
                          child: Column(
                            children: [
                              // Main title with gradient
                              ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: [
                                    const Color(0xFF22C55E),
                                    const Color(0xFF10B981),
                                    const Color(0xFF059669),
                                  ],
                                ).createShader(bounds),
                                child: Text(
                                  'GEG VPN',
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 3,
                                    shadows: [
                                      Shadow(
                                        color: const Color(0xFF22C55E).withValues(alpha: 0.6),
                                        blurRadius: 15,
                                        offset: const Offset(0, 0),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Subtitle with animation
                              AnimatedBuilder(
                                animation: _glowPulse,
                                builder: (context, child) {
                                  return Text(
                                    'Secure • Fast • Reliable',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white.withValues(alpha: 0.8 + (_glowPulse.value * 0.2)),
                                      letterSpacing: 1.5,
                                      shadows: [
                                        Shadow(
                                          color: const Color(0xFF22C55E).withValues(alpha: 0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 0),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 80),
                  
                  // Premium loading indicator
                  AnimatedBuilder(
                    animation: _glowPulse,
                    builder: (context, child) {
                      return Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF22C55E).withValues(alpha: 0.3 + (_glowPulse.value * 0.2)),
                              blurRadius: (15 + (_glowPulse.value * 10)).clamp(5.0, 50.0),
                              spreadRadius: (3 + (_glowPulse.value * 5)).clamp(0.0, 20.0),
                            ),
                          ],
                        ),
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            const Color(0xFF22C55E).withValues(alpha: 0.9 + (_glowPulse.value * 0.1)),
                          ),
                          strokeWidth: 4,
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildParticle(int index) {
    return AnimatedBuilder(
      animation: _particleAnimation,
      builder: (context, child) {
        final double progress = (_particleAnimation.value + (index * 0.1)) % 1.0;
        final double opacity = (1.0 - progress) * 0.6;
        final double size = 2.0 + (progress * 3.0);
        final double x = (index * 37.0) % MediaQuery.of(context).size.width;
        final double y = MediaQuery.of(context).size.height * (1.0 - progress);
        
        return Positioned(
          left: x,
          top: y,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF22C55E).withValues(alpha: 0.8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.5),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class GegVpnApp extends StatelessWidget {
  const GegVpnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeService()),
        ChangeNotifierProvider(create: (_) => SubscriptionService()),
        ChangeNotifierProvider(create: (_) => OpenVpnService()),
        ChangeNotifierProvider(create: (_) => TimerService()),
        ChangeNotifierProvider(create: (_) => VpnConnectionService()),
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: Consumer<ThemeService>(
        builder: (context, themeService, child) {
          final themeData = themeService.themeData.copyWith(
            // Premium smooth page transitions
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: CustomPageTransitionBuilder(),
                TargetPlatform.iOS: CustomPageTransitionBuilder(),
              },
            ),
          );
          
          return MaterialApp(
            title: 'GEG VPN',
            debugShowCheckedModeBanner: false,
            theme: themeData,
            home: const SplashScreen(),
            routes: {
              '/plans': (context) => const PlanScreen(),
              '/login': (context) => const LoginScreen(),
              '/signup': (context) => const SignupScreen(),
              '/manage-subscription': (context) => const ManageSubscriptionScreen(),
              '/faq': (context) => const FaqGuidesScreen(),
              '/privacy': (context) => const PrivacyPolicyScreen(),
              '/terms': (context) => const TermsConditionsScreen(),
              '/security': (context) => const SecurityInfoScreen(),
            },
          );
        },
      ),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  int _index = 0;

  List<Widget> get _screens => [
    HomeScreen(
      onNavigateToPlans: () => setState(() => _index = 1),
    ),
    const PlanScreen(),
    const ServersScreen(),
    const SpeedTestScreen(),
    const HelpScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: Builder(
          builder: (context) => Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF22C55E).withValues(alpha: 0.15),
                  const Color(0xFF16A34A).withValues(alpha: 0.1),
                ],
              ),
            ),
            child: IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                HapticFeedback.lightImpact();
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.security,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'GEG VPN',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF22C55E).withValues(alpha: 0.15),
                  const Color(0xFF16A34A).withValues(alpha: 0.1),
                ],
              ),
            ),
            child: IconButton(
              icon: Icon(
                themeService.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                size: 22,
              ),
              onPressed: () {
                themeService.toggleTheme();
                HapticFeedback.mediumImpact();
              },
            ),
          ),
        ],
      ),
      body: _screens[_index],
      bottomNavigationBar: BottomNavBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
      drawer: _buildDrawer(),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Text(
              'GEG VPN',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _index = 0);
            },
          ),
          ListTile(
            leading: const Icon(Icons.star),
            title: const Text('Premium Plans'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _index = 1);
            },
          ),
        ListTile(
          leading: const Icon(Icons.manage_accounts, color: Color(0xFF22C55E)),
          title: const Text('Manage Subscription'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/manage-subscription');
          },
        ),
          ListTile(
            leading: const Icon(Icons.dns),
            title: const Text('Servers'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _index = 2);
            },
          ),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Help & Support'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _index = 4);
            },
          ),
          ListTile(
            leading: const Icon(Icons.speed, color: Color(0xFF22C55E)),
            title: const Text('Speed Test'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SpeedTestScreen(),
                ),
              );
            },
          ),
          Consumer<AuthService>(
            builder: (context, auth, child) {
              if (auth.isLoggedIn) {
                return ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  onTap: () {
                    Navigator.pop(context);
                    auth.signOut();
                  },
                );
              } else {
                return Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.login),
                      title: const Text('Login'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/login');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.person_add),
                      title: const Text('Signup'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/signup');
                      },
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
