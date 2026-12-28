import 'package:flutter/material.dart';

import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/core/theme/kitabi_typography.dart';

class KitabiAuthPage extends StatelessWidget {
  const KitabiAuthPage({
    super.key,
    required this.content,
    this.subtitle,
    this.showBackButton = true,
  });

  final Widget content;
  final String? subtitle;
  final bool showBackButton;

  static const fieldColor = Color(0xFFFFF8EE);
  static const _softBorder = Color(0xFFE6D5C4);

  // ================= INPUT BORDER =================

  OutlineInputBorder _border(
    Color color, [
    double width = 0.8,
  ]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: color,
        width: width,
      ),
    );
  }

  // ================= AUTH THEME =================

  ThemeData _authTheme(ThemeData base) {
    final oldButton = base.elevatedButtonTheme.style;

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,

      inputDecorationTheme:
          base.inputDecorationTheme.copyWith(

        filled: true,

        fillColor: fieldColor,

        prefixIconColor: AppColors.textSecondary,

        suffixIconColor: AppColors.textSecondary,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),

        prefixIconConstraints: const BoxConstraints(
          minHeight: 48,
          minWidth: 46,
        ),

        border: _border(_softBorder),

        enabledBorder: _border(_softBorder),

        focusedBorder: _border(
          AppColors.primary,
          1.4,
        ),

        errorBorder: _border(
          AppColors.statusUnpaid,
        ),

        focusedErrorBorder: _border(
          AppColors.statusUnpaid,
          1.4,
        ),
      ),

      // ================= BUTTONS =================

      elevatedButtonTheme: ElevatedButtonThemeData(

        style: (
          oldButton ?? const ButtonStyle()
        ).copyWith(

          backgroundColor:
              const WidgetStatePropertyAll(
                AppColors.primary,
              ),

          foregroundColor:
              const WidgetStatePropertyAll(
                AppColors.textOnDark,
              ),

          minimumSize:
              const WidgetStatePropertyAll(
                Size(0, 52),
              ),

          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
          ),

          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(28),
            ),
          ),

          elevation:
              const WidgetStatePropertyAll(0.0),
        ),
      ),

      textButtonTheme: TextButtonThemeData(

        style: (
          base.textButtonTheme.style ??
          const ButtonStyle()
        ).copyWith(

          foregroundColor:
              const WidgetStatePropertyAll(
                AppColors.primary,
              ),

          minimumSize:
              const WidgetStatePropertyAll(
                Size(0, 44),
              ),

          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: 7,
              vertical: 8,
            ),
          ),
        ),
      ),
    );
  }

  // ================= PAGE =================

  @override
  Widget build(BuildContext context) {

    return Theme(
      data: _authTheme(Theme.of(context)),

      child: Directionality(

        textDirection: AppStrings.textDirection,

        child: Scaffold(

          backgroundColor: AppColors.background,

          body: SafeArea(

            child: Column(

              children: [

                // ================= BACK BUTTON =================

                Align(
                  alignment: AlignmentDirectional.centerStart,

                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                    ),

                    child: showBackButton

                        ? const BackButton(
                            color: AppColors.primary,
                          )

                        : const SizedBox(height: 48),
                  ),
                ),

                // ================= CENTERED CONTENT =================

                Expanded(

                  child: LayoutBuilder(

                    builder: (context, constraints) {

                      return SingleChildScrollView(

                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior
                                .onDrag,

                        padding: const EdgeInsets.fromLTRB(
                          24,
                          12,
                          24,
                          28,
                        ),

                        child: ConstrainedBox(

                          constraints: BoxConstraints(

                            minHeight:
                                (constraints.maxHeight - 40)
                                    .clamp(
                                      0.0,
                                      double.infinity,
                                    )
                                    .toDouble(),
                          ),

                          child: Center(

                            child: ConstrainedBox(

                              constraints: const BoxConstraints(
                                maxWidth: 460,
                              ),

                              child: Column(

                                mainAxisSize:
                                    MainAxisSize.min,

                                crossAxisAlignment:
                                    CrossAxisAlignment.stretch,

                                children: [

                                  // ================= APP NAME =================

                                  Text(
                                    AppStrings.appName,

                                    textAlign:
                                        TextAlign.center,

                                    style: TextStyle(

                                      fontFamily:
                                          KitabiTypography
                                              .headingFamily,

                                      fontFamilyFallback:
                                          KitabiTypography
                                              .headingFallback,

                                      fontSize: 34,

                                      fontWeight:
                                          FontWeight.w700,

                                      color:
                                          AppColors.primary,

                                      letterSpacing:
                                          AppStrings.isArabic
                                              ? 0
                                              : 1.5,
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  // ================= SOFT BOOKS =================

                                  const Center(

                                    child: SizedBox(

                                      width: 155,

                                      height: 85,

                                      child: CustomPaint(
                                        painter:
                                            _SoftBooksPainter(),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  // ================= SUBTITLE =================

                                  if (subtitle != null) ...[

                                    Text(
                                      subtitle!,

                                      textAlign:
                                          TextAlign.center,

                                      style: TextStyle(

                                        fontFamily:
                                            KitabiTypography
                                                .bodyFamily,

                                        fontSize: 13,

                                        color:
                                            AppColors
                                                .textSecondary,
                                      ),
                                    ),

                                    const SizedBox(height: 12),
                                  ],

                                  // ================= FORM =================

                                  content,

                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ================= SOFT BOOKS PAINTER =================

class _SoftBooksPainter extends CustomPainter {

  const _SoftBooksPainter();

  @override
  void paint(Canvas canvas, Size size) {

    canvas.save();

    canvas.scale(
      size.width / 150,
      size.height / 85,
    );

    // ================= SOFT SHADOW =================

    canvas.drawOval(

      const Rect.fromLTWH(
        13,
        73,
        124,
        9,
      ),

      Paint()
        ..color = const Color(0x18AC8D75)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          4,
        ),
    );

    // ================= DUSTY PINK BOOK =================

    drawBook(
      canvas,
      const Rect.fromLTWH(
        22,
        25,
        21,
        51,
      ),
      const Color(0xFFAD7479),
    );

    // ================= SAGE GREEN BOOK =================

    drawBook(
      canvas,
      const Rect.fromLTWH(
        47,
        11,
        23,
        65,
      ),
      const Color(0xFF9BA78F),
    );

    // ================= BURGUNDY BOOK =================

    canvas.save();

    canvas.translate(94, 76);

    canvas.rotate(0.17);

    canvas.translate(-94, -76);

    drawBook(
      canvas,
      const Rect.fromLTWH(
        74,
        17,
        20,
        59,
      ),
      const Color(0xFF995659),
    );

    canvas.restore();

    // ================= BEIGE BOOK =================

    drawBook(
      canvas,
      const Rect.fromLTWH(
        103,
        38,
        24,
        38,
      ),
      const Color(0xFFD4B68C),
    );

    // ================= WOODEN SHELF =================

    canvas.drawRRect(

      RRect.fromRectAndRadius(
        const Rect.fromLTWH(
          16,
          76,
          119,
          4,
        ),

        const Radius.circular(2),
      ),

      Paint()
        ..color = const Color(0xFFB99A7B),
    );

    canvas.restore();
  }

  // ================= DRAW BOOK =================

  void drawBook(
    Canvas canvas,
    Rect rect,
    Color color,
  ) {

    final book = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(3),
    );

    // ================= COVER =================

    canvas.drawRRect(

      book,

      Paint()
        ..shader = LinearGradient(

          colors: [

            Color.lerp(
              color,
              Colors.white,
              0.14,
            )!,

            color,
          ],

        ).createShader(rect),
    );

    // ================= SPINE =================

    canvas.drawRect(

      Rect.fromLTWH(
        rect.left + 2,
        rect.top + 3,
        1,
        rect.height - 6,
      ),

      Paint()
        ..color = const Color(0x44FFFFFF),
    );

    // ================= GOLD DETAILS =================

    for (final y in [

      rect.top + 8,

      rect.top + 12,

      rect.bottom - 8,
    ]) {

      canvas.drawRect(

        Rect.fromLTWH(
          rect.left + 4,
          y,
          rect.width - 8,
          1.1,
        ),

        Paint()
          ..color = const Color(0xBBF0D6AC),
      );
    }

    // ================= BOOK DECORATION =================

    canvas.drawRRect(

      RRect.fromRectAndRadius(

        Rect.fromLTWH(
          rect.left + 7,
          rect.top + rect.height * 0.37,
          rect.width - 14,
          13,
        ),

        const Radius.circular(2),
      ),

      Paint()
        ..color = const Color(0x66F0D6AC)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(
    covariant _SoftBooksPainter oldDelegate,
  ) => false;
}