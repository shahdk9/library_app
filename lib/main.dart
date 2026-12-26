import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:library_app/core/theme/app_theme.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/views/auth/onboarding_screen.dart';
import 'package:library_app/views/widgets/onboarding_cats.dart';
import 'package:library_app/views/auth/splash_screen.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await OnboardingCats.preload();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      theme: AppTheme.lightTheme,
      locale: Locale(AppStrings.isArabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const SplashScreen(),
    );
  }
}
