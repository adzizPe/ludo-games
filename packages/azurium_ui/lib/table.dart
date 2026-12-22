import 'dart:math';
import 'package:flutter/material.dart';

/// Pass pawn widgets positioned in a square of side [size] through the overlay.
class IslandBoard extends StatelessWidget {
  final Widget Function(double size) overlay;
  final int quarterTurns;
  const IslandBoard({super.key, required this.overlay, this.quarterTurns = 0});
  static Offset center(double side, double col, double row) =>
      Offset((col + .5) * side / 13, (row + .5) * side / 13);
  @override
  Widget build(BuildContext context) => AspectRatio(
      aspectRatio: 1,
      child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(colors: [
                Color(0xff73ebff),
                Color(0xff073ccb),
                Color(0xff0289ff)
              ]),
              boxShadow: const [
                BoxShadow(color: Color(0xff073679), offset: Offset(0, 6)),
                BoxShadow(
                    color: Color(0x73002060),
                    blurRadius: 20,
                    offset: Offset(0, 12))
              ]),
          child: LayoutBuilder(
              builder: (context, box) => Stack(
                      fit: StackFit.expand,
                      clipBehavior: Clip.none,
                      children: [
                        RotatedBox(
                            quarterTurns: quarterTurns,
                            child: const RepaintBoundary(
                                child: CustomPaint(painter: _Board()))),
                        overlay(box.maxWidth)
                      ]))));
}

class _Board extends CustomPainter {
  const _Board();
  static const teams = [
    Color(0xff1478f4),
    Color(0xffee3948),
    Color(0xffffcc00),
    Color(0xff13cb31)
  ];
  @override
  void paint(Canvas c, Size size) {
    final u = size.width / 13;
    c.scale(u);
    final paint = Paint();
    void panel(Rect rect, double r, Color color) {
      final tile = RRect.fromRectAndRadius(rect, Radius.circular(r));
      paint.shader = null;
      c.drawRRect(tile.shift(const Offset(0, .065)),
          paint..color = Color.lerp(color, const Color(0xff00236a), .38)!);
      paint.shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color.lerp(color, Colors.white, .42)!, color])
          .createShader(rect);
      c.drawRRect(tile, paint);
      paint.shader = null;
    }

    panel(const Rect.fromLTWH(0, 0, 13, 13), .72, const Color(0xff40567c));
    for (var i = 0; i < 4; i++) {
      final color = teams[i];
      panel(const Rect.fromLTWH(.04, .04, 4.92, 4.86), .59, color);
      panel(const Rect.fromLTWH(.63, .63, 3.74, 3.68), .52,
          const Color(0xfff7fbff));
      for (final x in [1.75, 3.25]) {
        for (final y in [1.75, 3.25]) {
          c.drawCircle(Offset(x, y), .59, paint..color = color);
          c.drawCircle(Offset(x, y + .05), .49,
              paint..color = Color.lerp(color, Colors.white, .43)!);
        }
      }
      for (var row = 5; row <= 7; row++) {
        for (var col = 0; col < 5; col++) {
          final active = (row == 6 && col > 0) || (row == 5 && col == 1);
          panel(Rect.fromLTWH(col + .035, row + .025, .955, .935), .15,
              active ? color : Colors.white);
        }
      }
      final star = Path();
      for (int tip = 0; tip < 10; tip++) {
        final radius = tip.isEven ? .39 : .19;
        final angle = tip * pi / 5;
        final x = .5 + radius * sin(angle), y = 6.47 - radius * cos(angle);
        if (tip == 0) {
          star.moveTo(x, y);
        } else {
          star.lineTo(x, y);
        }
      }
      c.drawPath(star..close(), paint..color = const Color(0xff477abe));
      c.drawPath(
          Path()
            ..moveTo(5, 5)
            ..lineTo(6.5, 6.5)
            ..lineTo(5, 8)
            ..close(),
          paint..color = color);
      c.translate(13, 0);
      c.rotate(1.5707963267948966);
    }
    c.drawCircle(
        const Offset(6.5, 6.5), .47, paint..color = const Color(0xffffdf7f));
    c.drawCircle(const Offset(6.5, 6.5), .31, paint..color = Colors.white);
  }

  @override
  bool shouldRepaint(_Board old) => false;
}
