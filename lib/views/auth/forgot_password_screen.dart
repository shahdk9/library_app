import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_app/views/widgets/kitabi_auth_page.dart';

import '../../controllers/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import 'reset_password_screen.dart';

import 'package:url_launcher/url_launcher.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String initialMobile;

  const ForgotPasswordScreen({super.key, this.initialMobile = ''});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _authController = Get.find<AuthController>();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _mobileController;

  @override
  void initState() {
    super.initState();

    _authController.errorMessage.value = '';

    _mobileController = TextEditingController(text: widget.initialMobile);
  }

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _openTelegram() async {
    final uri = Uri.parse('https://t.me/Kitabi_lib_bot');

    bool opened = false;

    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Telegram error: $e');
    }

    if (!mounted) return;

    if (!opened) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppStrings.telegramOpenError)));
    }
  }

  Future<void> _sendCode() async {
    if (_authController.isLoading.value) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final String mobile = _mobileController.text.trim();

    final success = await _authController.forgotPassword(mobile: mobile);

    if (!mounted) return;

    if (!success) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(AppStrings.codeSendSuccess)));

    final bool? completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ResetPasswordScreen(mobile: mobile),
      ),
    );

    if (!mounted) return;

    _authController.errorMessage.value = '';

    if (completed == true) {
      Navigator.pop(context, mobile);
    }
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
                AppStrings.forgotPassword,
                textAlign: TextAlign.center,

                style: Theme.of(context).textTheme.headlineLarge,
              ),

              const SizedBox(height: 8),

              Text(
                AppStrings.forgotPasswordSubtitle,
                textAlign: TextAlign.center,

                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),

              const SizedBox(height: 24),

              TextFormField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                textInputAction: TextInputAction.done,

                autofillHints: const [AutofillHints.telephoneNumber],

                decoration: InputDecoration(
                  labelText: AppStrings.phoneNumber,

                  prefixIcon: const Icon(Icons.phone_outlined),
                ),

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppStrings.requiredField;
                  }

                  if (!RegExp(r'^09[0-9]{8}$').hasMatch(value.trim())) {
                    return AppStrings.invalidPhoneNumber;
                  }

                  return null;
                },

                onFieldSubmitted: (_) => _sendCode(),
              ),

              const SizedBox(height: 16),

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

              Obx(
                () => ElevatedButton(
                  onPressed: _authController.isLoading.value ? null : _sendCode,

                  child: _authController.isLoading.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,

                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(AppStrings.sendCode),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                AppStrings.telegramLinkHint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.textSecondary, fontSize: 12),
              ),

              const SizedBox(height: 8),

              Obx(
                () => OutlinedButton.icon(
                  onPressed: _authController.isLoading.value
                      ? null
                      : _openTelegram,

                  icon: const Icon(Icons.telegram, size: 22),

                  label: Text(AppStrings.linkTelegram),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
