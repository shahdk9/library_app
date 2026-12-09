import 'package:flutter/material.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_strings.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const LibraryApp());
}

class LibraryApp extends StatefulWidget {
  const LibraryApp({super.key});

  @override
  State<LibraryApp> createState() => _LibraryAppState();
}

class _LibraryAppState extends State<LibraryApp> {
  void _handleLanguageToggle() {
    setState(() {
      AppStrings.toggleLanguage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      theme: AppTheme.lightTheme,
      home: Directionality(
        textDirection: AppStrings.textDirection,
        child: ThemeTestScreen(onToggleLanguage: _handleLanguageToggle),
      ),
    );
  }
}

class ThemeTestScreen extends StatelessWidget {
  final VoidCallback onToggleLanguage;

  const ThemeTestScreen({super.key, required this.onToggleLanguage});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.appName),
        actions: [
          TextButton(
            onPressed: onToggleLanguage,
            child: Text(
              AppStrings.isArabic ? 'EN' : 'عربي',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_stories, color: AppColors.gold),
                        const SizedBox(width: 8),
                        Text(
                          AppStrings.appName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.isArabic
                          ? 'اختبار الألوان والخط والاتجاه RTL/LTR'
                          : 'Testing colors, font, and RTL/LTR direction',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                hintText: AppStrings.searchHint,
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              child: Text(AppStrings.addToCart),
            ),
          ],
        ),
      ),
    );
  }
}