import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import '../widgets/kitabi_auth_page.dart';
import 'reset_password_screen.dart';

class VerificationCodeScreen extends StatefulWidget {
  final String mobile;

  const VerificationCodeScreen({
    super.key,
    required this.mobile,
  });

  @override
  State<VerificationCodeScreen> createState() =>
      _VerificationCodeScreenState();
}

class _VerificationCodeScreenState
    extends State<VerificationCodeScreen> {

  final _formKey = GlobalKey<FormState>();

  final _otpController = TextEditingController();

  bool _isNavigating = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _resendCode() {
    _otpController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.smsDemo),
      ),
    );
  }

  Future<void> _verifyCode() async {
    if (_isNavigating) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _isNavigating = true);

    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ResetPasswordScreen(
          mobile: widget.mobile,
          verificationCode: _otpController.text.trim(),
        ),
      ),
    );

    if (!mounted) return;

    if (completed == true) {
      Navigator.pop(context, true);
    } else {
      setState(() => _isNavigating = false);
    }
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
                AppStrings.verificationCode,

                textAlign: TextAlign.center,

                style: Theme.of(context)
                    .textTheme
                    .headlineLarge,
              ),

              const SizedBox(height: 8),

              Text(
                AppStrings.isArabic
                    ? 'أدخل رمز التحقق المكون من 6 أرقام'
                    : 'Enter the 6-digit verification code',

                textAlign: TextAlign.center,

                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(
                      color: AppColors.textSecondary,
                    ),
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

              const SizedBox(height: 26),

              Directionality(
                textDirection: TextDirection.ltr,

                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final pinWidth =
                        ((constraints.maxWidth - 25) / 6)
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

                        borderRadius:
                            BorderRadius.circular(12),

                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                    );

                    return Pinput(
                      length: 6,

                      controller: _otpController,

                      keyboardType: TextInputType.number,

                      inputFormatters: [
                        FilteringTextInputFormatter
                            .digitsOnly,
                      ],

                      defaultPinTheme: defaultTheme,

                      focusedPinTheme:
                          defaultTheme.copyWith(
                        decoration: BoxDecoration(
                          color: KitabiAuthPage.fieldColor,

                          borderRadius:
                              BorderRadius.circular(12),

                          border: Border.all(
                            color: AppColors.primary,

                            width: 2,
                          ),
                        ),
                      ),

                      separatorBuilder: (index) =>
                          const SizedBox(width: 5),

                      validator: (value) {
                        if (value == null ||
                            value.isEmpty) {
                          return AppStrings.requiredField;
                        }

                        if (!RegExp(
                          r'^[0-9]{6}$',
                        ).hasMatch(value)) {
                          return AppStrings.invalidCodeFormat;
                        }

                        return null;
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              Align(
                alignment: Alignment.center,

                child: TextButton(
                  onPressed: _resendCode,

                  child: Text(
                    AppStrings.resendCode,

                    style: const TextStyle(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              ElevatedButton(
                onPressed:
                    _isNavigating ? null : _verifyCode,

                child: Text(
                  AppStrings.isArabic
                      ? 'متابعة'
                      : 'Continue',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}