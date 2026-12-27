import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
 final Widget nextScreen;

const SplashScreen({
  super.key,
  this.nextScreen = const WelcomeScreen(),
});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const Color background = Color(0xFF611C26);

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _openWelcome();
      }
    });

    _controller.forward();
  }

  void _openWelcome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 250),
       pageBuilder: (_, animation, secondaryAnimation) =>
    widget.nextScreen,
        transitionsBuilder: (
          context,
          animation,
          secondaryAnimation,
          child,
        ) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: background,
        body: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(260, 120),
                  painter: _KitabiLogoPainter(
                    time: _controller.value * 2800,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _KitabiLogoPainter extends CustomPainter {
  final double time;

  const _KitabiLogoPainter({
    required this.time,
  });

  static const Color cream = Color(0xFFF1E5D5);
  static const Color gold = Color(0xFFC7A11C);
  static const Color goldDark = Color(0xFFAA861C);

  double progress(double start, double end) {
    final value = ((time - start) / (end - start))
        .clamp(0.0, 1.0)
        .toDouble();

    return Curves.easeInOut.transform(value);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final opening = progress(0, 440);
    final ribbon = progress(650, 1000);
    final movement = progress(1000, 1300);
    final reveal = progress(1150, 1850);

    final logoText = TextPainter(
      text: const TextSpan(
        text: 'Kitabi',
        style: TextStyle(
          color: cream,
          fontFamily: 'KitabiCormorant',
          fontWeight: FontWeight.w700,
          fontSize: 42,
          letterSpacing: 0.3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final centerX = size.width / 2;
    final centerY = size.height / 2;

    final bookScale = lerpDouble(
      1.0,
      0.66,
      movement,
    )!;

    final finalBookWidth = 96 * 0.66;

    const gap = 12.0;

    final totalWidth =
        finalBookWidth + gap + logoText.width;

    final startX = (size.width - totalWidth) / 2;

    final finalBookCenter =
        startX + finalBookWidth / 2;

    final bookX = lerpDouble(
      centerX,
      finalBookCenter,
      movement,
    )!;

    // رسم الكتاب
    canvas.save();

    canvas.translate(bookX, centerY);
    canvas.scale(bookScale);

    _drawBook(
      canvas,
      opening,
      ribbon,
    );

    canvas.restore();

    // ظهور اسم Kitabi حرفاً بعد حرف
    final textX = startX + finalBookWidth + gap;
    final textY = centerY - logoText.height / 2;

    final visibleLetters =
        (6 * reveal).floor().clamp(0, 6).toInt();

    if (visibleLetters > 0) {
      final visibleText = TextPainter(
        text: TextSpan(
          text: 'Kitabi'.substring(0, visibleLetters),
          style: const TextStyle(
            color: cream,
            fontFamily: 'KitabiCormorant',
            fontWeight: FontWeight.w700,
            fontSize: 42,
            letterSpacing: 0.3,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      visibleText.paint(
        canvas,
        Offset(textX, textY),
      );
    }
  }

  void _drawBook(
    Canvas canvas,
    double opening,
    double ribbon,
  ) {
    final creamPaint = Paint()..color = cream;
    final goldPaint = Paint()..color = gold;
    final darkGoldPaint = Paint()..color = goldDark;

    final leftWidth = lerpDouble(
      23,
      43,
      opening,
    )!;

    final rightWidth = lerpDouble(
      19,
      43,
      opening,
    )!;

    final spacing = ribbon * 4;

    // الصفحة اليمنى
    final rightPage = Path()
      ..moveTo(spacing, -29)
      ..quadraticBezierTo(
        rightWidth * 0.55,
        -42,
        rightWidth,
        -35,
      )
      ..quadraticBezierTo(
        rightWidth + 2,
        -35,
        rightWidth + 2,
        -31,
      )
      ..lineTo(rightWidth + 2, 27)
      ..quadraticBezierTo(
        rightWidth * 0.45,
        25,
        spacing,
        35,
      )
      ..close();

    canvas.drawPath(rightPage, creamPaint);

    // الصفحة اليسرى
    final leftPage = Path()
      ..moveTo(-spacing, -29)
      ..quadraticBezierTo(
        -leftWidth * 0.55,
        -42,
        -leftWidth,
        -35,
      )
      ..quadraticBezierTo(
        -leftWidth - 2,
        -35,
        -leftWidth - 2,
        -31,
      )
      ..lineTo(-leftWidth - 2, 27)
      ..quadraticBezierTo(
        -leftWidth * 0.45,
        25,
        -spacing,
        35,
      )
      ..close();

    canvas.drawPath(leftPage, creamPaint);

    // الغلاف الذهبي أثناء فتح الكتاب
    if (opening < 1) {
      final coverProgress =
          ((opening - 0.35) / 0.65)
              .clamp(0.0, 1.0)
              .toDouble();

      final coverWidth = lerpDouble(
        37,
        0,
        coverProgress,
      )!;

      final cover = Path()
        ..moveTo(-leftWidth, -35)
        ..lineTo(-leftWidth + coverWidth, -39)
        ..lineTo(-leftWidth + coverWidth, 34)
        ..lineTo(-leftWidth, 29)
        ..close();

      canvas.drawPath(cover, darkGoldPaint);
    }

    // العلامة الذهبية بين الصفحات
    if (ribbon > 0) {
      canvas.save();

      canvas.clipRect(
        Rect.fromLTRB(
          -7,
          -29,
          7,
          -29 + 77 * ribbon,
        ),
      );

      final bookmark = Path()
        ..moveTo(-6, -28)
        ..lineTo(6, -28)
        ..lineTo(6, 47)
        ..lineTo(0, 41)
        ..lineTo(-6, 47)
        ..close();

      canvas.drawPath(bookmark, goldPaint);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(
    covariant _KitabiLogoPainter oldDelegate,
  ) {
    return oldDelegate.time != time;
  }
}