import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';


class OnboardingCats extends StatelessWidget {
  const OnboardingCats({super.key, required this.page, this.size = 320});

  final int page;
  final double size;

  static const background = 'assets/lottie/onboarding_bg.json';

  static const cats = [
    'assets/lottie/cat_1.json',
    'assets/lottie/cat_2.json',
    'assets/lottie/cat_3.json',
  ];

  static Future<void> preload() async {
    await Future.wait([background, ...cats].map((f) => AssetLottie(f).load()));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Lottie.asset(background),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),

            switchInCurve: const Interval(0.267, 1, curve: Curves.easeOutCubic),

            switchOutCurve: const Interval(0.467, 1, curve: Curves.easeInOut),

            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                alignment: const Alignment(0, 0.47),
                scale: Tween(begin: 0.92, end: 1.0).animate(animation),
                child: child,
              ),
            ),

            child: Lottie.asset(cats[page], key: ValueKey(page)),
          ),
        ],
      ),
    );
  }
}
