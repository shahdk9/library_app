import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';

import '../../controllers/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import '../widgets/kitabi_auth_page.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String mobile;

  const ResetPasswordScreen({super.key, required this.mobile});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _authController = Get.find<AuthController>();

  final _formKey = GlobalKey<FormState>();

  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _authController.errorMessage.value = '';
  }

  @override
  void dispose() {
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  Future<void> _resendCode() async {
    if (_authController.isLoading.value) return;

    FocusScope.of(context).unfocus();

    final success = await _authController.forgotPassword(mobile: widget.mobile);

    if (!mounted) return;

    if (success) {
      _otpController.clear();

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppStrings.codeSendSuccess)));
    }
  }

  Future<void> _resetPassword() async {
    if (_authController.isLoading.value) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final success = await _authController.resetPassword(
      mobile: widget.mobile,
      code: _otpController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(builder: _buildWithKitabiTypography);
  }

  Widget _buildWithKitabiTypography(BuildContext context) {
    return Directionality(
      textDirection: AppStrings.textDirection,

      child: KitabiAuthPage(
        showBackButton: true,

        content: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              Text(
                AppStrings.resetPassword,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),

              const SizedBox(height: 8),

              Text(
                AppStrings.resetPasswordSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),

              const SizedBox(height: 8),

              Text(
                widget.mobile,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // OTP
              Directionality(
                textDirection: TextDirection.ltr,

                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final pinWidth = ((constraints.maxWidth - 25) / 6)
                        .clamp(1.0, 44.0)
                        .toDouble();

                    final defaultTheme = PinTheme(
                      width: pinWidth,
                      height: 50,

                      textStyle: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),

                      decoration: BoxDecoration(
                        color: KitabiAuthPage.fieldColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                    );

                    return Pinput(
                      length: 6,
                      controller: _otpController,
                      keyboardType: TextInputType.number,

                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],

                      defaultPinTheme: defaultTheme,

                      focusedPinTheme: defaultTheme.copyWith(
                        decoration: BoxDecoration(
                          color: KitabiAuthPage.fieldColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                      ),

                      separatorBuilder: (index) => const SizedBox(width: 5),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppStrings.requiredField;
                        }

                        if (!RegExp(r'^[0-9]{6}$').hasMatch(value)) {
                          return AppStrings.invalidCodeFormat;
                        }

                        return null;
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Resend code
              Align(
                alignment: Alignment.center,

                child: Obx(
                  () => TextButton(
                    onPressed: _authController.isLoading.value
                        ? null
                        : _resendCode,

                    child: Text(AppStrings.resendCode),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // New password
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.next,

                autofillHints: const [AutofillHints.newPassword],

                decoration: InputDecoration(
                  labelText: AppStrings.newPassword,

                  prefixIcon: const Icon(Icons.lock_outline),

                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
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
                  if (value == null || value.isEmpty) {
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
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                textInputAction: TextInputAction.done,

                decoration: InputDecoration(
                  labelText: AppStrings.confirmNewPassword,

                  prefixIcon: const Icon(Icons.lock_outline),

                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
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
                  if (value == null || value.isEmpty) {
                    return AppStrings.requiredField;
                  }

                  if (value != _passwordController.text) {
                    return AppStrings.passwordsDoNotMatch;
                  }

                  return null;
                },

                onFieldSubmitted: (_) => _resetPassword(),
              ),

              const SizedBox(height: 16),

              // API errors
              Obx(() {
                final error = _authController.errorMessage.value;

                if (error.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),

                  child: Text(
                    error,
                    textAlign: TextAlign.center,

                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                );
              }),

              // Confirm button
              Obx(
                () => ElevatedButton(
                  onPressed: _authController.isLoading.value
                      ? null
                      : _resetPassword,

                  child: _authController.isLoading.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(AppStrings.confirm),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
