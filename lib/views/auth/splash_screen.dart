import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:lottie/lottie.dart';

import '../../core/theme/app_strings.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late final AnimationController _controller;

  bool _started = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this);
  }

  Future<void> _playAnimation(
    LottieComposition composition,
  ) async {
    if (_started || !mounted) return;

    _started = true;
    _controller.duration = composition.duration;

    try {
      await _controller.forward().orCancel;
    } on TickerCanceled {
      return;
    }

    _goToOnboarding();
  }

  void _goToOnboarding() {
    if (!mounted || _navigated) return;

    _navigated = true;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration:
            const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) {
          return const OnboardingScreen();
        },
        transitionsBuilder:
            (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6B2629),

      body: Center(
        child: Lottie.asset(
          AppStrings.isArabic
              ? 'assets/lottie/kitabi_ar.json'
              : 'assets/lottie/kitabi_en.json',

          width: 350,
          height: 350,

          controller: _controller,
          repeat: false,
          fit: BoxFit.contain,

          onLoaded: _playAnimation,

          errorBuilder: (context, error, stackTrace) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _goToOnboarding(),
            );

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}