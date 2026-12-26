import 'dart:math' as math;
import 'package:flutter/material.dart';

class BookshelfScene extends StatelessWidget {
  const BookshelfScene({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox(
        width: 290,
        height: 190,
        child: CustomPaint(
          painter: _BookshelfPainter(),
        ),
      ),
    );
  }
}

class _BookshelfPainter extends CustomPainter {
  const _BookshelfPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / 280,
      size.height / 180,
    );

    canvas.save();

    canvas.translate(
      (size.width - 280 * scale) / 2,
      (size.height - 180 * scale) / 2,
    );

    canvas.scale(scale);

    canvas.drawOval(
      const Rect.fromLTWH(14, 147, 252, 22),
      Paint()
        ..color = const Color(0x22421518)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          7,
        ),
    );

    const heights = [
      86.0,
      116.0,
      127.0,
      98.0,
      108.0,
    ];

    const widths = [
      25.0,
      29.0,
      33.0,
      28.0,
      25.0,
    ];

    const colors = [
      Color(0xFF78393B),
      Color(0xFF8A9278),
      Color(0xFF69282B),
      Color(0xFFC2A580),
      Color(0xFF526052),
    ];

    double x = 25;

    for (int i = 0; i < heights.length; i++) {
      final height = heights[i];
      final width = widths[i];
      final top = 149 - height;

      final rect = Rect.fromLTWH(
        x,
        top,
        width,
        height,
      );

      final book = RRect.fromRectAndRadius(
        rect,
        const Radius.circular(3),
      );

      canvas.drawRRect(
        book.shift(const Offset(2, 2)),
        Paint()..color = const Color(0x29421518),
      );

      canvas.drawRRect(
        book,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Color.lerp(colors[i], Colors.white, .12)!,
              colors[i],
              Color.lerp(colors[i], Colors.black, .18)!,
            ],
          ).createShader(rect),
      );

      for (final y in [
        top + 8,
        top + 12,
        136.0,
        140.0,
      ]) {
        canvas.drawRect(
          Rect.fromLTWH(x + 2, y, width - 4, 1.3),
          Paint()..color = const Color(0xBBD8B365),
        );
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x + 7,
            top + height * .38,
            width - 14,
            17,
          ),
          const Radius.circular(2),
        ),
        Paint()
          ..color = const Color(0x55D8B365)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8,
      );

      x += width + 3;
    }

    _stackedBook(
      canvas,
      const Rect.fromLTWH(180, 130, 76, 19),
      const Color(0xFF69282B),
    );

    _stackedBook(
      canvas,
      const Rect.fromLTWH(185, 112, 65, 18),
      const Color(0xFFAE9272),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(17, 149, 248, 8),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF936B4F),
    );

    canvas.drawRect(
      const Rect.fromLTWH(20, 150, 242, 1.5),
      Paint()..color = const Color(0x66F8EBD9),
    );

    canvas.restore();
  }

  void _stackedBook(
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
      rect.top + 3,
      rect.right - 2,
      rect.bottom - 3,
    );

    canvas.drawRect(
      pages,
      Paint()..color = const Color(0xFFF2DEC0),
    );

    for (double y = pages.top + 2;
        y < pages.bottom;
        y += 3) {
      canvas.drawLine(
        Offset(pages.left + 2, y),
        Offset(pages.right - 1, y),
        Paint()
          ..color = const Color(0x447B624C)
          ..strokeWidth = .5,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _BookshelfPainter oldDelegate,
  ) => false;
}