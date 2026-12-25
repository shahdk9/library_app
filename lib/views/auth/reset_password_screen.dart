import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import '../widgets/kitabi_auth_page.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String mobile;
  final String verificationCode;

  const ResetPasswordScreen({
    super.key,
    required this.mobile,
    required this.verificationCode,
  });

  @override
  State<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState
    extends State<ResetPasswordScreen> {

  final _formKey = GlobalKey<FormState>();

  final _passwordController =
      TextEditingController();

  final _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;

  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _passwordController.dispose();

    _confirmPasswordController.dispose();

    super.dispose();
  }

  void _resetPassword() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildWithKitabiTypography,
    );
  }

  Widget _buildWithKitabiTypography(BuildContext context) {
    return Directionality(
      textDirection: AppStrings.textDirection,

      child: KitabiAuthPage(
        showBackButton: true,

        content: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,

            children: [
              Text(
                AppStrings.resetPassword,

                textAlign: TextAlign.center,

                style: Theme.of(context)
                    .textTheme
                    .headlineLarge,
              ),

              const SizedBox(height: 8),

              Text(
                AppStrings.isArabic
                    ? 'أدخل كلمة المرور الجديدة وأكدها'
                    : 'Enter and confirm your new password',

                textAlign: TextAlign.center,

                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),

              const SizedBox(height: 26),

              // New password

              TextFormField(
                controller: _passwordController,

                obscureText: _obscurePassword,

                textInputAction:
                    TextInputAction.next,

                autofillHints: const [
                  AutofillHints.newPassword,
                ],

                decoration: InputDecoration(
                  labelText: AppStrings.newPassword,

                  prefixIcon: const Icon(
                    Icons.lock_outline,
                  ),

                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword =
                            !_obscurePassword;
                      });
                    },

                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),

                validator: (value) {
                  if (value == null ||
                      value.isEmpty) {
                    return AppStrings.requiredField;
                  }

                  if (value.length < 8) {
                    return AppStrings.shortPassword;
                  }

                  return null;
                },
              ),

              const SizedBox(height: 14),

              // Confirm new password

              TextFormField(
                controller:
                    _confirmPasswordController,

                obscureText:
                    _obscureConfirmPassword,

                textInputAction:
                    TextInputAction.done,

                decoration: InputDecoration(
                  labelText:
                      AppStrings.confirmNewPassword,

                  prefixIcon: const Icon(
                    Icons.lock_outline,
                  ),

                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword =
                            !_obscureConfirmPassword;
                      });
                    },

                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),

                validator: (value) {
                  if (value == null ||
                      value.isEmpty) {
                    return AppStrings.requiredField;
                  }

                  if (value !=
                      _passwordController.text) {
                    return AppStrings.passwordsDoNotMatch;
                  }

                  return null;
                },

                onFieldSubmitted: (_) =>
                    _resetPassword(),
              ),

              const SizedBox(height: 22),

              ElevatedButton(
                onPressed: _resetPassword,

                child: Text(AppStrings.confirm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}