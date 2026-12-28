import 'dart:math';
import 'package:flutter/material.dart';

typedef _V = (double, double, double);

/// The caller owns the outcome. A new roll must use a fresh key.
class DiceFlight extends StatefulWidget {
  final Offset? origin;
  final int result;
  final VoidCallback onLanded;
  final VoidCallback? onImpact;
  final List<Color>? skin;
  const DiceFlight(
      {super.key,
      this.origin,
      this.skin,
      required this.result,
      required this.onLanded,
      this.onImpact})
      : assert(result >= 1 && result <= 6);
  @override
  State<DiceFlight> createState() => _Flight();
}

class _Flight extends State<DiceFlight> with SingleTickerProviderStateMixin {
  late final AnimationController motion = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1150));
  bool hit = false, started = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (started) return;
    started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      motion.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onLanded();
      });
      return;
    }
    motion.addListener(() {
      if (!hit && motion.value >= .61) {
        hit = true;
        widget.onImpact?.call();
      }
    });
    motion.forward().then((_) {
      if (mounted) widget.onLanded();
    });
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: RepaintBoundary(
          child: CustomPaint(
              painter: _Cube(widget.result, motion, widget.origin, widget.skin),
              child: const SizedBox.expand())));
}

class _Cube extends CustomPainter {
  final Offset? origin;
  final int result;
  final Animation<double> motion;
  final List<Color>? skin;
  _Cube(this.result, this.motion, this.origin, this.skin)
      : super(repaint: motion);
  static const spots = <List<int>>[
    [],
    [4],
    [0, 8],
    [0, 4, 8],
    [0, 2, 6, 8],
    [0, 2, 4, 6, 8],
    [0, 2, 3, 5, 6, 8]
  ];
  @override
  void paint(Canvas c, Size s) {
    final t = motion.value;
    final scale = min(42.0, s.shortestSide * .094);
    final fall = min(1.0, t / .61);
    final b = t < .61
        ? 0.0
        : t < .85
            ? 0.48 * sin(pi * (t - .61) / .24)
            : .13 * sin(pi * (t - .85) / .15);
    final start = origin ?? Offset(0, 0);
    final center = s.center(Offset.zero);
    final target = Offset.lerp(
        start, center, Curves.easeOutCubic.transform(min(1.0, t / .67)))!;
    final height = sin(pi * fall) * .88 + b * .55;
    final x = target.dx;
    final floor = target.dy + scale * .87;
    final y = target.dy - scale * height;
    c.drawOval(
        Rect.fromCenter(
            center: Offset(x, floor),
            width: scale * (1.54 + height * .22),
            height: scale * .39),
        Paint()
          ..color = Color.fromARGB((105 / (1 + height)).round(), 3, 17, 62)
          ..maskFilter =
              MaskFilter.blur(BlurStyle.normal, scale * (.07 + height * .07)));
    final phase = 1 - Curves.easeOut.transform(min(1.0, t / .73));
    final a = phase * 2 * pi + .18 + b * .20;
    final h = phase * 4 * pi;
    final z = phase * pi * .55;
    final ca = cos(a),
        sa = sin(a),
        ch = cos(h),
        sh = sin(h),
        cz = cos(z),
        sz = sin(z);
    _V rot(_V v) {
      final (i, j, k) = v;
      final yy = j * ca - k * sa, zz = j * sa + k * ca;
      final xx = i * ch + zz * sh;
      return (xx * cz - yy * sz, xx * sz + yy * cz, zz * ch - i * sh);
    }

    Offset project(_V v) {
      final f = scale * 5 / (7 - v.$3);
      return Offset(x + v.$1 * f, y + v.$2 * f);
    }

    // Front, back, right, left, bottom, top. Opposite faces add to seven.
    const orientation = [
      [1, 6, 3, 4, 5, 2],
      [2, 5, 3, 4, 1, 6],
      [3, 4, 6, 1, 5, 2],
      [4, 3, 1, 6, 5, 2],
      [5, 2, 3, 4, 6, 1],
      [6, 1, 4, 3, 5, 2]
    ];
    final values = orientation[result - 1];
    const axes = <_V>[
      (0, 0, 1),
      (0, 0, -1),
      (1, 0, 0),
      (-1, 0, 0),
      (0, 1, 0),
      (0, -1, 0)
    ];
    for (var i = 0; i < 6; i++) {
      final normal = rot(axes[i]);
      if (normal.$3 <= 1 / 7) continue;
      Offset point(double u, double v) => project(rot(switch (i) {
            0 => (u, v, 1.0),
            1 => (-u, v, -1.0),
            2 => (1.0, v, -u),
            3 => (-1.0, v, u),
            4 => (u, 1.0, -v),
            _ => (u, -1.0, v)
          }));
      Path shape(double u, double v, double radius, double round) {
        final path = Path();
        for (var k = 0; k < 4; k++) {
          final cx = u + (k == 0 || k == 3 ? 1 : -1) * (radius - round);
          final cy = v + (k < 2 ? 1 : -1) * (radius - round);
          for (var q = 0; q <= 5; q++) {
            final theta = (k + q / 5) * pi / 2;
            final p = point(cx + round * cos(theta), cy + round * sin(theta));
            if (k == 0 && q == 0) {
              path.moveTo(p.dx, p.dy);
            } else {
              path.lineTo(p.dx, p.dy);
            }
          }
        }
        return path..close();
      }

      final light = (.35 + .54 * normal.$3 - .37 * normal.$2 - .22 * normal.$1)
          .clamp(0.0, 1.0)
          .toDouble();
      final base = Color.lerp(skin?.first ?? const Color(0xff8098cc),
          skin?[1] ?? Colors.white, light)!;
      final face = shape(0, 0, 1, .11);
      c.drawPath(
          face,
          Paint()
            ..shader = LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(base, skin?.last ?? Colors.white, .65)!,
                  base,
                  Color.lerp(base, skin?.first ?? const Color(0xff607bac), .65)!
                ]).createShader(face.getBounds()));
      c.drawPath(
          face,
          Paint()
            ..color =
                skin?.last ?? Color.lerp(base, const Color(0xff6179a8), .21)!
            ..style = PaintingStyle.stroke
            ..strokeWidth = scale * .032
            ..strokeJoin = StrokeJoin.round);
      if (skin != null) {
        final trim = Paint()
          ..color = skin!.last.withValues(alpha: .68)
          ..style = PaintingStyle.stroke
          ..strokeWidth = scale * .014;
        c.drawPath(shape(0, 0, .90, .16), trim);
        if (skin!.last == const Color(0xffffd562)) {
          for (final u in [-.8, .8]) {
            for (final v in [-.8, .8]) {
              c.drawPath(shape(u, v, .058, .015), Paint()..color = skin!.last);
            }
          }
        }
      }
      for (final index in spots[values[i]]) {
        final u = (index % 3 - 1) * .54, v = (index ~/ 3 - 1) * .54;
        c.drawPath(
            shape(u, v + .021, .174, .174), Paint()..color = Colors.white70);
        final pip = shape(u, v, .161, .161);
        final tone = skin != null
            ? skin!.last
            : values[i] == 1
                ? const Color(0xffcf172b)
                : const Color(0xff081739);
        c.drawPath(
            pip,
            Paint()
              ..shader = LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [tone, Color.lerp(tone, Colors.white, .22)!])
                  .createShader(pip.getBounds()));
      }
    }
  }

  @override
  bool shouldRepaint(_Cube old) =>
      old.skin != skin ||
      old.origin != origin ||
      old.result != result ||
      old.motion != motion;
}
