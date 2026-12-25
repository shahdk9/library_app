import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../customer/main_screen.dart';
import '../widgets/animated_library_scene.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import '../../core/theme/kitabi_typography.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
 @override
Widget build(BuildContext context) {
  if (AppStrings.isArabic) {
    return KitabiTypography(builder: _buildWelcome);
  }

  return _buildWelcome(context);
}

Widget _buildWelcome(BuildContext context) {
  final arabic = AppStrings.isArabic;
  final theme = Theme.of(context);

    return Directionality(
      textDirection: AppStrings.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.darkBurgundy,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.darkBurgundy, AppColors.primary, AppColors.darkBurgundy],
              stops: [0, .48, 1],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 14, 24, 22),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - 36)
                              .clamp(0.0, double.infinity)
                              .toDouble(),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // The old header showed the app name; retain it.
                            Text(
                              AppStrings.appName,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: AppColors.textOnDark,
                                fontWeight: FontWeight.w700,
                                letterSpacing: arabic ? 0 : 1.8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const AnimatedLibraryScene(),
                            // Keep the approved English motto even in Arabic.
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: MediaQuery.of(context).disableAnimations
                                  ? Duration.zero
                                  : const Duration(milliseconds: 1900),
                              curve: const Interval(.55, 1, curve: Curves.easeOut),
                              builder: (context, value, child) => Opacity(
                                opacity: value,
                                child: Transform.translate(
                                  offset: Offset(0, 6 * (1 - value)),
                                  child: child,
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    "Come in,\nit's warm here.",
                                    textDirection: TextDirection.ltr,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'serif',
                                      fontFamilyFallback: ['Times New Roman', 'serif'],
                                      fontStyle: FontStyle.italic,
                                      fontSize: 33,
                                      height: 1.13,
                                      color: AppColors.textOnDark,
                                    ),
                                  ),
                                 
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            // Both original localized texts stay on the page.
                            Text(
                              AppStrings.welcomeTitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.textOnDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              AppStrings.welcomeSubtitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textOnDark.withAlpha(215),
                              ),
                            ),
                            const SizedBox(height: 22),
                            // Same navigation as the repository's WelcomeScreen.
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF8EBD9),
                                  foregroundColor: AppColors.darkBurgundy,
                                  minimumSize: const Size.fromHeight(52),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 13,
                                  ),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  AppStrings.login,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                            const SizedBox(height: 11),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.textOnDark,
                                  side: const BorderSide(color: Color(0xFFF8EBD9)),
                                  minimumSize: const Size.fromHeight(52),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const RegisterScreen(),
                                    ),
                                  );
                                },
                                child: Text(AppStrings.register, textAlign: TextAlign.center),
                              ),
                            ),
                            const SizedBox(height: 6),
                            // main.dart previously opened MainScreen directly.
                            // Preserve that access while login is still a demo.
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.textOnDark,
                              ),
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MainScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                arabic ? 'تصفّح المكتبة' : 'Browse the library',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
