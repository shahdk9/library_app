import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildWithKitabiTypography,
    );
  }

  Widget _buildWithKitabiTypography(BuildContext context) {
    return Directionality(
      textDirection: AppStrings.textDirection,

      child: Scaffold(
        backgroundColor: AppColors.background,

        // ================= HEADER =================

        appBar: AppBar(
          title: Text(
            AppStrings.notifications,

            style: TextStyle(
              color: const Color(0xFFF8EBD9),

              fontFamily: KitabiTypography.headingFamily,

              fontFamilyFallback:
                  KitabiTypography.headingFallback,

              fontSize: 22,

              fontWeight: FontWeight.w700,
            ),
          ),

          backgroundColor: AppColors.darkBurgundy,

          foregroundColor: const Color(0xFFF8EBD9),

          surfaceTintColor: Colors.transparent,

          elevation: 0,

          scrolledUnderElevation: 0,

          centerTitle: true,

          iconTheme: const IconThemeData(
            color: Color(0xFFF8EBD9),
            size: 24,
          ),
        ),

        // ================= NOTIFICATIONS =================

        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              const Icon(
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