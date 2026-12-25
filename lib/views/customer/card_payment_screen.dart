import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

// Payment results returned by the backend
enum CardPaymentResult {
  success,
  declined,
  insufficientFunds,
}

// Test card information
class TestCardDetails {
  final String cardholder;
  final String cardNumber;
  final String expiry;
  final String cvv;

  const TestCardDetails({
    required this.cardholder,
    required this.cardNumber,
    required this.expiry,
    required this.cvv,
  });
}

class CardPaymentScreen extends StatefulWidget {
  final double amount;

  final Future<CardPaymentResult> Function(
    TestCardDetails details,
  )? onPay;

  const CardPaymentScreen({
    super.key,
    required this.amount,
    this.onPay,
  });

  @override
  State<CardPaymentScreen> createState() =>
      _CardPaymentScreenState();
}

class _CardPaymentScreenState
    extends State<CardPaymentScreen> {

  static const _paper = Color(0xFFF8EBD9);
  static const _gold = Color(0xFFD8B365);
  static const _fieldColor = Color(0xFFFFF8EE);

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  bool _isLoading = false;

  String tr(String arabic, String english) {
    return AppStrings.isArabic ? arabic : english;
  }

  String _normalizeDigits(String value) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';

    for (int i = 0; i < 10; i++) {
      value = value
          .replaceAll(arabic[i], '$i')
          .replaceAll(persian[i], '$i');
    }

    return value;
  }

  String get _cardNumber {
    return _normalizeDigits(_numberController.text)
        .replaceAll(' ', '');
  }

  String get _lastFour {
    final number = _cardNumber;

    if (number.length < 4) return '••••';

    return number.substring(number.length - 4);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();

    super.dispose();
  }

  // ================= PAYMENT =================

  Future<void> _submitPayment() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final handler = widget.onPay;

    // The real simulation will be connected later.
    if (handler == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'واجهة الدفع جاهزة، بانتظار ربط الباك',
              'Payment interface ready. Backend not connected.',
            ),
          ),
        ),
      );

      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await handler(
        TestCardDetails(
          cardholder: _nameController.text.trim(),
          cardNumber: _cardNumber,
          expiry: _normalizeDigits(
            _expiryController.text.trim(),
          ),
          cvv: _normalizeDigits(
            _cvvController.text.trim(),
          ),
        ),
      );

      if (!mounted) return;

      _cvvController.clear();

      setState(() => _isLoading = false);

      await _showPaymentResult(result);

      if (!mounted) return;

      if (result == CardPaymentResult.success) {
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (!mounted) return;

      _cvvController.clear();

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'تعذر الاتصال بالخادم',
              'Unable to connect to the server.',
            ),
          ),
        ),
      );
    }
  }

  // ================= SCREEN =================

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildPaymentScreen,
    );
  }

  Widget _buildPaymentScreen(BuildContext context) {
    return Directionality(
      textDirection: AppStrings.textDirection,

      child: Scaffold(
        backgroundColor: _paper,

        appBar: AppBar(
          backgroundColor: AppColors.darkBurgundy,

          foregroundColor: _paper,

          elevation: 0,

          scrolledUnderElevation: 0,

          surfaceTintColor: Colors.transparent,

          centerTitle: true,

          title: Text(
            tr('الدفع الإلكتروني', 'Card payment'),

            style: TextStyle(
              color: _paper,

              fontFamily:
                  KitabiTypography.headingFamily,

              fontFamilyFallback:
                  KitabiTypography.headingFallback,

              fontSize: 24,

              fontWeight: FontWeight.w700,
            ),
          ),

          iconTheme: const IconThemeData(
            color: _paper,
          ),

          actions: const [
            Padding(
              padding: EdgeInsets.all(14),
              child: Icon(
                Icons.credit_card_outlined,
                color: _paper,
              ),
            ),
          ],
        ),

        body: SafeArea(
          top: false,

          child: SingleChildScrollView(
            child: Form(
              key: _formKey,

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,

                children: [
                  Container(
                    padding:
                        const EdgeInsets.fromLTRB(
                      20, 12, 20, 24,
                    ),

                    decoration: const BoxDecoration(
                      color: AppColors.darkBurgundy,

                      borderRadius:
                          BorderRadius.vertical(
                        bottom: Radius.circular(27),
                      ),
                    ),

                    child: Center(
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(
                          maxWidth: 400,
                        ),

                        child: _buildVintageCard(),
                      ),
                    ),
                  ),

                  Center(
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(
                        maxWidth: 500,
                      ),

                      child: Padding(
                        padding: const EdgeInsets.all(22),

                        child: _buildPaymentForm(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= VINTAGE CARD =================

  Widget _buildVintageCard() {
    return Directionality(
      textDirection: TextDirection.ltr,

      child: Container(
        width: double.infinity,

        padding: const EdgeInsets.all(8),

        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF8F4B50),
              Color(0xFF69282B),
              Color(0xFF4C1C21),
            ],

            begin: Alignment.topLeft,

            end: Alignment.bottomRight,
          ),

          borderRadius: BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(55),

              blurRadius: 12,

              offset: const Offset(0, 5),
            ),
          ],
        ),

        child: Container(
          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),

            border: Border.all(
              color: _gold.withAlpha(180),
              width: 0.9,
            ),
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Text(
                          'Kitabi',

                          style: const TextStyle(
                            fontFamily: 'KitabiCormorant',

                            fontWeight: FontWeight.w700,

                            fontStyle: FontStyle.italic,

                            fontSize: 32,

                            color: _paper,

                            height: 1,
                          ),
                        ),

                        const SizedBox(height: 4),

                        const Text(
                          'LIBRARY CARD',

                          style: TextStyle(
                            fontFamily: 'KitabiLora',

                            color: _gold,

                            fontSize: 9,

                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    width: 48,
                    height: 48,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,

                      border: Border.all(
                        color: _gold,
                        width: 0.8,
                      ),
                    ),

                    child: const Icon(
                      Icons.auto_stories_outlined,
                      color: _gold,
                      size: 27,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              _buildChip(),

              const SizedBox(height: 15),

              FittedBox(
                fit: BoxFit.scaleDown,

                child: Text(
                  '••••  ••••  ••••  $_lastFour',

                  style: const TextStyle(
                    color: _paper,

                    fontSize: 21,

                    fontFamily: 'KitabiLora',

                    letterSpacing: 2,

                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _cardLabel(
                      'CARDHOLDER',

                      _nameController.text.trim().isEmpty
                          ? 'YOUR NAME'
                          : _nameController.text
                              .trim()
                              .toUpperCase(),
                    ),
                  ),

                  const SizedBox(width: 12),

                  _cardLabel(
                    'VALID THRU',

                    _expiryController.text.isEmpty
                        ? 'MM/YY'
                        : _expiryController.text,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardLabel(String title, String value) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Text(
          title,

          style: const TextStyle(
            fontFamily: 'KitabiLora',

            color: _gold,

            fontSize: 9,

            letterSpacing: 0.8,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          value,

          maxLines: 1,

          overflow: TextOverflow.ellipsis,

          style: const TextStyle(
            fontFamily: 'KitabiLora',

            fontFamilyFallback: [
              'KitabiPlexArabic',
            ],

            color: _paper,

            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildChip() {
    return Container(
      width: 38,

      height: 30,

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF0D49B),
            Color(0xFFC5A064),
          ],
        ),

        borderRadius: BorderRadius.circular(6),
      ),

      child: const CustomPaint(
        painter: _CardChipPainter(),
      ),
    );
  }

  // ================= PAYMENT FORM =================

  Widget _buildPaymentForm() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.stretch,

      children: [
        Text(
          tr('معلومات الدفع', 'Payment details'),

          style: TextStyle(
            fontFamily:
                KitabiTypography.headingFamily,

            fontFamilyFallback:
                KitabiTypography.headingFallback,

            color: AppColors.darkBurgundy,

            fontSize: 26,

            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 18),

        _buildField(
          label: tr(
            'اسم صاحب البطاقة',
            'Cardholder name',
          ),

          hint: tr(
            'الاسم على البطاقة',
            'Name on card',
          ),

          controller: _nameController,

          icon: Icons.person_outline,

          validator: (value) {
            if (value == null ||
                value.trim().isEmpty) {
              return AppStrings.requiredField;
            }

            return null;
          },
        ),

        const SizedBox(height: 14),

        _buildField(
          label: tr(
            'رقم البطاقة',
            'Card number',
          ),

          hint: '0000 0000 0000 0000',

          controller: _numberController,

          icon: Icons.credit_card_outlined,

          keyboardType: TextInputType.number,

          numeric: true,

          formatters: [
            FilteringTextInputFormatter.allow(
              RegExp(r'[0-9٠-٩۰-۹ ]'),
            ),
            LengthLimitingTextInputFormatter(23),
          ],

          validator: (value) {
            if (_cardNumber.length < 13 ||
                _cardNumber.length > 19) {
              return tr(
                'رقم بطاقة غير صالح',
                'Invalid card number',
              );
            }

            return null;
          },
        ),

        const SizedBox(height: 14),

        Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            Expanded(
              child: _buildField(
                label: tr(
                  'تاريخ الانتهاء',
                  'Expiry date',
                ),

                hint: 'MM/YY',

                controller: _expiryController,

                icon: Icons.calendar_today_outlined,

                keyboardType:
                    TextInputType.datetime,

                numeric: true,

                formatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'[0-9٠-٩۰-۹/]'),
                  ),
                  LengthLimitingTextInputFormatter(5),
                ],

                validator: (value) {
                  final date = _normalizeDigits(
                    value?.trim() ?? '',
                  );

                  if (!RegExp(
                    r'^(0[1-9]|1[0-2])/\d{2}$',
                  ).hasMatch(date)) {
                    return tr(
                      'تاريخ غير صالح',
                      'Invalid date',
                    );
                  }

                  return null;
                },
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _buildField(
                label: 'CVV',

                hint: '•••',

                controller: _cvvController,

                icon: Icons.lock_outline,

                keyboardType:
                    TextInputType.number,

                numeric: true,

                obscure: true,

                formatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'[0-9٠-٩۰-۹]'),
                  ),
                  LengthLimitingTextInputFormatter(4),
                ],

                validator: (value) {
                  final cvv = _normalizeDigits(
                    value ?? '',
                  );

                  if (!RegExp(
                    r'^\d{3,4}$',
                  ).hasMatch(cvv)) {
                    return tr(
                      'رمز غير صالح',
                      'Invalid code',
                    );
                  }

                  return null;
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        const Divider(
          color: AppColors.border,
        ),

        const SizedBox(height: 12),

        Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceBetween,

          children: [
            Text(
              tr(
                'المبلغ المطلوب',
                'Total to pay',
              ),

              style: const TextStyle(
                fontSize: 16,

                fontWeight: FontWeight.w600,

                color: AppColors.darkBurgundy,
              ),
            ),

            Text(
              widget.amount.toStringAsFixed(2),

              style: const TextStyle(
                fontSize: 27,

                fontWeight: FontWeight.bold,

                color: AppColors.darkBurgundy,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        SizedBox(
          height: 54,

          child: ElevatedButton(
            onPressed: _isLoading
                ? null
                : _submitPayment,

            style: ElevatedButton.styleFrom(
              backgroundColor:
                  const Color(0xFF69282B),

              foregroundColor: _paper,

              shape: const StadiumBorder(),

              elevation: 3,
            ),

            child: _isLoading
                ? const SizedBox(
                    width: 23,
                    height: 23,

                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _paper,
                    ),
                  )
                : Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,

                    children: [
                      const Icon(
                        Icons.credit_card_outlined,

                        size: 21,
                      ),

                      const SizedBox(width: 9),

                      Text(
                        tr(
                          'ادفع الآن',
                          'Pay now',
                        ),
                      ),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: 12),

        Text(
          tr(
            'محاكاة للدفع — استخدم بيانات الاختبار فقط',
            'Payment simulation — test cards only',
          ),

          textAlign: TextAlign.center,

          style: const TextStyle(
            color: AppColors.textSecondary,

            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ================= INPUT FIELD =================

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    required String? Function(String?) validator,

    TextInputType keyboardType =
        TextInputType.text,

    List<TextInputFormatter>? formatters,

    bool numeric = false,
    bool obscure = false,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),

      borderSide: const BorderSide(
        color: Color(0xFFE0CFB8),
      ),
    );

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Text(
          label,

          style: const TextStyle(
            color: AppColors.darkBurgundy,

            fontSize: 13,

            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 7),

        TextFormField(
          controller: controller,

          enabled: !_isLoading,

          keyboardType: keyboardType,

          obscureText: obscure,

          autocorrect: false,

          enableSuggestions: false,

          inputFormatters: formatters,

          textDirection: numeric
              ? TextDirection.ltr
              : AppStrings.textDirection,

          validator: validator,

          onChanged: (_) => setState(() {}),

          decoration: InputDecoration(
            hintText: hint,

            filled: true,

            fillColor: _fieldColor,

            prefixIcon: Icon(
              icon,

              color: const Color(0xFFA35C60),

              size: 20,
            ),

            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),

            border: border,

            enabledBorder: border,

            focusedBorder: border.copyWith(
              borderSide: const BorderSide(
                color: Color(0xFFA35C60),
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ================= PAYMENT RESULT =================

  Future<void> _showPaymentResult(
    CardPaymentResult result,
  ) async {

    final success =
        result == CardPaymentResult.success;

    final insufficient =
        result == CardPaymentResult.insufficientFunds;

    final title = success
        ? tr(
            'تم الدفع بنجاح',
            'Payment successful',
          )
        : insufficient
            ? tr(
                'الرصيد غير كافٍ',
                'Insufficient funds',
              )
            : tr(
                'تم رفض الدفع',
                'Payment declined',
              );

    final description = success
        ? tr(
            'تمت عملية الدفع التجريبية بنجاح.',
            'Your test payment was successful.',
          )
        : insufficient
            ? tr(
                'الرصيد المتاح لا يكفي لإتمام الدفع.',
                'The available balance is insufficient.',
              )
            : tr(
                'يرجى التحقق من البطاقة والمحاولة مجدداً.',
                'Check your card and try again.',
              );

    await showDialog<void>(
      context: context,

      barrierDismissible: !success,

      builder: (dialogContext) {
        return Directionality(
          textDirection: AppStrings.textDirection,

          child: AlertDialog(
            backgroundColor: _paper,

            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(22),
            ),

            content: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                if (success)
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0.7,
                      end: 1,
                    ),

                    duration: const Duration(
                      milliseconds: 350,
                    ),

                    curve: Curves.easeOutBack,

                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,

                        child: child,
                      );
                    },

                    child: Transform.rotate(
                      angle: -0.10,

                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 12,
                        ),

                        decoration: BoxDecoration(
                          color:
                              const Color(0xFFEEDAB0),

                          border: Border.all(
                            color:
                                const Color(0xFFA47A32),

                            width: 2,
                          ),

                          borderRadius:
                              BorderRadius.circular(6),
                        ),

                        child: Text(
                          tr('مدفوع', 'PAID'),

                          style: const TextStyle(
                            fontSize: 25,

                            color: Color(0xFF936D2D),

                            fontWeight: FontWeight.bold,

                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const Icon(
                    Icons.error_outline,

                    color: AppColors.primary,

                    size: 62,
                  ),

                const SizedBox(height: 20),

                Text(
                  title,

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: AppColors.darkBurgundy,

                    fontFamily:
                        KitabiTypography.headingFamily,

                    fontFamilyFallback:
                        KitabiTypography.headingFallback,

                    fontSize: 23,

                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  description,

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },

                    child: Text(
                      success
                          ? tr('متابعة', 'Continue')
                          : tr(
                              'حاول مجدداً',
                              'Try again',
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ================= CHIP DRAWING =================

class _CardChipPainter extends CustomPainter {
  const _CardChipPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF927143)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.32, 0)
      ..lineTo(w * 0.32, h * 0.30)
      ..lineTo(w * 0.68, h * 0.30)
      ..lineTo(w * 0.68, 0)

      ..moveTo(w * 0.32, h)
      ..lineTo(w * 0.32, h * 0.70)
      ..lineTo(w * 0.68, h * 0.70)
      ..lineTo(w * 0.68, h)

      ..moveTo(0, h * 0.50)
      ..lineTo(w, h * 0.50)

      ..moveTo(w * 0.50, h * 0.30)
      ..lineTo(w * 0.50, h * 0.70);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(
    covariant _CardChipPainter oldDelegate,
  ) => false;
}