import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:library_app/core/theme/app_colors.dart';

/// Shared visual shell for the four authentication screens, intentionally
/// separate from WelcomeScreen and from the existing global AppTheme.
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

  OutlineInputBorder _border(Color color, [double width = 0.8]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  ThemeData _authTheme(ThemeData base) {
    final oldButton = base.elevatedButtonTheme.style;
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: fieldColor,
        prefixIconColor: AppColors.textSecondary,
        suffixIconColor: AppColors.textSecondary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        prefixIconConstraints: const BoxConstraints(
          minHeight: 48,
          minWidth: 46,
        ),
        border: _border(_softBorder),
        enabledBorder: _border(_softBorder),
        focusedBorder: _border(AppColors.primary, 1.4),
        errorBorder: _border(AppColors.statusUnpaid),
        focusedErrorBorder: _border(AppColors.statusUnpaid, 1.4),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: (oldButton ?? const ButtonStyle()).copyWith(
          minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          ),
          elevation: const WidgetStatePropertyAll(2.5),
          shadowColor: const WidgetStatePropertyAll(Color(0x446B2629)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: (base.textButtonTheme.style ?? const ButtonStyle()).copyWith(
          minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 7, vertical: 8),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // When the keyboard opens, the form can scroll naturally; the decoration
    // remains below the form instead of covering fields or buttons.
    return Theme(
      data: _authTheme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          top: false,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _AuthBookHeader(
                          subtitle: subtitle,
                          showBackButton: showBackButton,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 4, 24, 14),
                          child: content,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: ExcludeSemantics(
                      child: SizedBox(
                        width: 68,
                        height: 54,
                        child: CustomPaint(painter: _BookWatermarkPainter()),
                      ),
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

class _AuthBookHeader extends StatelessWidget {
  const _AuthBookHeader({
    required this.subtitle,
    required this.showBackButton,
  });

  final String? subtitle;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final extra = subtitle == null ? 0.0 : 24.0;
    final headerHeight = topInset + 150 + extra;

    return SizedBox(
      height: headerHeight,
      child: Stack(
        children: [
          const Positioned.fill(
            child: ExcludeSemantics(
              child: CustomPaint(painter: _CornerWavesPainter()),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: topInset + 20, bottom: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const ExcludeSemantics(
                    child: SizedBox(
                      width: 172,
                      height: 116,
                      child: CustomPaint(painter: _BookSpinesPainter()),
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(66, 0, 66, 0),
                      child: Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (showBackButton)
            PositionedDirectional(
              top: topInset + 5,
              start: 5,
              child: const BackButton(color: AppColors.textOnDark),
            ),
        ],
      ),
    );
  }
}

/// Asymmetric soft burgundy curves plotted directly on the cream background.
class _CornerWavesPainter extends CustomPainter {
  const _CornerWavesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final left = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.58, 0)
      ..cubicTo(w * 0.35, h * 0.05, w * 0.31, h * 0.36,
          w * 0.19, h * 0.59)
      ..cubicTo(w * 0.10, h * 0.74, w * 0.042, h * 0.75, 0, h * 0.80)
      ..close();
    canvas.drawPath(left, Paint()..color = AppColors.primary);

    final right = Path()
      ..moveTo(w * 0.72, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.61)
      ..cubicTo(w * 0.93, h * 0.52, w * 0.90, h * 0.17, w * 0.72, 0)
      ..close();
    canvas.drawPath(right, Paint()..color = AppColors.darkBurgundy);
  }

  @override
  bool shouldRepaint(covariant _CornerWavesPainter oldDelegate) => false;
}

/// Original flat book-spine illustration using the project's warm palette.
class _BookSpinesPainter extends CustomPainter {
  const _BookSpinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 172, size.height / 116);
    canvas.save();
    canvas.translate((size.width - 172 * scale) / 2,
        (size.height - 116 * scale) / 2);
    canvas.scale(scale);

    const ground = 105.0;
    const heights = [65.0, 89.0, 101.0, 91.0, 76.0, 66.0];
    const widths = [19.0, 22.0, 24.0, 23.0, 22.0, 19.0];
    const colors = [
      Color(0xFF74343A),
      Color(0xFF8A9278),
      Color(0xFFCBAD73),
      Color(0xFF853D41),
      Color(0xFF5C3B3D),
      Color(0xFFCAB596),
    ];

    double x = 14;
    for (var i = 0; i < heights.length; i++) {
      final height = heights[i];
      final width = widths[i];
      final top = ground - height;
      final book = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, top, width, height),
        const Radius.circular(2),
      );
      canvas.drawRRect(book.shift(const Offset(2, 2)),
          Paint()..color = const Color(0x17421518));
      canvas.drawRRect(book, Paint()..color = colors[i]);
      canvas.drawRect(
        Rect.fromLTWH(x + 2, top + 1, 2, height - 2),
        Paint()..color = const Color(0x2FFFFFFF),
      );
      canvas.drawRect(
        Rect.fromLTWH(x + 1, top + 5, width - 2, 3),
        Paint()..color = const Color(0xFFD8B365),
      );
      canvas.drawRect(
        Rect.fromLTWH(x + 1, ground - 10, width - 2, 1),
        Paint()..color = const Color(0x66F8EBD9),
      );
      x += width + 3;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BookSpinesPainter oldDelegate) => false;
}

class _BookWatermarkPainter extends CustomPainter {
  const _BookWatermarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = AppColors.primary.withAlpha(34);
    final left = Path()
      ..moveTo(w * .47, h * .91)
      ..quadraticBezierTo(w * .29, h * .75, w * .09, h * .78)
      ..lineTo(w * .09, h * .35)
      ..quadraticBezierTo(w * .29, h * .33, w * .47, h * .47)
      ..close();
    final right = Path()
      ..moveTo(w * .53, h * .91)
      ..quadraticBezierTo(w * .71, h * .75, w * .91, h * .78)
      ..lineTo(w * .91, h * .35)
      ..quadraticBezierTo(w * .71, h * .33, w * .53, h * .47)
      ..close();
    canvas.drawPath(left, paint);
    canvas.drawPath(right, paint);
    for (final (cx, cy, r) in [(0.34, 0.18, 0.065), (0.50, 0.09, 0.08), (0.66, 0.18, 0.065)]) {
      final x = w * cx;
      final y = h * cy;
      final d = h * r;
      canvas.drawPath(
        Path()
          ..moveTo(x, y - d)
          ..quadraticBezierTo(x + d * .2, y - d * .2, x + d, y)
          ..quadraticBezierTo(x + d * .2, y + d * .2, x, y + d)
          ..quadraticBezierTo(x - d * .2, y + d * .2, x - d, y)
          ..quadraticBezierTo(x - d * .2, y - d * .2, x, y - d)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BookWatermarkPainter oldDelegate) => false;
}
