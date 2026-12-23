import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/features/gameplay/domain/rules.dart';
import 'package:ludo_azurium/features/gameplay/presentation/art.dart';

void main() {
  test('Tolak guliran ganda dan giliran yang salah', () {
    final game = MatchState(2, false);
    for (final n in [0, 7]) {
      expect(() => game.roll(n), throwsStateError);
    }
    game.roll(6);
    expect(() => game.roll(6), throwsStateError);
    expect(() => game.move(4), throwsStateError);
    expect(game.pending, 6);
  });
  test('Validasi versi, jangkauan dan data lama', () {
    final data = MatchState(3, false).data()..remove('version');
    expect(MatchState.load(data).count, 3);
    for (final patch in [
      {'version': 2},
      {'turn': 3},
      {
        'pos': [-1],
      },
      {'pending': 1},
      {'last': 7},
      {'pos': List.filled(12, 48)},
    ]) {
      expect(() => MatchState.load({...data, ...patch}), throwsFormatException);
    }
    expect(() => MatchState(5, true), throwsArgumentError);
  });
  test('Duel diagonal dan lintasan sesuai gambar', () {
    expect(MatchState(2, true).team(4), 2);
    for (var t = 0; t < 4; t++) {
      final route = List.generate(48, (p) => slot(t, 0, p));
      expect(route.toSet(), hasLength(48));
      for (final item in {
        0: const Offset(1.5, 5.5),
        42: const Offset(.5, 6.5),
        43: const Offset(1.5, 6.5),
        47: const Offset(5.5, 6.5)
      }.entries) {
        var point = item.value;
        for (int i = 0; i < t; i++) {
          point = Offset(13 - point.dy, point.dx);
        }
        expect(slot(t, 0, item.key, size: 260), point * 20);
      }
      for (var i = 1; i < route.length; i++) {
        expect((route[i] - route[i - 1]).distance, lessThan(77));
      }
    }
  });
  test('Tumpukan lawan tertendang dan simpanan lama bisa dipulihkan', () {
    final g = MatchState(4, false);
    g.pos[0] = 10;
    g.pos[4] = g.pos[5] = 1;
    g.roll(2);
    final restored = MatchState.load(g.data())..move(0);
    expect(restored.pos.sublist(4, 6), [-1, -1]);
    expect(restored.turn, 0);
    g.pos[0] = 12;
    g.pending = 0;
    g.turn = 1;
    final saved = MatchState.load(g.data());
    expect(saved.cell(0, saved.pos[0]), saved.cell(4, saved.pos[4]));
    saved.roll(1);
    saved.move(4);
    expect(saved.pos[0], 12);
    expect(saved.pos.sublist(4, 6), [2, 1]);
  });
}
