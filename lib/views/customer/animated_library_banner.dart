import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

class AnimatedLibraryBanner extends StatefulWidget {
  final VoidCallback onBrowse;

  const AnimatedLibraryBanner({
    super.key,
    required this.onBrowse,
  });

  @override
  State<AnimatedLibraryBanner> createState() =>
      _AnimatedLibraryBannerState();
}

class _AnimatedLibraryBannerState
    extends State<AnimatedLibraryBanner>
    with TickerProviderStateMixin {

  late final AnimationController _intro;
  late final AnimationController _loop;

  @override
  void initState() {
    super.initState();

    _intro = AnimationController(
      vsync: this,
     duration: const Duration(milliseconds: 3000),
    )..forward();

    _loop = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arabic = AppStrings.isArabic;

    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 0, 13, 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _BannerBackground(arabic),
              ),
            ),

            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                16, 10, 0, 10,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 60,
                    child: FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _intro,
                        curve: Curves.easeOut,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            arabic
                                ? 'فصلك القادم\nبانتظارك'
                                : 'Your next chapter\nawaits',
                            style: TextStyle(
                              fontFamily:
                                  KitabiTypography.headingFamily,
                              fontFamilyFallback:
                                  KitabiTypography.headingFallback,
                              fontSize: 25,
                              height: 1.1,
                              color: const Color(0xFFFFEFDA),
                              fontStyle: arabic
                                  ? FontStyle.normal
                                  : FontStyle.italic,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 7),

                          Text(
                            arabic
                                ? 'استعر كتاباً وابقَ قليلاً.'
                                : 'Borrow a book and stay a while.',
                            style: TextStyle(
                              fontFamily:
                                  KitabiTypography.headingFamily,
                              fontFamilyFallback:
                                  KitabiTypography.headingFallback,
                              color: const Color(0xFFF3DEC7),
                              fontSize: 13,
                              fontStyle: arabic
                                  ? FontStyle.normal
                                  : FontStyle.italic,
                            ),
                          ),

                          const SizedBox(height: 9),

                          TextButton(
                            onPressed: widget.onBrowse,
                            style: TextButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFD8B052),
                              foregroundColor:
                                  const Color(0xFF421518),
                              minimumSize: const Size(0, 34),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 6,
                              ),
                              shape: const StadiumBorder(),
                              textStyle: TextStyle(
                                fontFamily: arabic
                                    ? 'KitabiAmiri'
                                    : 'KitabiLora',
                                fontSize: arabic ? 16 : 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: Text(
                              arabic
                                  ? 'تصفّح الكتب ←'
                                  : 'Browse books →',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Expanded(
                    flex: 40,
                    child: SizedBox(
                      height: 145,
                      child: CustomPaint(
                        painter: _BooksIllustration(
                          _intro,
                          _loop,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= BACKGROUND =================

class _BannerBackground extends CustomPainter {
  final bool arabic;

  _BannerBackground(this.arabic);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    if (arabic) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF69282B),
    );

    final topWave = Path()
      ..moveTo(w * 0.70, 0)
      ..cubicTo(
        w * 0.85, h * 0.06,
        w * 0.74, h * 0.30,
        w * 0.94, h * 0.33,
      )
      ..quadraticBezierTo(
        w, h * 0.35,
        w, h * 0.48,
      )
      ..lineTo(w, 0)
      ..close();

    canvas.drawPath(
      topWave,
      Paint()..color = const Color(0xFF98655D),
    );

    final bottomWave = Path()
      ..moveTo(w * 0.55, h)
      ..cubicTo(
        w * 0.70, h * 0.75,
        w * 0.83, h * 0.89,
        w, h * 0.68,
      )
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(
      bottomWave,
      Paint()..color = const Color(0xFFD5C5A8),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_BannerBackground oldDelegate) {
    return oldDelegate.arabic != arabic;
  }
}

// ================= ANIMATED ILLUSTRATION =================

class _BooksIllustration extends CustomPainter {
  final Animation<double> intro;
  final Animation<double> loop;

  _BooksIllustration(this.intro, this.loop)
      : super(repaint: Listenable.merge([intro, loop]));

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / 200,
      size.height / 200,
    );

    canvas.save();

    canvas.translate(
      (size.width - 200 * scale) / 2,
      (size.height - 200 * scale) / 2,
    );

    canvas.scale(scale);

    drawPlant(canvas);

    // Bottom book
    reveal(canvas, 0.0, () {
      drawBook(
        canvas,
        x: 40,
        y: 145,
        width: 145,
        height: 29,
        color: const Color(0xFF8F3D43),
      );

      final bookmark = Path()
        ..moveTo(64, 174)
        ..lineTo(78, 174)
        ..lineTo(78, 198)
        ..lineTo(71, 192)
        ..lineTo(64, 198)
        ..close();

      canvas.drawPath(
        bookmark,
        Paint()..color = const Color(0xFFD8B052),
      );
    });

    // Green book
    reveal(canvas, 0.15, () {
      drawBook(
        canvas,
        x: 30,
        y: 116,
        width: 143,
        height: 29,
        color: const Color(0xFF8B9074),
      );
    });

    // Pink book
    reveal(canvas, 0.30, () {
      drawBook(
        canvas,
        x: 49,
        y: 87,
        width: 134,
        height: 29,
        color: const Color(0xFFC49A84),
      );
    });

    // Coffee cup
    reveal(canvas, 0.48, () {
      drawCup(canvas);
      drawSteam(canvas);
    });

    // Golden stars
    reveal(canvas, 0.55, () {
      final glow =
          0.72 + 0.28 *
              math.sin(loop.value * 2 * math.pi);

      drawStar(canvas, 54, 60, 6, glow);
      drawStar(canvas, 168, 45, 9, glow);
    });

    canvas.restore();
  }

  // Reveal animation

  void reveal(
    Canvas canvas,
    double start,
    VoidCallback draw,
  ) {
    final progress = ((intro.value - start) / 0.42)
        .clamp(0.0, 1.0)
        .toDouble();

    if (progress <= 0) return;

    final value = Curves.easeOutCubic.transform(progress);

    canvas.save();

    canvas.translate(0, (1 - value) * 13);

    canvas.saveLayer(
      null,
      Paint()
        ..color = Colors.white.withAlpha(
          (value * 255).round(),
        ),
    );

    draw();

    canvas.restore();
    canvas.restore();
  }

  // Book drawing

  void drawBook(
    Canvas canvas, {
    required double x,
    required double y,
    required double width,
    required double height,
    required Color color,
  }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, width, height),
        const Radius.circular(4),
      ),
      Paint()..color = color,
    );

    // Cream pages
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          x + width - 11,
          y + 3,
          11,
          height - 6,
        ),
        const Radius.circular(1),
      ),
      Paint()..color = const Color(0xFFF8E9D1),
    );

    // Golden lines on the spine
    for (final dx in [12.0, 18.0]) {
      canvas.drawLine(
        Offset(x + dx, y + 1),
        Offset(x + dx, y + height - 1),
        Paint()
          ..color = const Color(0xFFCAAA68)
          ..strokeWidth = 2,
      );
    }
  }

  // Coffee cup

  void drawCup(Canvas canvas) {
    const cream = Color(0xFFFFEDD5);

    canvas.drawOval(
      const Rect.fromLTWH(125, 48, 25, 27),
      Paint()
        ..color = cream
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    final cup = Path()
      ..moveTo(86, 45)
      ..lineTo(134, 45)
      ..lineTo(134, 64)
      ..quadraticBezierTo(134, 86, 111, 87)
      ..quadraticBezierTo(86, 87, 86, 64)
      ..close();

    canvas.drawPath(
      cup,
      Paint()..color = cream,
    );

    // Heart on the cup
    final heart = Path()
      ..moveTo(110, 75)
      ..cubicTo(98, 66, 100, 57, 110, 63)
      ..cubicTo(120, 57, 122, 66, 110, 75)
      ..close();

    canvas.drawPath(
      heart,
      Paint()..color = const Color(0xFF7B3036),
    );
  }

  // Moving steam

  void drawSteam(Canvas canvas) {
    final phase = loop.value * 2 * math.pi;

    final paint = Paint()
      ..color = const Color(0xFFF4DFC9).withAlpha(190)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 2; i++) {
      final x = 101.0 + i * 17;

      final wave = math.sin(phase + i) * 3;

      final steam = Path()
        ..moveTo(x, 38)
        ..cubicTo(
          x - 8 + wave, 29,
          x + 8 + wave, 23,
          x + wave, 10,
        );

      canvas.drawPath(steam, paint);
    }
  }

  // Decorative plant

  void drawPlant(Canvas canvas) {
    final paint = Paint()
      ..color = const Color(0xFFA8A58A);

    final stem = Path()
      ..moveTo(30, 173)
      ..quadraticBezierTo(9, 132, 23, 86);

    canvas.drawPath(
      stem,
      Paint()
        ..color = const Color(0xFFA8A58A)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );

    void leaf(double x, double y, double angle) {
      canvas.save();

      canvas.translate(x, y);
      canvas.rotate(angle);

      canvas.drawOval(
        const Rect.fromLTWH(-5, -12, 10, 24),
        paint,
      );

      canvas.restore();
    }

    leaf(22, 87, -0.15);
    leaf(12, 116, -0.8);
    leaf(31, 108, 0.9);
    leaf(14, 147, -0.9);
    leaf(30, 133, 0.8);
  }

  // Twinkling stars

  void drawStar(
    Canvas canvas,
    double x,
    double y,
    double radius,
    double opacity,
  ) {
    final star = Path()
      ..moveTo(x, y - radius)
      ..lineTo(x + radius * 0.27, y - radius * 0.27)
      ..lineTo(x + radius, y)
      ..lineTo(x + radius * 0.27, y + radius * 0.27)
      ..lineTo(x, y + radius)
      ..lineTo(x - radius * 0.27, y + radius * 0.27)
      ..lineTo(x - radius, y)
      ..lineTo(x - radius * 0.27, y - radius * 0.27)
      ..close();

    canvas.drawPath(
      star,
      Paint()
        ..color = const Color(0xFFD8B052).withAlpha(
          (opacity * 255).round(),
        ),
    );
  }

  @override
  bool shouldRepaint(_BooksIllustration oldDelegate) {
    return oldDelegate.intro != intro ||
        oldDelegate.loop != loop;
  }
}