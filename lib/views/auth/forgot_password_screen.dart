import 'package:flutter/material.dart';
import 'package:library_app/views/widgets/kitabi_auth_page.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import 'verification_code_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String initialMobile;

  const ForgotPasswordScreen({
    super.key,
    this.initialMobile = '',
  });

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {

  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  late final TextEditingController _mobileController;

  @override
  void initState() {
    super.initState();

    _mobileController = TextEditingController(
      text: widget.initialMobile,
    );
  }

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final String mobile =
        _mobileController.text.trim();

    final bool? completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => VerificationCodeScreen(
          mobile: mobile,
        ),
      ),
    );

    if (!mounted) return;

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
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        AppStrings.forgotPassword,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineLarge,
                      ),

                      const SizedBox(height: 8),

                      Text(
                        AppStrings.forgotPasswordSubtitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),

                      const SizedBox(height: 24),

                      TextFormField(
                        controller: _mobileController,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [
                          AutofillHints.telephoneNumber,
                        ],
                        decoration: InputDecoration(
                          labelText: AppStrings.phoneNumber,
                          prefixIcon: const Icon(
                            Icons.phone_outlined,
                          ),
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return AppStrings.requiredField;
                          }

                          if (!RegExp(
                            r'^\+?[0-9]{7,15}$',
                          ).hasMatch(value.trim())) {
                            return AppStrings.invalidPhoneNumber;
                          }

                          return null;
                        },
                        onFieldSubmitted: (_) => _sendCode(),
                      ),

                      const SizedBox(height: 20),

                      ElevatedButton(
                        onPressed: _sendCode,
                        child: Text(AppStrings.sendCode),
                      ),
                    ],
                  ),
                ),
      ),
    );
  }
}
