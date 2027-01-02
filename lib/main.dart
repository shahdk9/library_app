import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'package:library_app/core/theme/app_theme.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/views/auth/welcome_screen.dart';
import 'package:library_app/views/auth/splash_screen.dart';

import 'package:library_app/core/network/api_service.dart';
import 'package:library_app/services/auth_service.dart';
import 'package:library_app/controllers/auth_controller.dart';
import 'package:library_app/views/customer/main_screen.dart';
import 'package:library_app/views/admin/admin_layout.dart';

import 'controllers/notification_controller.dart';
import 'services/notification_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  Get.put<ApiService>(ApiService(), permanent: true);

  Get.put<AuthService>(AuthService(Get.find<ApiService>()), permanent: true);

  Get.put<AuthController>(
    AuthController(Get.find<AuthService>()),
    permanent: true,
  );

  Get.put<NotificationController>(
    NotificationController(NotificationService(Get.find<ApiService>())),
    permanent: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthController authController;
  late final Future<void> sessionFuture;

  @override
  void initState() {
    super.initState();

    authController = Get.find<AuthController>();

    sessionFuture = _restoreSession();
  }

  Future<void> _restoreSession() async {
    debugPrint('START SESSION');

    try {
      await authController.restoreSession();
    } catch (e) {
      debugPrint('SESSION RESTORE FAILED');
    }

    debugPrint('SESSION READY');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: AppStrings.appName,

      theme: AppTheme.lightTheme,

      locale: Locale(AppStrings.isArabic ? 'ar' : 'en'),

      supportedLocales: const [Locale('ar'), Locale('en')],

      localizationsDelegates: GlobalMaterialLocalizations.delegates,

      home: SplashScreen(
        nextScreen: FutureBuilder<void>(
          future: sessionFuture,

          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                backgroundColor: Color(0xFF611C26),

                body: Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFFC7A11C),
                    strokeWidth: 2,
                  ),
                ),
              );
            }

            if (authController.isLoggedIn) {
              if (authController.isAdmin) {
                return const AdminLayout();
              }

              return const MainScreen();
            }

            return const WelcomeScreen();
          },
        ),
      ),
    );
  }
}
