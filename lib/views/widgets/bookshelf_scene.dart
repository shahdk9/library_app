import 'dart:math' as math;
import 'package:flutter/material.dart';

class BookshelfScene extends StatefulWidget {
  const BookshelfScene({super.key});

  @override
  State<BookshelfScene> createState() =>
      _BookshelfSceneState();
}

class _BookshelfSceneState extends State<BookshelfScene>
    with SingleTickerProviderStateMixin {

  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_started) return;

    _started = true;

    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 300,
        height: 210,

        child: CustomPaint(
          painter: _BookshelfPainter(_controller),
        ),
      ),
    );
  }
}

class _BookshelfPainter extends CustomPainter {

  final Animation<double> animation;

  _BookshelfPainter(this.animation)
      : super(repaint: animation);

  double get angle {

    final t = ((animation.value - 0.22) / 0.65)
        .clamp(0.0, 1.0)
        .toDouble();

    final eased = Curves.easeInOutCubic.transform(t);

    // Calculate the natural contact angle.

    final finalAngle = math.atan2(22, 102);

    return eased * finalAngle;
  }

  @override
  void paint(Canvas canvas, Size size) {

    final scale = math.min(
      size.width / 280,
      size.height / 190,
    );

    canvas.save();

    canvas.translate(
      (size.width - 280 * scale) / 2,
      (size.height - 190 * scale) / 2,
    );

    canvas.scale(scale);

    // SOFT SHADOW

    canvas.drawOval(
      const Rect.fromLTWH(17, 158, 248, 15),

      Paint()
        ..color = const Color(0x20421518)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          7,
        ),
    );

    // FIRST BOOK

    drawBook(
      canvas,
      const Rect.fromLTWH(24, 59, 25, 91),
      const Color(0xFF78393B),
      0,
    );

    // SECOND BOOK

    drawBook(
      canvas,
      const Rect.fromLTWH(54, 31, 29, 119),
      const Color(0xFF657460),
      1,
    );

    // BEIGE SUPPORTING BOOK

    drawBook(
      canvas,
      const Rect.fromLTWH(137, 48, 33, 102),
      const Color(0xFFC2A580),
      2,
    );

    // LEANING BURGUNDY BOOK

    const movingBook = Rect.fromLTWH(
      91,
      22,
      24,
      128,
    );

    canvas.save();

    canvas.translate(
      movingBook.right,
      movingBook.bottom,
    );

    canvas.rotate(angle);

    canvas.translate(
      -movingBook.right,
      -movingBook.bottom,
    );

    drawBook(
      canvas,
      movingBook,
      const Color(0xFF69282B),
      3,
    );

    canvas.restore();

    // STACKED BOOKS

    drawStackedBook(
      canvas,
      const Rect.fromLTWH(185, 128, 78, 22),
      const Color(0xFF69282B),
    );

    drawStackedBook(
      canvas,
      const Rect.fromLTWH(191, 109, 65, 19),
      const Color(0xFF657460),
    );

    // WOODEN SHELF

    final shelf = RRect.fromRectAndRadius(
      const Rect.fromLTWH(15, 150, 253, 11),
      const Radius.circular(3),
    );

    canvas.drawRRect(
      shelf,

      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,

          colors: [
            Color(0xFFB48C65),
            Color(0xFF936B4F),
            Color(0xFF795238),
          ],

        ).createShader(shelf.outerRect),
    );

    canvas.drawRect(
      const Rect.fromLTWH(19, 151, 245, 1.5),

      Paint()
        ..color = const Color(0x77F8EBD9),
    );

    canvas.restore();
  }

  void drawBook(
    Canvas canvas,
    Rect rect,
    Color color,
    int type,
  ) {

    final book = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(3),
    );

    // BOOK SHADOW

    canvas.drawRRect(
      book.shift(const Offset(1.5, 2)),

      Paint()
        ..color = const Color(0x20421518),
    );

    // COVER

    canvas.drawRRect(
      book,

      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(color, Colors.white, .12)!,
            color,
            Color.lerp(color, Colors.black, .22)!,
          ],
        ).createShader(rect),
    );

    // SPINE EDGE

    canvas.drawRect(
      Rect.fromLTWH(
        rect.left + 2,
        rect.top + 3,
        1.2,
        rect.height - 6,
      ),

      Paint()
        ..color = const Color(0x22FFFFFF),
    );

    final decorationColor = type == 2
        ? const Color(0xAA795A40)
        : const Color(0xCCD8B77B);

    // GOLDEN LINES

    for (final y in [
      rect.top + 9,
      rect.top + 13,
      rect.bottom - 13,
      rect.bottom - 9,
    ]) {

      canvas.drawRect(
        Rect.fromLTWH(
          rect.left + 4,
          y,
          rect.width - 8,
          1.1,
        ),

        Paint()..color = decorationColor,
      );
    }

    // CENTRAL DECORATION

    final label = Rect.fromLTWH(
      rect.left + 7,
      rect.top + rect.height * 0.34,
      rect.width - 14,
      rect.height * 0.32,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        label,
        const Radius.circular(1.5),
      ),

      Paint()
        ..color = decorationColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7,
    );

    // SMALL DIAMOND

    final cx = rect.center.dx;
    final cy = rect.top + 25;

    final diamond = Path()
      ..moveTo(cx, cy - 4)
      ..lineTo(cx + 3, cy)
      ..lineTo(cx, cy + 4)
      ..lineTo(cx - 3, cy)
      ..close();

    canvas.drawPath(
      diamond,

      Paint()..color = decorationColor,
    );
  }

  void drawStackedBook(
    Canvas canvas,
    Rect rect,
    Color color,
  ) {

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect,
        const Radius.circular(3),
      ),

      Paint()..color = color,
    );

    final pages = Rect.fromLTRB(
      rect.left + 8,
      rect.top + 4,
      rect.right - 2,
      rect.bottom - 4,
    );

    canvas.drawRect(
      pages,

      Paint()
        ..color = const Color(0xFFF1DDC0),
    );

    for (
      double y = pages.top + 2;
      y < pages.bottom;
      y += 3
    ) {

      canvas.drawLine(
        Offset(pages.left + 2, y),
        Offset(pages.right - 1, y),

        Paint()
          ..color = const Color(0x558B7052)
          ..strokeWidth = .6,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _BookshelfPainter oldDelegate,
  ) {
    return oldDelegate.animation != animation;
  }
}