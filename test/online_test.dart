import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/features/gameplay/application/turn_controller.dart';
import 'package:ludo_azurium/features/gameplay/domain/rules.dart';

void main() {
  testWidgets(
      'Online turn awaits server, ignores other seats and preserves offline saves',
      (tester) async {
    final sent = <int>[];
    final t =
        TurnController(Random(1), (_) {}, (_) => fail('offline save changed'))
          ..send = sent.add
          ..seat = 1
          ..connected = true
          ..reduced = true
          ..start(MatchState(2, false));
    t.human();
    expect(sent, isEmpty);
    t.replay({'roll': 6});
    expect(t.game.pending, 6);
    t.select(0);
    expect(sent, isEmpty);
    t.replay({'pawn': 0});
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(t.game.pos[0], 0);
    t.replay({'roll': 2});
    t.replay({'pawn': 0});
    await tester.pump(const Duration(milliseconds: 100));
    expect(t.canRoll, true);
    await tester.pump(const Duration(seconds: 31));
    expect(sent, isEmpty);
    t.human();
    expect(sent, [-1]);
    expect(t.game.pending, 0);
    t.replay({'roll': 6});
    t.select(5);
    expect(sent, [-1, 5]);
    expect(t.game.pos[5], -1);
    t.dispose();
  });
  test('Only online snapshot accepts a completed game', () {
    final data = (MatchState(2, false)..pos.fillRange(0, 4, 47)).data();
    expect(() => MatchState.load(data), throwsFormatException);
    expect(MatchState.load(data, allowWinner: true).won, true);
  });
}
