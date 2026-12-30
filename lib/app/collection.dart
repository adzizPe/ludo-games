import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../features/gameplay/presentation/art.dart';

const prices = [0, 80, 100, 150, 200, 300, 50, 75, 100, 150, 200];
const itemNames = [
  'Klasik',
  'Bara',
  'Safir',
  'Giok',
  'Nebula',
  'Mahkota',
  'Teluk Fajar',
  'Hutan Giok',
  'Senja Sakura',
  'Aurora',
  'Gerhana'
];

class Wallet {
  final SharedPreferences prefs;
  final void Function(Future<bool> Function()) save;
  static const key = 'collection.v1';
  int coins = 0, owned = 0, die = 0, bg = 0, seconds = 0, claimed = 0, day = 0;
  Wallet(this.prefs, this.save) {
    final v = switch (prefs.get(key)) {
      List<String> data when data.length == 7 =>
        data.map(int.tryParse).whereType<int>().toList(),
      _ => null
    };
    if (v != null &&
        v.length == 7 &&
        v.every((n) => n >= 0) &&
        v[2] <= 5 &&
        v[3] <= 5 &&
        v[4] <= 1800) {
      coins = v[0];
      owned = v[1];
      die = v[2];
      bg = v[3];
      seconds = v[4];
      claimed = v[5];
      day = v[6];
    }
    resetDay();
  }
  void flush() {
    final data = [coins, owned, die, bg, seconds, claimed, day]
        .map((n) => n.toString())
        .toList();
    save(() => prefs.setStringList(key, data));
  }

  bool resetDay() {
    final d = DateTime.now();
    final today = d.year * 10000 + d.month * 100 + d.day;
    if (day >= today) return false;
    day = today;
    seconds = claimed = 0;
    return true;
  }

  bool tick(bool active) {
    final reset = resetDay();
    if (!active || seconds >= 1800) return reset;
    seconds++;
    if (seconds == 1800) coins += 8;
    if (seconds % 15 == 0) flush();
    return seconds == 1800 || reset;
  }

  bool complete(int n) => claimed & (1 << n) != 0;
  void earn(int n) {
    resetDay();
    if (n < 1 || n > 3 || complete(n)) return;
    claimed |= 1 << n;
    coins += n;
    flush();
  }

  bool has(int i) => i == 0 || owned & (1 << i) != 0;
  bool buy(int i) {
    if (i <= 0 || i >= prices.length || has(i) || coins < prices[i])
      return false;
    coins -= prices[i];
    owned |= 1 << i;
    flush();
    return true;
  }

  bool equip(int i, {bool scene = false}) {
    if (i < 0 || i >= prices.length || !has(i)) return false;
    if (i > 5 || scene && i == 0) {
      bg = i == 0 ? 0 : i - 5;
    } else {
      die = i;
    }
    flush();
    return true;
  }
}

const skins = [
  <Color>[],
  [Color(0xff660a28), Color(0xffee391b), Color(0xffffebad)],
  [Color(0xff102482), Color(0xff1377d7), Color(0xffafffff)],
  [Color(0xff013a40), Color(0xff038765), Color(0xfff6ffca)],
  [Color(0xff2b1259), Color(0xff9326b7), Color(0xffffccfa)],
  [Color(0xff090d2e), Color(0xff44347c), Color(0xffffd562)]
];
Widget skinDie(int id, int face) {
  if (id == 0) return CustomPaint(painter: CardDie(face));
  final c = skins[id];
  return DecoratedBox(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: c.last, width: id == 5 ? 2 : 1),
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [c.last, c[1], c.first, c[1]],
              stops: const [0, .23, .78, 1])),
      child: CustomPaint(painter: CardDie(face, c.last, id)));
}

class Vista extends CustomPainter {
  final int id;
  Vista(this.id);
  @override
  void paint(Canvas c, Size s) {
    final colors = const [
      [0xff03478b, 0xff39cde6, 0xffffd684, 0xff057594, 0xff023465],
      [0xff002f49, 0xff048374, 0xffccf78b, 0xff09554d, 0xff012737],
      [0xff3d205c, 0xffde598b, 0xffffcc96, 0xff73366b, 0xff281746],
      [0xff050a36, 0xff1546a7, 0xff3febca, 0xff13226c, 0xff070629],
      [0xff0e0628, 0xff76204a, 0xffffa236, 0xff461a51, 0xff100926]
    ][id - 1]
        .map(Color.new)
        .toList();
    final r = Random(id);
    final w = s.width, h = s.height, p = Paint();
    c.drawRect(
        Offset.zero & s,
        p
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colors)
              .createShader(Offset.zero & s));
    final sun = Offset(w * .76, h * .255);
    c.drawCircle(
        sun,
        w * .38,
        p
          ..shader =
              const RadialGradient(colors: [Colors.white70, Colors.transparent])
                  .createShader(Rect.fromCircle(center: sun, radius: w * .38)));
    p.shader = null;
    c.drawCircle(sun, w * .114, p..color = const Color(0xffffefad));
    if (id == 5) c.drawCircle(sun, w * .105, p..color = colors.first);
    for (int i = 0; i < 95; i++) {
      final x = r.nextDouble() * w, y = r.nextDouble() * h;
      c.drawCircle(Offset(x, y), w * (.001 + r.nextDouble() * .004),
          p..color = Colors.white54);
    }
    if (id == 4) {
      for (int i = 0; i < 60; i++) {
        final x = w * i / 60, y = h * (.12 + .06 * sin(i / 10));
        c.drawRect(
            Rect.fromLTWH(x, y - h * .18, w / 60, h * .18),
            p
              ..shader = const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0x882effb4)])
                  .createShader(
                      Rect.fromLTWH(x, y - h * .18, w / 60, h * .18)));
      }
      p.shader = null;
    }
    for (int layer = 0; layer < 3; layer++) {
      final path = Path()..moveTo(0, h);
      for (int j = 0; j <= 16; j++) {
        final x = w * j / 16,
            y = h * (.29 + layer * .105 + r.nextDouble() * .085);
        path.lineTo(x, y);
      }
      path.lineTo(w, h);
      c.drawPath(
          path, p..color = Color.lerp(colors[3], colors.last, layer * .46)!);
    }
    if (id == 1 || id == 5) {
      c.drawRect(
          Rect.fromLTWH(0, h * .68, w, h * .32),
          p
            ..shader = LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [colors[1], colors.last])
                .createShader(Offset(0, h * .68) & Size(w, h * .32)));
      p.shader = null;
      for (int i = 0; i < 70; i++) {
        final a = Offset(w * r.nextDouble(), h * (.68 + r.nextDouble() * .32));
        c.drawLine(
            a,
            a + Offset(w * .09, 0),
            p
              ..color = Colors.white24
              ..strokeWidth = h * .002);
      }
    }
    for (int i = 0; i < 75; i++) {
      final x = w * r.nextDouble(), y = h * (.85 + r.nextDouble() * .16);
      if (id == 2 || id == 4) {
        c.drawPath(
            Path()
              ..moveTo(x, y - h * .09)
              ..lineTo(x - w * .05, y)
              ..lineTo(x + w * .05, y)
              ..close(),
            p..color = colors.last);
      } else if (id == 3) {
        c.drawCircle(
            Offset(x, y),
            w * .075,
            p
              ..color =
                  i.isEven ? const Color(0xffbb468b) : const Color(0xffff94b3));
      }
      c.drawCircle(
          Offset(x, h * r.nextDouble()), w * .004, p..color = colors[2]);
    }
  }

  @override
  bool shouldRepaint(Vista old) => id != old.id;
}
