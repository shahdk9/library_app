import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/app_strings.dart';
import 'views/customer/main_screen.dart';

void main() {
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
      home: const MainScreen(),
    );
  }
}
