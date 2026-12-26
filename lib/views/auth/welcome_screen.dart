import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import '../widgets/animated_library_scene.dart';

import 'auth_choice_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() =>
      _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _opening = false;

  // الانتقال إلى واجهة اختيار الدخول
  void _continue() {
    if (_opening) return;

    setState(() {
      _opening = true;
    });

    final duration =
        MediaQuery.of(context).disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 450);

    Navigator.pushReplacement(
      context,
      PageRouteBuilder<void>(
        transitionDuration: duration,
        reverseTransitionDuration: duration,

        pageBuilder: (
          context,
          animation,
          secondaryAnimation,
        ) {
          return const AuthChoiceScreen();
        },

        transitionsBuilder: (
          context,
          animation,
          secondaryAnimation,
          child,
        ) {
          return FadeTransition(
            opacity: animation.drive(
              CurveTween(
                curve: Curves.easeInOut,
              ),
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (AppStrings.isArabic) {
      return KitabiTypography(
        builder: _buildWelcome,
      );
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
              colors: [
                AppColors.darkBurgundy,
                AppColors.primary,
                AppColors.darkBurgundy,
              ],
              stops: [0, .48, 1],
            ),
          ),

          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 480,
                    ),

                    child: SingleChildScrollView(
                      padding:
                          const EdgeInsets.fromLTRB(
                        24,
                        14,
                        24,
                        22,
                      ),

                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight:
                              (constraints.maxHeight - 36)
                                  .clamp(
                                    0.0,
                                    double.infinity,
                                  )
                                  .toDouble(),
                        ),

                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          children: [
                            // ================= SKIP =================

                            Align(
                              alignment:
                                  AlignmentDirectional.centerEnd,

                              child: TextButton(
                                onPressed:
                                    _opening ? null : _continue,

                                style: TextButton.styleFrom(
                                  foregroundColor:
                                      AppColors.textOnDark,
                                ),

                                child: Text(
                                  AppStrings.skipIntro,
                                ),
                              ),
                            ),

                            // ================= APP NAME =================

                            Text(
                              AppStrings.appName,

                              textAlign: TextAlign.center,

                              style: theme.textTheme.titleLarge
                                  ?.copyWith(
                                color: AppColors.textOnDark,

                                fontWeight: FontWeight.w700,

                                letterSpacing:
                                    arabic ? 0 : 1.8,
                              ),
                            ),

                            const SizedBox(height: 8),

                            // ================= CAT SCENE =================

                            const AnimatedLibraryScene(),

                            // ================= MOTTO =================

                            TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: 0.0,
                                end: 1.0,
                              ),

                              duration:
                                  MediaQuery.of(context)
                                          .disableAnimations
                                      ? Duration.zero
                                      : const Duration(
                                          milliseconds: 1900,
                                        ),

                              curve: const Interval(
                                .55,
                                1,
                                curve: Curves.easeOut,
                              ),

                              builder: (
                                context,
                                value,
                                child,
                              ) {
                                return Opacity(
                                  opacity: value,

                                  child: Transform.translate(
                                    offset: Offset(
                                      0,
                                      6 * (1 - value),
                                    ),

                                    child: child,
                                  ),
                                );
                              },

                              child: const Text(
                                "Come in,\nit's warm here.",

                                textDirection:
                                    TextDirection.ltr,

                                textAlign: TextAlign.center,

                                style: TextStyle(
                                  fontFamily: 'serif',

                                  fontFamilyFallback: [
                                    'Times New Roman',
                                    'serif',
                                  ],

                                  fontStyle: FontStyle.italic,

                                  fontSize: 33,

                                  height: 1.13,

                                  color: AppColors.textOnDark,
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // ================= WELCOME TITLE =================

                            Text(
                              AppStrings.welcomeTitle,

                              textAlign: TextAlign.center,

                              style: theme.textTheme.titleMedium
                                  ?.copyWith(
                                color: AppColors.textOnDark,

                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const SizedBox(height: 7),

                            // ================= WELCOME SUBTITLE =================

                            Text(
                              AppStrings.welcomeSubtitle,

                              textAlign: TextAlign.center,

                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(
                                color: AppColors.textOnDark
                                    .withAlpha(215),
                              ),
                            ),

                            const SizedBox(height: 32),

                            // ================= STEP INSIDE =================

                            SizedBox(
                              width: double.infinity,

                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFFF8EBD9),

                                  foregroundColor:
                                      AppColors.darkBurgundy,

                                  minimumSize:
                                      const Size.fromHeight(54),

                                  elevation: 0,

                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(28),
                                  ),
                                ),

                                onPressed:
                                    _opening ? null : _continue,

                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,

                                  children: [
                                    Text(
                                      AppStrings.stepInside,

                                      style: const TextStyle(
                                        fontWeight:
                                            FontWeight.w700,
                                      ),
                                    ),

                                    const SizedBox(width: 8),

                                    Icon(
                                      arabic
                                          ? Icons.arrow_back
                                          : Icons.arrow_forward,

                                      size: 19,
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
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}