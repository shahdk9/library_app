import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import 'package:library_app/views/widgets/logout_dialog.dart';
import 'package:get/get.dart';
import 'package:library_app/controllers/auth_controller.dart';

import '../widgets/points_balance_card.dart';
import 'points_screen.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback onOrdersPressed;
  final VoidCallback? onShelfPressed;
  final VoidCallback onFavoritesPressed;
  final VoidCallback onLanguagePressed;

  const ProfileScreen({
    super.key,
    required this.onOrdersPressed,
    this.onShelfPressed,
    required this.onFavoritesPressed,
    required this.onLanguagePressed,
  });

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(builder: _buildWithKitabiTypography);
  }

  Widget _buildWithKitabiTypography(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.background,

      // ================= HEADER =================
      appBar: AppBar(
        title: Text(
          AppStrings.profile,
          style: TextStyle(
            color: const Color(0xFFF8EBD9),
            fontFamily: KitabiTypography.headingFamily,
            fontFamilyFallback: KitabiTypography.headingFallback,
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
        iconTheme: const IconThemeData(color: Color(0xFFF8EBD9), size: 24),
      ),

      // ================= PROFILE CONTENT =================
      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),

            child: Column(
              children: [
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.surface,
                  child: Icon(Icons.person, size: 48, color: AppColors.primary),
                ),

                const SizedBox(height: 14),
                Obx(() {
                  final user = authController.currentUser.value;

                  return Column(
                    children: [
                      Text(
                        user?.fullName ?? AppStrings.profile,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textOnDark,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        user?.mobile ?? '',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          color: AppColors.textOnDark,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 8),

                      if (user != null)
                        Text(
                          user.isAdmin
                              ? (AppStrings.isArabic ? 'مدير المكتبة' : 'Admin')
                              : (AppStrings.isArabic ? 'مستعير' : 'Borrower'),
                          style: const TextStyle(
                            color: AppColors.textOnDark,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Obx(() {
            final user = authController.currentUser.value;

            if (user == null || user.isAdmin) {
              return const SizedBox.shrink();
            }

            return PointsBalanceCard(
              pointsBalance: user.pointsBalance,

              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PointsScreen()),
                );

                try {
                  await authController.refreshUser();
                } catch (error) {
                  debugPrint('Points refresh error: $error');
                }
              },
            );
          }),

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
          Obx(() {
            final user = authController.currentUser.value;

            return Column(
              children: [
                _buildInfoItem(
                  icon: Icons.person_outline,
                  title: AppStrings.isArabic ? 'الاسم الكامل' : 'Full Name',
                  value: user?.fullName ?? '',
                ),

                _buildInfoItem(
                  icon: Icons.phone_outlined,
                  title: AppStrings.isArabic ? 'رقم الموبايل' : 'Phone Number',
                  value: user?.mobile ?? '',
                  isPhone: true,
                ),
              ],
            );
          }),

          _buildMenuItem(
            icon: Icons.receipt_long_outlined,
            title: AppStrings.myOrders,
            onTap: onOrdersPressed,
          ),
          if (onShelfPressed != null)
  _buildMenuItem(
    icon: Icons.menu_book_rounded,
    title: AppStrings.isArabic
        ? 'على رفّك'
        : 'On Your Shelf',
    onTap: onShelfPressed!,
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
              showLogoutDialog(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String value,
    bool isPhone = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),

      child: Material(
        color: Colors.transparent,
        child: ListTile(
          leading: Icon(icon, color: AppColors.primary),

          title: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),

          subtitle: Text(
            value,
            textDirection: isPhone ? TextDirection.ltr : null,
            textAlign: TextAlign.start,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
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
        border: Border.all(color: AppColors.border),
      ),

      child: Material(
        color: Colors.transparent,
        child: ListTile(
          leading: Icon(icon, color: AppColors.primary),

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
                  style: const TextStyle(color: AppColors.textSecondary),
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
      ),
    );
  }
}
