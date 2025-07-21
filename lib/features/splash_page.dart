
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // Wait for the animation duration (and possibly a bit more for visual comfort)
    await Future.delayed(AppConstants.splashDuration + 500.ms); // Add a small buffer

    if (!mounted) return;

    // Check authentication status
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    final bool isAuthenticated = token != null && token.isNotEmpty;

    // Navigate based on authentication status
    if (isAuthenticated) {
      context.go('/home'); // Go to home if authenticated
    } else {
      context.go('/login'); // Go to login if not authenticated
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.location_on,
              size: 100,
              color: AppColors.white,
            )
                .animate()
                .scale(duration: 500.ms, curve: Curves.easeOut)
                .then(delay: 300.ms)
                .shake(duration: 800.ms, hz: 4),
            const SizedBox(height: 20),
            Text(
              'Location App',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            )
                .animate()
                .fadeIn(duration: 500.ms, curve: Curves.easeIn)
                .then(delay: 300.ms)
                .slideY(begin: 0.2, end: 0, duration: 500.ms, curve: Curves.easeOut),
          ],
        ),
      ),
    );
  }
}