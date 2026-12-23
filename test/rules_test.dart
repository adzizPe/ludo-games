import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/features/gameplay/domain/rules.dart';

void main() {
  test('Keluar, bonus dan lanjutkan', () {
    final g = MatchState(2, true)..roll(6);
    final h = MatchState.load(g.data())..move(0);
    expect(h.pos.first, 0);
    expect(h.turn, 0);
    h.roll(3);
    h.move(0);
    expect(h.turn, 1);
    expect(h.bot, isTrue);
  });
  test('Only starts and stars protect opponents', () {
    for (final p in [0, 1, 9]) {
      final g = MatchState(4, false);
      g.pos[0] = 10 + p;
      g.pos[4] = p;
      g.roll(1);
      g.move(0);
      expect(g.pos[4], p == 1 ? -1 : p);
      expect(g.cell(0, g.pos[0]), g.cell(4, p));
      expect(g.turn, p == 1 ? 0 : 1);
    }
  });
  test('Harus pas', () {
    final g = MatchState(2, false);
    g.pos.setRange(0, 4, [47, 47, 47, 46]);
    g.roll(2);
    expect(g.turn, 1);
    g.roll(1);
    g.roll(1);
    g.move(3);
    expect(g.won, isTrue);
  });
  test('Simulasi sampai menang', () {
    final r = Random(33);
    for (int n = 2; n <= 4; n++) {
      for (int k = 0; k < 30; k++) {
        final g = MatchState(n, true);
        for (int t = 0; t < 5000 && !g.won; t++) {
          g.roll(1 + r.nextInt(6));
          if (g.pending != 0) g.move(g.best());
        }
        expect(g.won, isTrue);
      }
    }
  });
}
