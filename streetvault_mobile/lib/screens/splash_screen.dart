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

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _start();
    });
  }

  Future<void> _start() async {
    final startedAt = DateTime.now();

    final auth = context.read<AuthProvider>();
    try {
      await auth.tryAutoLogin();
    } catch (_) {
      // abaikan error, anggap belum login
    }

    // Pastikan splash tampil minimal 2.5 detik sejak frame pertama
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
          final screenHeight = MediaQuery.of(context).size.height;

          return AnimatedBuilder(
            animation: curved,
            builder: (context, _) {
              final t = curved.value;

              return Stack(
                fit: StackFit.expand,
                children: [
                  child,
                  Transform.translate(
                    offset: Offset(0, -t * screenHeight),
                    child: const _SplashCurtain(),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const _SplashCurtain();
  }
}

class _SplashCurtain extends StatelessWidget {
  const _SplashCurtain();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo-streetvault.png',
              width: 200,
              height: 200,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.local_mall,
                color: Colors.white,
                size: 96,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Own Your Style. Find Your Identity.',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}