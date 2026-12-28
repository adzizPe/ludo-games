import 'package:azurium_ui/azurium_ui.dart' as ui;
import 'dart:math';
import 'package:flutter/material.dart';

const ink = Color(0xff092979);
const colors = [
  Color(0xff0582ff),
  Color(0xffff392c),
  Color(0xffffb500),
  Color(0xff10bd47),
];
const names = ['Biru', 'Merah', 'Emas', 'Hijau'];

class HeroArt extends CustomPainter {
  final int team;
  final bool lit;
  HeroArt(this.team, this.lit);
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 64, size.height / 72);
    final paint = Paint()..isAntiAlias = true;
    final shirt = colors[team];
    final skin = const [
      Color(0xffffc28c),
      Color(0xffc97e51),
      Color(0xfff7b27c),
      Color(0xff995331),
    ][team];
    void oval(
      double x,
      double y,
      double w,
      double h,
      Color col, [
      double line = 0,
    ]) {
      final r = Rect.fromCenter(center: Offset(x, y), width: w, height: h);
      paint.style = PaintingStyle.fill;
      c.drawOval(r, paint..color = col);
      if (line > 0)
        c.drawOval(
          r,
          paint
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = line,
        );
    }

    oval(32, 64, 56, 13, lit ? Colors.yellowAccent : const Color(0x77001959));
    if (lit) oval(32, 34, 63, 68, Colors.yellowAccent);
    for (final x in [23.0, 41.0]) oval(x, 60, 16, 12, ink);
    oval(32, 48, 34, 26, shirt, 3);
    // A different badge and hat silhouette for each team.
    paint
      ..style = PaintingStyle.fill
      ..color = Colors.white;
    switch (team) {
      case 0:
        oval(32, 48, 15, 15, Colors.white);
      case 1:
        c.drawRect(const Rect.fromLTWH(25, 41, 14, 14), paint);
      case 2:
        c.drawPath(
          Path()
            ..moveTo(32, 39)
            ..lineTo(42, 55)
            ..lineTo(22, 55)
            ..close(),
          paint,
        );
      case 3:
        c.drawPath(
          Path()
            ..moveTo(32, 38)
            ..lineTo(42, 48)
            ..lineTo(32, 58)
            ..lineTo(22, 48)
            ..close(),
          paint,
        );
    }
    for (final x in [13.0, 51.0]) oval(x, 49, 10, 12, skin, 2);
    if (team.isOdd) for (final x in [11.0, 53.0]) oval(x, 30, 17, 22, ink);
    oval(32, 26, 46, 38, skin, 3);
    oval(32, 15, 48, 23, shirt, 3);
    if (team == 0) oval(32, 5, 10, 7, ink);
    if (team == 1) for (final x in [18.0, 46.0]) oval(x, 6, 16, 12, shirt, 3);
    if (team == 2)
      c.drawPath(
        Path()
          ..moveTo(15, 16)
          ..lineTo(12, 2)
          ..lineTo(24, 9)
          ..lineTo(32, 0)
          ..lineTo(40, 9)
          ..lineTo(52, 2)
          ..lineTo(49, 16)
          ..close(),
        paint
          ..style = PaintingStyle.fill
          ..color = shirt,
      );
    if (team == 3) oval(46, 6, 21, 12, Colors.white, 3);
    oval(32, 19, 51, 9, shirt, 2);
    oval(25, 11, 13, 5, Colors.white);
    for (final x in [23.0, 41.0]) {
      oval(x, 30, 6, 9, ink);
      oval(x - 1, 28, 2, 3, Colors.white);
    }
    c.drawArc(
      const Rect.fromLTWH(26, 31, 12, 8),
      .2,
      2.74,
      false,
      paint
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(HeroArt old) => team != old.team || lit != old.lit;
}

// Jalur 13 x 13 di papan Kepulauan Langit. Satu sisi diulang dengan rotasi 90 derajat.
Offset slot(int team, int piece, int p, {double size = 650}) {
  const side = [
    Offset(1, 5),
    Offset(2, 5),
    Offset(3, 5),
    Offset(4, 5),
    Offset(5, 4),
    Offset(5, 3),
    Offset(5, 2),
    Offset(5, 1),
    Offset(5, 0),
    Offset(6, 0),
    Offset(7, 0),
  ];
  var rot = team;
  Offset xy;
  if (p < 0) {
    xy = Offset(1.25 + 1.5 * (piece % 2), 1.25 + 1.5 * (piece ~/ 2));
  } else if (p <= 42) {
    xy = side[p % 11];
    rot += p ~/ 11;
  } else {
    xy = Offset((p - 42).toDouble(), 6);
  }
  for (int k = 0; k < rot % 4; k++) {
    xy = Offset(12 - xy.dy, xy.dx);
  }
  return ui.IslandBoard.center(size, xy.dx, xy.dy);
}

