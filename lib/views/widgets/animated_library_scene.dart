import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AnimatedLibraryScene extends StatefulWidget {
  const AnimatedLibraryScene({super.key});

  @override
  State<AnimatedLibraryScene> createState() =>
      _AnimatedLibrarySceneState();
}

class _AnimatedLibrarySceneState
    extends State<AnimatedLibraryScene>
    with TickerProviderStateMixin {

  late final AnimationController _entrance =
      AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  );

  late final AnimationController _loop =
      AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  bool? _reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final reduce =
        MediaQuery.of(context).disableAnimations;

    if (_reduceMotion == reduce) return;

    _reduceMotion = reduce;

    if (reduce) {
      _entrance.stop();
      _entrance.value = 1;

      _loop.stop();
      _loop.value = 0;
    } else {
      if (!_entrance.isCompleted) {
        _entrance.forward();
      }

      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AspectRatio(
          aspectRatio: 1024 / 975,
          child: CustomPaint(
            painter: _LibraryPainter(
              _entrance,
              _loop,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _LibraryPainter extends CustomPainter {
  _LibraryPainter(this.entrance, this.loop)
      : super(
          repaint: Listenable.merge([
            entrance,
            loop,
          ]),
        );

  final Animation<double> entrance;
  final Animation<double> loop;

  static const _night = Color(0xFF192238);
  static const _lightNight = Color(0xFF252638);
  static const _amber = Color(0xFFF4AE4D);
  static const _shade = Color(0xFFFFC34F);
  static const _wood = Color(0xFFA55C43);
  static const _curtain = Color(0xFF812535);
  static const _milk = Color(0xFFF9E8D6);

  Paint _fill(Color color) => Paint()
    ..color = color
    ..isAntiAlias = true;

  Paint _stroke(Color color, double width) =>
      _fill(color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

  double _stage(double start, double end) {
    final t =
        ((entrance.value - start) / (end - start))
            .clamp(0.0, 1.0)
            .toDouble();

    return Curves.easeOutCubic.transform(t);
  }

  void _appear(
    Canvas c,
    double amount,
    VoidCallback draw,
  ) {
    if (amount <= 0) return;

    c.save();

    c.translate(0, 15 * (1 - amount));

    if (amount < 1) {
      c.saveLayer(
        null,
        Paint()
          ..color = Color.fromARGB(
            (255 * amount).round(),
            255,
            255,
            255,
          ),
      );
    }

    draw();

    if (amount < 1) c.restore();

    c.restore();
  }

  Path _arch() => Path()
    ..moveTo(274, 740)
    ..lineTo(274, 395)
    ..cubicTo(274, 265, 374, 164, 507, 164)
    ..cubicTo(640, 164, 735, 265, 735, 395)
    ..lineTo(735, 740)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / 1024,
      size.height / 975,
    );

    final t = loop.value * 2 * math.pi;

    canvas.save();

    canvas.translate(
      (size.width - 1024 * scale) / 2,
      (size.height - 975 * scale) / 2,
    );

    canvas.scale(scale);

    canvas.translate(0, -125);

    _appear(
      canvas,
      _stage(0, .28),
      () => _window(canvas, t),
    );

    _appear(
      canvas,
      _stage(.08, .38),
      () => _curtains(canvas, t),
    );

    _appear(
      canvas,
      _stage(.24, .46),
      () => _sill(canvas),
    );

    _appear(
      canvas,
      _stage(.25, .53),
      () => _cat(canvas, t),
    );

    _appear(
      canvas,
      _stage(.40, .65),
      () => _cup(canvas, t),
    );

    _appear(
      canvas,
      _stage(.51, .79),
      () => _lamp(canvas, t),
    );

    _books(canvas);

    canvas.restore();
  }

  // ================= WINDOW =================

  void _window(Canvas c, double t) {
    final arch = _arch();

    final bounds = arch.getBounds();

    c.drawPath(
      arch,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_night, _lightNight],
        ).createShader(bounds),
    );

    c.save();
    c.clipPath(arch);

    final random = math.Random(83);

    for (var i = 0; i < 31; i++) {
      final x = 278 + random.nextDouble() * 452;

      final initialY = random.nextDouble();

      final speed = 1 + i % 2;

      final y = 172 +
          ((initialY + loop.value * speed) % 1) *
              563;

      final drift =
          math.sin(t * (1 + i % 3) + i) * 9;

      final radius =
          2.7 + random.nextDouble() * 4.1;

      final edge = math
          .min(
            (y - 172) / 36,
            (735 - y) / 36,
          )
          .clamp(0.0, 1.0)
          .toDouble();

      c.drawCircle(
        Offset(x + drift, y),
        radius,
        _fill(
          _milk.withAlpha(
            (edge * 245).round(),
          ),
        ),
      );
    }

    c.restore();

    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFEFB32F),
          Color(0xFFD59B24),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds);

    c.drawPath(arch, frame);

    c.save();
    c.clipPath(arch);

    final divider = _stroke(
      const Color(0xFFE8AA29),
      10,
    );

    c.drawLine(
      const Offset(507, 164),
      const Offset(507, 741),
      divider,
    );

    c.drawLine(
      const Offset(274, 472),
      const Offset(735, 472),
      divider,
    );

    c.restore();
  }

  // ================= CURTAINS =================

  void _curtains(Canvas c, double t) {
    final sway = math.sin(t) * 4;

    final left = Path()
      ..moveTo(191, 165)
      ..quadraticBezierTo(191, 148, 212, 149)
      ..cubicTo(
        258,
        143,
        310 + sway,
        292,
        311 + sway,
        406,
      )
      ..cubicTo(316, 548, 262, 664, 231, 753)
      ..lineTo(198, 753)
      ..quadraticBezierTo(191, 753, 191, 746)
      ..close();

    final right = Path()
      ..moveTo(823, 165)
      ..quadraticBezierTo(823, 148, 803, 149)
      ..cubicTo(
        756,
        143,
        699 - sway,
        292,
        699 - sway,
        406,
      )
      ..cubicTo(694, 548, 747, 664, 775, 753)
      ..lineTo(809, 753)
      ..quadraticBezierTo(818, 753, 818, 746)
      ..close();

    for (final curtain in [left, right]) {
      c.drawPath(
        curtain,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _curtain,
              AppColors.primary,
            ],
          ).createShader(curtain.getBounds()),
      );
    }

    final fold = _stroke(
      AppColors.darkBurgundy.withAlpha(115),
      7,
    );

    c.drawPath(
      Path()
        ..moveTo(247, 335)
        ..cubicTo(260, 453, 241, 559, 216, 651),
      fold,
    );

    c.drawPath(
      Path()
        ..moveTo(754, 351)
        ..cubicTo(746, 455, 758, 559, 786, 645),
      fold,
    );

    // Golden curtain ties

    final gold = _stroke(
      const Color(0xFFD8B365),
      12,
    );

    // Left golden tie

    c.save();
    c.clipPath(left);

    c.drawPath(
      Path()
        ..moveTo(208, 532)
        ..quadraticBezierTo(
          252,
          554,
          294 + sway * .4,
          532,
        ),
      gold,
    );

    c.restore();

    // Right golden tie

    c.save();
    c.clipPath(right);

    c.drawPath(
      Path()
        ..moveTo(716 - sway * .4, 532)
        ..quadraticBezierTo(
          758,
          554,
          802,
          532,
        ),
      gold,
    );

    c.restore();
  }

  // ================= SHELF =================

  void _sill(Canvas c) {
    final r = RRect.fromRectAndRadius(
      const Rect.fromLTRB(150, 785, 884, 826),
      const Radius.circular(20),
    );

    c.drawRRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            _wood,
            Color(0xFF93513E),
          ],
        ).createShader(r.outerRect),
    );
  }

  // ================= CAT =================

  void _cat(Canvas c, double t) {
    final breathing =
        1 + .014 * math.sin(t * 3);

    c.save();

    c.translate(400, 791);
    c.scale(1, breathing);
    c.translate(-400, -791);

    final body = Path()
      ..moveTo(316, 704)
      ..cubicTo(360, 682, 427, 689, 468, 703)
      ..cubicTo(510, 718, 535, 739, 532, 761)
      ..cubicTo(529, 792, 488, 799, 432, 798)
      ..lineTo(342, 790)
      ..cubicTo(309, 789, 295, 758, 300, 734)
      ..close();

    c.drawPath(
      body,
      _fill(_amber),
    );

    final head = Path()
      ..moveTo(266, 731)
      ..quadraticBezierTo(271, 710, 276, 695)
      ..quadraticBezierTo(279, 666, 290, 672)
      ..quadraticBezierTo(300, 677, 311, 695)
      ..quadraticBezierTo(324, 694, 336, 696)
      ..quadraticBezierTo(359, 667, 366, 672)
      ..quadraticBezierTo(371, 675, 374, 701)
      ..quadraticBezierTo(385, 717, 388, 738)
      ..cubicTo(392, 771, 369, 784, 326, 783)
      ..cubicTo(282, 783, 258, 768, 265, 739)
      ..close();

    c.drawPath(
      head,
      _fill(_amber),
    );

    final eye = _stroke(
      const Color(0xFF3B211C),
      5.5,
    );

    c.drawPath(
      Path()
        ..moveTo(286, 741)
        ..quadraticBezierTo(300, 757, 315, 741),
      eye,
    );

    c.drawPath(
      Path()
        ..moveTo(334, 741)
        ..quadraticBezierTo(348, 757, 363, 741),
      eye,
    );

    // Tail animation

    final flick =
        math.sin(t * 2) * 13 +
        math.sin(t * 4) * 3;

    final tail = Path()
      ..moveTo(498, 758)
      ..cubicTo(474, 772, 444, 770, 418, 770)
      ..cubicTo(
        391,
        770 - flick * .25,
        382,
        783 + flick * .5,
        395 + flick * .24,
        793 + flick * .55,
      );

    c.drawPath(
      tail,
      _stroke(
        const Color(0xFFD98D3B),
        12,
      ),
    );

    c.drawPath(
      tail,
      _stroke(_amber, 5),
    );

    c.restore();
  }

  // ================= COFFEE CUP =================

  void _cup(Canvas c, double t) {
    for (var i = 0; i < 3; i++) {
      final p =
          (loop.value * 3 + i / 3) % 1.0;

      final lift = 65 * p;

      final alpha =
          (math.sin(math.pi * p) * 175).round();

      final x =
          637.0 +
          i * 15 +
          math.sin(t * 3 + i) * 5;

      final y = 697.0 - lift;

      final steam = Path()
        ..moveTo(x, y)
        ..cubicTo(
          x + 13,
          y - 22,
          x - 17,
          y - 29,
          x - 8,
          y - 47,
        )
        ..cubicTo(
          x - 3,
          y - 63,
          x + 17,
          y - 69,
          x + 8,
          y - 88,
        );

      c.drawPath(
        steam,
        _stroke(
          _milk.withAlpha(alpha),
          6,
        ),
      );
    }

    c.drawOval(
      const Rect.fromLTRB(676, 727, 724, 768),
      _stroke(_milk, 10),
    );

    final cup = RRect.fromRectAndCorners(
      const Rect.fromLTRB(608, 709, 698, 793),
      topLeft: const Radius.circular(15),
      topRight: const Radius.circular(15),
      bottomLeft: const Radius.circular(22),
      bottomRight: const Radius.circular(22),
    );

    c.drawRRect(
      cup,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            _milk,
            Color(0xFFEEDAC7),
          ],
        ).createShader(cup.outerRect),
    );
  }

  // ================= LAMP =================

  void _lamp(Canvas c, double t) {
    final glow =
        0.76 + .14 * math.sin(t * 2);

    const center = Offset(838, 509);

    final halo = Rect.fromCircle(
      center: center,
      radius: 195,
    );

    c.drawCircle(
      center,
      195,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _shade.withAlpha((105 * glow).round()),
            _shade.withAlpha((42 * glow).round()),
            _shade.withAlpha(0),
          ],
          stops: const [0, .45, 1],
        ).createShader(halo),
    );

    c.drawRect(
      const Rect.fromLTRB(836, 523, 850, 785),
      _fill(const Color(0xFFE0A62B)),
    );

    final lampshade = Path()
      ..moveTo(805, 423)
      ..lineTo(878, 423)
      ..quadraticBezierTo(887, 423, 892, 435)
      ..lineTo(927, 516)
      ..quadraticBezierTo(933, 528, 920, 528)
      ..lineTo(765, 528)
      ..quadraticBezierTo(752, 528, 758, 515)
      ..lineTo(795, 435)
      ..quadraticBezierTo(798, 423, 805, 423)
      ..close();

    c.drawPath(
      lampshade,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            _shade,
            Color(0xFFFFB947),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(lampshade.getBounds()),
    );
  }

  // ================= BOOKS =================

  void _books(Canvas c) {
    final rects = [
      const Rect.fromLTRB(253, 838, 766, 897),
      const Rect.fromLTRB(212, 904, 803, 976),
      const Rect.fromLTRB(237, 980, 779, 1051),
    ];

    const colors = [
      Color(0xFF792035),
      Color(0xFFE2A321),
      Color(0xFFF2DEC4),
    ];

    const gold = Color(0xFFD8B365);
    const pages = Color(0xFFFFF3DF);

    for (var i = 0; i < rects.length; i++) {
      _appear(
        c,
        _stage(
          .66 + i * .07,
          .85 + i * .07,
        ),
        () {
          final rect = rects[i];

          final r = RRect.fromRectAndRadius(
            rect,
            const Radius.circular(12),
          );

          // Book cover

          c.drawRRect(
            r,
            _fill(colors[i]),
          );

          c.save();
          c.clipRRect(r);

          // First golden decorative line

          c.drawRect(
            Rect.fromLTWH(
              rect.left + 43,
              rect.top,
              5,
              rect.height,
            ),
            _fill(gold),
          );

          // Second golden decorative line

          c.drawRect(
            Rect.fromLTWH(
              rect.left + 66,
              rect.top,
              5,
              rect.height,
            ),
            _fill(gold),
          );

          // Cream book pages

          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                rect.right - 42,
                rect.top + 9,
                36,
                rect.height - 18,
              ),
              const Radius.circular(3),
            ),
            _fill(pages),
          );

          c.restore();
        },
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _LibraryPainter oldDelegate,
  ) =>
      oldDelegate.entrance != entrance ||
      oldDelegate.loop != loop;
}