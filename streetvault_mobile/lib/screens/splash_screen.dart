import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:streetvault_mobile/core/theme/app_theme.dart';
import 'package:streetvault_mobile/providers/auth_provider.dart';
import 'package:streetvault_mobile/navigation/main_navigation.dart';
import 'package:streetvault_mobile/screens/welcome/welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fade;

  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fade = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    _fadeController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _start();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final startedAt = DateTime.now();

    final auth = context.read<AuthProvider>();
    try {
      await auth.tryAutoLogin();
    } catch (_) {
      // abaikan error, anggap belum login
    }

    const minDuration = Duration(milliseconds: 2500);
    final elapsed = DateTime.now().difference(startedAt);
    if (elapsed < minDuration) {
      await Future.delayed(minDuration - elapsed);
    }

    if (!mounted || _navigated) return;
    _navigated = true;

    final next = auth.isLoggedIn ? const MainNavigation() : const WelcomeScreen();

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 800),
        pageBuilder: (_, __, ___) => next,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubic,
          );

          final scale = Tween<double>(begin: 1.0, end: 1.6).animate(curved);
          final splashFade = Tween<double>(begin: 1.0, end: 0.0).animate(curved);
          final childFade = Tween<double>(begin: 0.0, end: 1.0).animate(curved);

          return Stack(
            fit: StackFit.expand,
            children: [
              // Halaman tujuan
              FadeTransition(opacity: childFade, child: child),

              // Splash di atas — IgnorePointer agar tidak menangkap tap
              IgnorePointer(
                child: FadeTransition(
                  opacity: splashFade,
                  child: ScaleTransition(
                    scale: scale,
                    child: const _SplashCurtain(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: Image.asset(
            'assets/images/logo-streetvault2.png',
            width: 200,
            height: 200,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.local_mall,
              color: Colors.white,
              size: 96,
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashCurtain extends StatelessWidget {
  const _SplashCurtain();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      body: Center(
        child: Image.asset(
          'assets/images/logo-streetvault2.png',
          width: 200,
          height: 200,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.local_mall,
            color: Colors.white,
            size: 96,
          ),
        ),
      ),
    );
  }
}