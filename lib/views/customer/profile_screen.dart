import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback onOrdersPressed;
  final VoidCallback onFavoritesPressed;
  final VoidCallback onLanguagePressed;

  const ProfileScreen({
    super.key,
    required this.onOrdersPressed,
    required this.onFavoritesPressed,
    required this.onLanguagePressed,
  });

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildWithKitabiTypography,
    );
  }

  Widget _buildWithKitabiTypography(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ================= HEADER =================

      appBar: AppBar(
        title: Text(
          AppStrings.profile,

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

        automaticallyImplyLeading: false,

        iconTheme: const IconThemeData(
          color: Color(0xFFF8EBD9),
          size: 24,
        ),
      ),

      // ================= PROFILE CONTENT =================

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          Container(
            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(
              color: AppColors.primary,

              borderRadius:
                  BorderRadius.circular(20),
            ),

            child: Column(
              children: [
                const CircleAvatar(
                  radius: 42,

                  backgroundColor: AppColors.surface,

                  child: Icon(
                    Icons.person,

                    size: 48,

                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 14),

                Text(
                  AppStrings.profile,

                  style: const TextStyle(
                    color: AppColors.textOnDark,

                    fontSize: 20,

                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  AppStrings.isArabic
                      ? 'مرحباً بك في تطبيق كتابي'
                      : 'Welcome to Kitabi',

                  style: const TextStyle(
                    color: AppColors.textOnDark,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // ================= PERSONAL INFORMATION =================

          Text(
            AppStrings.personalInformation,

            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _buildMenuItem(
            icon: Icons.receipt_long_outlined,
            title: AppStrings.myOrders,
            onTap: onOrdersPressed,
          ),

          _buildMenuItem(
            icon: Icons.favorite_border,
            title: AppStrings.favorites,
            onTap: onFavoritesPressed,
          ),

          const SizedBox(height: 24),

          // ================= SETTINGS =================

          Text(
            AppStrings.settings,

            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _buildMenuItem(
            icon: Icons.language,

            title: AppStrings.language,

            trailing: AppStrings.currentLangLabel,

            onTap: onLanguagePressed,
          ),

          const SizedBox(height: 20),

          _buildMenuItem(
            icon: Icons.logout,

            title: AppStrings.logout,

            onTap: () {
              _showLogoutDialog(context);
            },
          ),
        ],
      ),
    );
  }

  // ================= MENU ITEM =================

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      decoration: BoxDecoration(
        color: AppColors.surface,

        borderRadius: BorderRadius.circular(14),

        border: Border.all(
          color: AppColors.border,
        ),
      ),

      child: ListTile(
        leading: Icon(
          icon,
          color: AppColors.primary,
        ),

        title: Text(
          title,

          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,

          children: [
            if (trailing != null)
              Text(
                trailing,

                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),

            const SizedBox(width: 8),

            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),

        onTap: onTap,
      ),
    );
  }

  // ================= LOGOUT DIALOG =================

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,

          title: Text(
            AppStrings.isArabic
                ? 'تسجيل الخروج'
                : 'Log Out',
          ),

          content: Text(
            AppStrings.isArabic
                ? 'هل أنت متأكد أنك تريد تسجيل الخروج؟'
                : 'Are you sure you want to log out?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: Text(
                AppStrings.isArabic
                    ? 'إلغاء'
                    : 'Cancel',

                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppStrings.isArabic
                          ? 'سيتم تفعيل تسجيل الخروج بعد ربط الحسابات'
                          : 'Logout will be enabled after account integration',
                    ),
                  ),
                );
              },

              child: Text(
                AppStrings.logout,

                style: const TextStyle(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}