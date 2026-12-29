
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:library_app/controllers/auth_controller.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/views/auth/auth_choice_screen.dart';

Future<void> showLogoutDialog(BuildContext context) async {
  final authController = Get.find<AuthController>();

  if (authController.isLoading.value) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Directionality(
        textDirection: AppStrings.textDirection,
        child: AlertDialog(
          backgroundColor: AppColors.surface,

          title: Text(AppStrings.logout),

          content: Text(AppStrings.confirmLogout),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(
                AppStrings.cancel,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                AppStrings.logout,
                style: const TextStyle(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  if (confirmed != true || !context.mounted) return;

  if (authController.isLoading.value) return;

  final success = await authController.logout();

  if (!context.mounted) return;

  if (success) {
    Navigator.of(context, rootNavigator: true)
        .pushAndRemoveUntil(
      MaterialPageRoute(
       builder: (_) => const AuthChoiceScreen(),
      ),
      (route) => false,
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          authController.errorMessage.value,
        ),
      ),
    );
  }
}
