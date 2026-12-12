import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: AppStrings.textDirection,
      child: Scaffold(
       appBar: AppBar(
       title: Text(AppStrings.notifications),
       backgroundColor: AppColors.primary,
       foregroundColor: const Color(0xFFFFD54F),
       iconTheme: const IconThemeData(
    color: Color(0xFFFFD54F),
    size: 28,
  ),
),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.notifications_none,
                size: 80,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.isArabic
                    ? 'لا توجد إشعارات حالياً'
                    : 'No notifications yet',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}