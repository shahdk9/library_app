import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'package:library_app/core/theme/app_theme.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/views/auth/welcome_screen.dart';

import 'package:library_app/core/network/api_service.dart';
import 'package:library_app/services/auth_service.dart';
import 'package:library_app/controllers/auth_controller.dart';
import 'package:library_app/views/customer/main_screen.dart';
import 'package:library_app/views/admin/admin_layout.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Get.put<ApiService>(ApiService(), permanent: true);

  Get.put<AuthService>(AuthService(Get.find<ApiService>()), permanent: true);

  Get.put<AuthController>(
    AuthController(Get.find<AuthService>()),
    permanent: true,
  );
  await Get.find<AuthController>().restoreSession();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: AppStrings.appName,

      theme: AppTheme.lightTheme,

      locale: Locale(AppStrings.isArabic ? 'ar' : 'en'),

      supportedLocales: const [Locale('ar'), Locale('en')],

      localizationsDelegates: GlobalMaterialLocalizations.delegates,

      home: authController.isLoggedIn
          ? (authController.isAdmin ? AdminLayout() : MainScreen())
          : const WelcomeScreen(),
    );
  }
}
