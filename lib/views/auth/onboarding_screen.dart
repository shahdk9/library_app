import 'package:flutter/material.dart';

import '../../core/theme/app_strings.dart';
import '../widgets/onboarding_cats.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  static const int _pageCount = 3;

  static const Color _background = Color(0xFF6B2629);
  static const Color _cream = Color(0xFFF1E5D5);
  static const Color _beige = Color(0xFFEDDBCD);
  static const Color _darkBurgundy = Color(0xFF421518);
  static const Color _gold = Color(0xFFC7A11C);

  List<String> get _titles => [
    AppStrings.onboardingTitle1,
    AppStrings.onboardingTitle2,
    AppStrings.onboardingTitle3,
  ];

  List<String> get _descriptions => [
    AppStrings.onboardingDescription1,
    AppStrings.onboardingDescription2,
    AppStrings.onboardingDescription3,
  ];

  void _goToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(showGuestOption: true),
      ),
    );
  }

  void _nextPage() {
    if (_currentPage == _pageCount - 1) {
      _goToLogin();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _changeLanguage() {
    setState(() {
      AppStrings.toggleLanguage();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: AppStrings.textDirection,
      child: Scaffold(
        backgroundColor: _background,

        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),

            child: Column(
              children: [
                // Language and Skip
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: _changeLanguage,
                        child: Row(
                          children: [
                            const Icon(Icons.language, color: _cream, size: 20),

                            const SizedBox(width: 6),

                            Text(
                              AppStrings.isArabic ? 'EN' : 'العربية',
                              style: const TextStyle(
                                color: _cream,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),

                      TextButton(
                        onPressed: _goToLogin,
                        child: Text(
                          AppStrings.skip,
                          style: const TextStyle(color: _cream, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                ),

                // Onboarding pages
                // Cat animation
                OnboardingCats(
                  page: _currentPage,
                  size: (MediaQuery.sizeOf(context).height * 0.40)
                      .clamp(120.0, 340.0)
                      .toDouble(),
                ),

                const SizedBox(height: 28),

                // Onboarding texts
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pageCount,

                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },

                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),

                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Text(
                                _titles[index],
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: _cream,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  height: 1.5,
                                ),
                              ),

                              const SizedBox(height: 12),

                              Text(
                                _descriptions[index],
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: _beige,
                                  fontSize: 16,
                                  height: 1.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // Next / Get Started
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,

                    child: ElevatedButton(
                      onPressed: _nextPage,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: _beige,
                        foregroundColor: _darkBurgundy,
                        elevation: 0,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),

                      child: Text(
                        _currentPage == _pageCount - 1
                            ? AppStrings.getStarted
                            : AppStrings.next,

                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Page indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: List.generate(_pageCount, (index) {
                    final bool isActive = _currentPage == index;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),

                      margin: const EdgeInsets.symmetric(horizontal: 4),

                      width: isActive ? 24 : 8,
                      height: 8,

                      decoration: BoxDecoration(
                        color: isActive
                            ? _gold
                            : _cream.withValues(alpha: 0.35),

                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
