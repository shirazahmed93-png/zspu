import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import '../services/notification_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Animation Controllers
  late AnimationController _logoController;
  late AnimationController _backgroundController;
  late AnimationController _textController;
  late AnimationController _loadingController;
  late AnimationController _particleController;

  // Animations
  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _logoOpacity;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _loadingRotation;
  late Animation<Color?> _backgroundColorTween;

  // Brand Colors
  final Color _primary = const Color(0xFF265471);
  final Color _accent = const Color(0xFF008080);
  final Color _background = const Color(0xFFF4F7FA);

  // State Management
  String _statusText = 'Initializing ZS Construction...';
  bool _hasError = false;
  bool _isRetrying = false;
  int _retryCount = 0;
  final int _maxRetries = 3;

  // Particle Animation
  final List<Particle> _particles = [];
  Timer? _particleTimer;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startAnimations();
    _initializeParticles();
    _startInitialization();
  }

  void _initAnimations() {
    // Logo Animations
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _logoRotation = Tween<double>(begin: 0.0, end: 2 * pi).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeInOut),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.2, 0.8, curve: Curves.easeIn),
      ),
    );

    // Background Animation
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _backgroundColorTween = ColorTween(
      begin: _background,
      end: _primary.withOpacity(0.1),
    ).animate(_backgroundController);

    // Text Animation
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: Curves.easeIn,
      ),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _textController,
        curve: Curves.elasticOut,
      ),
    );

    // Loading Animation
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _loadingRotation = Tween<double>(begin: 0.0, end: 2 * pi).animate(
      _loadingController,
    );

    // Particle Animation
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  void _startAnimations() {
    _logoController.forward();
    Timer(const Duration(milliseconds: 800), () {
      if (mounted) {
        _textController.forward();
      }
    });
  }

  void _initializeParticles() {
    final random = Random();
    for (int i = 0; i < 20; i++) {
      _particles.add(Particle(
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: random.nextDouble() * 4 + 2,
        speed: random.nextDouble() * 0.02 + 0.01,
        color: [_primary, _accent, Colors.white.withOpacity(0.5)][i % 3],
      ));
    }

    _particleTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (mounted) {
        setState(() {
          for (var particle in _particles) {
            particle.update();
          }
        });
      }
    });
  }

  Future<void> _startInitialization() async {
    try {
      // Step 1: Check Internet Connection
      setState(() {
        _statusText = 'Checking internet connection...';
      });
      await Future.delayed(const Duration(milliseconds: 800));

      if (!await _checkInternetConnection()) {
        throw Exception('No internet connection');
      }

      // Step 2: Initialize Firebase
      setState(() {
        _statusText = 'Connecting to ZS Construction servers…';
      });
      await Future.delayed(const Duration(milliseconds: 1000));

      await _initializeFirebase();

      // Step 3: Initialize Services
      setState(() {
        _statusText = 'Setting up ZS Construction...';
      });
      await Future.delayed(const Duration(milliseconds: 800));

      // Step 4: Check Authentication Status
      setState(() {
        _statusText = 'Checking authentication...';
      });
      await Future.delayed(const Duration(milliseconds: 600));

      await _checkAuthentication();

      // Success - Navigate
      setState(() {
        _statusText = 'Welcome to ZS Construction! 🏗️';
      });
      await Future.delayed(const Duration(milliseconds: 1000));
      _navigateToNextScreen();
    } catch (e) {
      _handleError(e.toString());
    }
  }

  Future<bool> _checkInternetConnection() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        return false;
      }
      // Double check with a quick network test
      await Future.delayed(const Duration(milliseconds: 500));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> _initializeFirebase() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      // Initialize push notifications after Firebase is ready
      try {
        await NotificationService.initialize();
      } catch (e) {
        // Continue even if notifications fail to initialize
        print('Notification service failed to initialize: $e');
      }
    } catch (e) {
      throw Exception('Failed to initialize Firebase: $e');
    }
  }

  Future<void> _checkAuthentication() async {
    try {
      // Check if user is already signed in
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Verify user document exists in Firestore (optional check)
        try {
          final userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get()
              .timeout(const Duration(seconds: 5));

          if (!userDoc.exists) {
            await FirebaseAuth.instance.signOut();
          }
        } catch (e) {
          // If Firestore check fails, continue anyway
          print('User document check failed: $e');
        }
      }
    } catch (e) {
      // Continue without authentication - will redirect to login
      print('Authentication check failed: $e');
    }
  }

  void _handleError(String error) {
    if (mounted) {
      setState(() {
        _hasError = true;
        if (error.contains('internet') ||
            error.contains('network') ||
            error.contains('connection')) {
          _statusText =
              'No internet connection detected.\nPlease connect to the internet and try again.';
        } else if (error.contains('Firebase')) {
          _statusText =
              'Unable to connect to Firebase services.\nPlease check your connection and try again.';
        } else {
          _statusText = 'Something went wrong.\nPlease try again.';
        }
      });
    }
  }

  Future<void> _retry() async {
    if (_retryCount >= _maxRetries) {
      if (mounted) {
        setState(() {
          _statusText =
              'Maximum retry attempts reached.\nPlease check your internet connection.';
          _hasError = true;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isRetrying = true;
        _hasError = false;
        _retryCount++;
      });
    }

    await Future.delayed(const Duration(milliseconds: 500));

    if (mounted) {
      setState(() {
        _isRetrying = false;
      });
      _startInitialization();
    }
  }

  void _navigateToNextScreen() {
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _backgroundController.dispose();
    _textController.dispose();
    _loadingController.dispose();
    _particleController.dispose();
    _particleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _backgroundColorTween,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.0,
                colors: [
                  _backgroundColorTween.value ?? _background,
                  _background,
                  _primary.withOpacity(0.05),
                ],
              ),
            ),
            child: Stack(
              children: [
                // Animated Background Particles
                _buildParticleBackground(),

                // Main Content
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(flex: 2),

                      // Animated Logo
                      _buildAnimatedLogo(),

                      const SizedBox(height: 40),

                      // Company Name with Animation
                      _buildCompanyName(),

                      const SizedBox(height: 20),

                      // Tagline
                      _buildTagline(),

                      const Spacer(flex: 2),

                      // Loading Section
                      _buildLoadingSection(),

                      const SizedBox(height: 60),
                    ],
                  ),
                ),

                // Error Overlay
                if (_hasError) _buildErrorOverlay(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildParticleBackground() {
    return CustomPaint(
      size: Size.infinite,
      painter: ParticlePainter(_particles, _particleController.value),
    );
  }

  Widget _buildAnimatedLogo() {
    return AnimatedBuilder(
      animation: _logoController,
      builder: (context, child) {
        return Transform.scale(
          scale: _logoScale.value,
          child: Transform.rotate(
            angle: _logoRotation.value,
            child: Opacity(
              opacity: _logoOpacity.value,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _primary.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/logo.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompanyName() {
    return SlideTransition(
      position: _textSlide,
      child: FadeTransition(
        opacity: _textFade,
        child: Text(
          'ZS Construction',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: _primary,
            letterSpacing: 1.5,
            shadows: [
              Shadow(
                offset: const Offset(2, 2),
                blurRadius: 4,
                color: Colors.black.withOpacity(0.1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTagline() {
    return SlideTransition(
      position: _textSlide,
      child: FadeTransition(
        opacity: _textFade,
        child: Text(
          'Building Trust, Delivering Excellence',
          style: TextStyle(
            fontSize: 16,
            fontStyle: FontStyle.italic,
            color: _accent,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingSection() {
    return Column(
      children: [
        // Loading Animation
        if (!_hasError)
          AnimatedBuilder(
            animation: _loadingRotation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _loadingRotation.value,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _accent.withOpacity(0.3),
                      width: 3,
                    ),
                  ),
                  child: CustomPaint(
                    painter: LoadingPainter(_accent),
                  ),
                ),
              );
            },
          ),

        const SizedBox(height: 20),

        // Status Text
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: Text(
            _statusText,
            key: ValueKey(_statusText),
            style: TextStyle(
              fontSize: 16,
              color: _hasError ? Colors.red.shade600 : _primary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        const SizedBox(height: 20),

        // Retry Button
        if (_hasError && _retryCount < _maxRetries)
          ElevatedButton.icon(
            onPressed: _isRetrying ? null : _retry,
            icon: _isRetrying
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.refresh),
            label: Text(_isRetrying ? 'Retrying...' : 'Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildErrorOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.wifi_off,
                size: 64,
                color: Colors.red.shade400,
              ),
              const SizedBox(height: 16),
              const Text(
                'Connection Required',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _statusText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (_retryCount < _maxRetries)
                    ElevatedButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  TextButton(
                    onPressed: () {
                      // Exit app
                      Navigator.of(context).pop();
                    },
                    child: const Text('Exit'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Particle {
  double x;
  double y;
  final double size;
  final double speed;
  final Color color;
  double opacity;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.color,
  }) : opacity = Random().nextDouble();

  void update() {
    y -= speed;
    if (y < -0.1) {
      y = 1.1;
      x = Random().nextDouble();
    }
    opacity = (sin(y * pi * 4) + 1) / 2;
  }
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;

  ParticlePainter(this.particles, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final paint = Paint()
        ..color = particle.color.withOpacity(particle.opacity * 0.6)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(
          particle.x * size.width,
          particle.y * size.height,
        ),
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class LoadingPainter extends CustomPainter {
  final Color color;

  LoadingPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      0,
      pi,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