class Celebration extends StatelessWidget {
  final bool reduced;
  const Celebration({super.key, required this.reduced});
  static const trophy = AssetImage('assets/Piala.png');
  static const confetti = AssetImage('assets/confetti-loop.webp');
  @override
  Widget build(BuildContext context) => SizedBox(
      height: MediaQuery.sizeOf(context).height < 560 ? 96 : 134,
      width: double.infinity,
      child: Stack(alignment: Alignment.center, children: [
        if (!reduced)
          const Positioned.fill(
              child: RepaintBoundary(
                  child: Image(
                      image: confetti,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true))),
        const Positioned.fill(
            child: Padding(
                padding: EdgeInsets.symmetric(vertical: 5),
                child: Image(
                    image: trophy,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                    semanticLabel: 'Piala kemenangan')))
      ]));
}

class CardDie extends CustomPainter {
  final int value;
  final Color tone;
  final int skin;
  CardDie(this.value, [this.tone = ui.navy, this.skin = 0]);
  @override
  void paint(Canvas c, Size size) {
    final paint = Paint()..color = tone;
    if (skin > 0) {
      c.save();
      c.scale(size.width / 100, size.height / 100);
      c.clipRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(2, 2, 96, 96), const Radius.circular(18)));
      final gleam = Paint()..color = tone.withValues(alpha: .28);
      if (skin == 1) {
        for (int i = 0; i < 5; i++) {
          final x = 20.0 * i;
          c.drawPath(
              Path()
                ..moveTo(x, 100)
                ..quadraticBezierTo(x + 18, 75, x + 5, 54 - i * 6)
                ..quadraticBezierTo(x + 35, 77, x + 20, 100),
              gleam);
        }
      } else if (skin == 2) {
        for (int i = 0; i < 4; i++) {
          c.translate(100, 0);
          c.rotate(pi / 2);
          c.drawPath(
              Path()
                ..moveTo(0, 0)
                ..lineTo(48, 0)
                ..lineTo(50, 24)
                ..close(),
              gleam);
        }
      } else if (skin == 3) {
        gleam
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        for (double r = 15; r <= 65; r += 10) {
          c.drawCircle(const Offset(50, 50), r, gleam);
        }
      } else if (skin == 4) {
        c.translate(50, 50);
        c.rotate(-.55);
        for (double r = 13; r < 45; r += 12) {
          c.drawOval(
              Rect.fromCenter(center: Offset.zero, width: 130, height: r),
              gleam
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2);
        }
      } else {
        for (int i = 0; i < 4; i++) {
          c.translate(100, 0);
          c.rotate(pi / 2);
          c.drawPath(
              Path()
                ..moveTo(30, 4)
                ..lineTo(50, 14)
                ..lineTo(70, 4)
                ..lineTo(50, 8)
                ..close(),
              paint);
        }
      }
      c.restore();
    }
    if (skin == 5) {
      for (final x in [.11, .89]) {
        for (final y in [.11, .89]) {
          final a = Offset(x * size.width, y * size.height);
          final d = size.width * .047;
          c.drawPath(
              Path()
                ..moveTo(a.dx, a.dy - d)
                ..lineTo(a.dx + d, a.dy)
                ..lineTo(a.dx, a.dy + d)
                ..lineTo(a.dx - d, a.dy)
                ..close(),
              paint);
        }
      }
    }

    for (final n in const [
      <int>[],
      [4],
      [0, 8],
      [0, 4, 8],
      [0, 2, 6, 8],
      [0, 2, 4, 6, 8],
      [0, 2, 3, 5, 6, 8]
    ][value]) {
      c.drawCircle(
          Offset((n % 3 + 1) * size.width / 4, (n ~/ 3 + 1) * size.height / 4),
          size.width * .085,
          paint);
    }
  }

  @override
  bool shouldRepaint(CardDie old) => old.value != value || old.skin != skin;
}

class PartyBurst extends StatelessWidget {
  const PartyBurst({super.key});
  @override
  Widget build(BuildContext context) => RepaintBoundary(
      child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 560),
          builder: (_, t, child) => CustomPaint(painter: _Burst(t))));
}

class _Burst extends CustomPainter {
  final double t;
  _Burst(this.t);
  @override
  void paint(Canvas c, Size s) {
    if (t >= 1) return;
    final paint = Paint();
    c.translate(s.width / 2, s.height / 2);
    final u = s.shortestSide / 320;
    c.scale(u);
    final fade = 1 - t * t, out = 1 - t;
    final spread = 1 - out * out * out;
    for (int i = 0; i < 18; i++) {
      final a = i * 2.4, r = (32 + i % 7 * 9) * spread;
      c.save();
      c.translate(cos(a) * r, sin(a) * r + 50 * t * t - 26 * t);
      c.rotate(a + t * 9);
      paint.color = const [
        Colors.white,
        Colors.amberAccent,
        Colors.cyanAccent,
        Colors.pinkAccent,
        Colors.limeAccent
      ][i % 5]
          .withValues(alpha: fade);
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset.zero,
                  width: 2 + 3 * cos(a + t * 10).abs(),
                  height: 8),
              const Radius.circular(1)),
          paint);
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_Burst old) => old.t != t;
}
