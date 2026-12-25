import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:library_app/views/widgets/kitabi_auth_page.dart';
import 'package:pinput/pinput.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String mobile;

  const ResetPasswordScreen({super.key, required this.mobile});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _otpController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _resendCode() {
    _otpController.clear();

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(AppStrings.smsDemo)));
  }

  void _resetPassword() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) =>
      KitabiTypography(builder: _buildWithKitabiTypography);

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

                      const SizedBox(height: 5),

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

                      const SizedBox(height: 16),

                      Text(
                        AppStrings.verificationCode,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: 
                            Pinput(
                            length: 6,
                            controller: _otpController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          
                            defaultPinTheme: PinTheme(
                              width: ((MediaQuery.sizeOf(context).width - 72) / 6)
                                  .clamp(28.0, 44.0).toDouble(),
                              height: 48,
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
                            ),
                          
                            focusedPinTheme: PinTheme(
                              width: ((MediaQuery.sizeOf(context).width - 72) / 6)
                                  .clamp(28.0, 44.0).toDouble(),
                              height: 48,
                              textStyle: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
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
                          ),
                      ),

                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: _resendCode,
                          child: Text(
                            AppStrings.resendCode,
                            style: const TextStyle(color: AppColors.primary),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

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

                      const SizedBox(height: 12),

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

                      const SizedBox(height: 18),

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
