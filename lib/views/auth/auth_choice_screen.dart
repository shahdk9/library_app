import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import '../customer/main_screen.dart';
import '../widgets/bookshelf_scene.dart';

import 'login_screen.dart';
import 'register_screen.dart';

class AuthChoiceScreen extends StatelessWidget {
  const AuthChoiceScreen({super.key});

  static const _cream = Color(0xFFF8EBD9);
  static const _burgundy = Color(0xFF69282B);

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildPage,
    );
  }

  Widget _buildPage(BuildContext context) {
    final arabic = AppStrings.isArabic;

    return Directionality(
      textDirection: AppStrings.textDirection,

      child: Scaffold(
        backgroundColor: _cream,

        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 430,
                  ),

                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 24,
                    ),

                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            (constraints.maxHeight - 48)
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

                          // APP NAME

                          Text(
                            AppStrings.appName,

                            style: TextStyle(
                              fontFamily:
                                  KitabiTypography.headingFamily,

                              fontWeight: FontWeight.w700,

                              fontSize: 32,

                              color: _burgundy,

                              letterSpacing:
                                  arabic ? 0 : 2,
                            ),
                          ),

                          const SizedBox(height: 28),

                          // ANIMATED BOOKSHELF

                          const BookshelfScene(),

                          const SizedBox(height: 20),

                          // ANIMATED TITLE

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
                                        milliseconds: 1800,
                                      ),

                            curve: const Interval(
                              0.35,
                              1.0,
                              curve: Curves.easeOutCubic,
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
                                    15 * (1 - value),
                                  ),

                                  child: child,
                                ),
                              );
                            },

                            child: Text(
                              AppStrings.authChoiceTitle,

                              textAlign: TextAlign.center,

                              style: TextStyle(
                                fontFamily:
                                    KitabiTypography.headingFamily,

                                fontFamilyFallback:
                                    KitabiTypography.headingFallback,

                                fontSize: 34,

                                height: 1.2,

                                fontWeight: FontWeight.w700,

                                color: AppColors.darkBurgundy,
                              ),
                            ),
                          ),

                          const SizedBox(height: 36),

                          // LOGIN BUTTON

                          SizedBox(
                            width: double.infinity,

                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _burgundy,

                                foregroundColor: _cream,

                                minimumSize:
                                    const Size.fromHeight(54),

                                elevation: 3,

                                shadowColor:
                                    const Color(0x3369282B),

                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(28),
                                ),
                              ),

                              onPressed: () {
                                Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const LoginScreen(),
                                  ),
                                );
                              },

                              child: Text(
                                AppStrings.login,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // REGISTER BUTTON

                          SizedBox(
                            width: double.infinity,

                            child: OutlinedButton(
                              style:
                                  OutlinedButton.styleFrom(
                                foregroundColor: _burgundy,

                                minimumSize:
                                    const Size.fromHeight(54),

                                side: const BorderSide(
                                  color: _burgundy,
                                  width: 1.2,
                                ),

                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(28),
                                ),
                              ),

                              onPressed: () {
                                Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const RegisterScreen(),
                                  ),
                                );
                              },

                              child: Text(
                                AppStrings.register,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // BROWSE AS GUEST

                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: _burgundy,
                            ),

                            onPressed: () {
                              Navigator.pushReplacement(
                                context,

                                MaterialPageRoute(
                                  builder: (_) =>
                                      const MainScreen(),
                                ),
                              );
                            },

                            child: Text(
                              AppStrings.browseAsGuest,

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
    );
  }
}