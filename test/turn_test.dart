import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/features/gameplay/application/turn_controller.dart';
import 'package:ludo_azurium/features/gameplay/domain/rules.dart';
import 'game_widget_test.dart' show Six;

class CountingRandom extends Six {
  int calls = 0;
  @override
  int nextInt(int max) {
    calls++;
    return super.nextInt(max);
  }
}

class One extends Six {
  @override
  int nextInt(int max) => 0;
}

void main() {
  testWidgets('Exact finish after landing with other moves available',
      (tester) async {
    final g = MatchState(2, false)..pos.setRange(0, 4, [46, 10, 9, 0]);
    final t = TurnController(One(), (_) {}, (_) {})
      ..reduced = true
      ..start(g);
    t.human();
    await tester.pump(const Duration(milliseconds: 100));
    expect(t.game.pos.first, 47);
    expect(t.game.turn, 0);
    await tester.pump(const Duration(milliseconds: 500));
    t.dispose();
  });
  test('Last pawn already out advances on any legal roll', () {
    for (int n = 1; n <= 6; n++) {
      final g = MatchState(2, false)
        ..pos.setRange(0, 4, [47, 0, 47, 47])
        ..roll(n);
      expect(g.automaticPawn, 1);
    }
    final home = MatchState(2, false)
      ..pos.setRange(0, 4, [47, -1, 47, 47])
      ..roll(6);
    expect(home.automaticPawn, isNull);
  });
  test('Ties and six stay manual', () {
    for (final n in [1, 6]) {
      final g = MatchState(2, false)
        ..pos.setRange(0, 4, [47 - n, 46, 2, -1])
        ..roll(n);
      expect(g.automaticPawn, isNull);
    }
  });

  testWidgets('Human chooses which pawn leaves and which moves',
      (tester) async {
    for (final positions in [
      [-1, -1, -1, -1],
      [0, 3, -1, -1]
    ]) {
      final state = MatchState(2, false)..pos.setRange(0, 4, positions);
      state.roll(positions.first < 0 ? 6 : 2);
      final turns = TurnController(Six(), (_) {}, (_) {})
        ..reduced = true
        ..start(state);
      await tester.pump(const Duration(seconds: 35));
      expect(state.pos.take(4), positions);
      expect(state.choices, positions.first < 0 ? [0, 1, 2, 3] : [0, 1]);
      turns.select(1);
      await tester.pump(const Duration(milliseconds: 100));
      expect(state.pos[0], positions.first);
      expect(state.pos[1], positions.first < 0 ? 0 : 5);
      turns.dispose();
    }
  });
  testWidgets('Auto roll after 30 active seconds, exactly once',
      (tester) async {
    final random = CountingRandom();
    final turns = TurnController(random, (_) {}, (_) {});
    turns.start(MatchState(2, false));
    await tester.pump(const Duration(seconds: 29));
    expect(random.calls, 0);
    turns.pause(true);
    await tester.pump(const Duration(seconds: 45));
    expect(random.calls, 0);
    turns.pause(false);
    await tester.pump(const Duration(seconds: 1));
    expect(random.calls, 1);
    turns.human();
    expect(random.calls, 1);
    turns.dispose();
  });
  testWidgets(
      'Flight survives pause, rejects stale callbacks and times out safely',
      (tester) async {
    final random = CountingRandom();
    final events = <String>[];
    final turns = TurnController(random, events.add, (_) {});
    turns.start(MatchState(2, false));
    turns.human();
    final id = turns.rollId;
    turns.impact(id - 1);
    turns.land(id - 1);
    expect(events, isEmpty);
    turns.pause(true);
    turns.impact(id);
    await tester.pump(const Duration(seconds: 2));
    expect(turns.game.pending, 0);
    expect(events, isEmpty);
    turns.pause(false);
    await tester.pump();
    turns.land(id);
    turns.impact(id);
    await tester.pump(const Duration(milliseconds: 400));
    expect(events, ['dice']);
    expect(turns.game.pending, 6);
    expect(turns.available, isTrue);
    expect(random.calls, 1);
    turns.dispose();
  });
  testWidgets('An interrupted roll restores the already drawn face',
      (tester) async {
    final dice = CountingRandom();
    late Map<String, dynamic> saved;
    final turns = TurnController(dice, (_) {}, (g) => saved = g.data());
    turns.start(MatchState(2, false));
    turns.human();
    turns.dispose();
    await tester.pump();
    expect(dice.calls, 1);
    expect(MatchState.load(saved).pending, 6);
  });
  testWidgets('Six is selectable as soon as the die lands', (tester) async {
    final turns = TurnController(Six(), (_) {}, (_) {})
      ..start(MatchState(2, false));
    turns.human();
    turns.land(turns.rollId);
    await tester.pump();
    expect(turns.available, isTrue);
    expect(turns.game.choices, [0, 1, 2, 3]);
    turns.dispose();
  });
  testWidgets('Intermediate steps update only the pawn layer', (tester) async {
    final state = MatchState(2, false);
    state.pos[0] = 0;
    state.roll(3);
    final turns = TurnController(Six(), (_) {}, (_) {})..start(state);
    var redraws = 0;
    turns.addListener(() => redraws++);
    turns.select(0);
    for (final step in [1, 2, 3]) {
      expect(turns.step, step);
      expect(redraws, 1);
      await tester.pump(const Duration(milliseconds: 230));
    }
    expect(turns.stepFrames.value, 2);
    expect(state.pos[0], 3);
    expect(redraws, 2);
    turns.dispose();
  });
  testWidgets('Two taps draw once and commit a move once', (tester) async {
    final dice = CountingRandom();
    final saves = <Map<String, dynamic>>[];
    final turns = TurnController(dice, (_) {}, (g) => saves.add(g.data()))
      ..reduced = true;
    turns.start(MatchState(2, false));
    turns.human();
    turns.human();
    await tester.pump(const Duration(seconds: 1));
    turns.select(0);
    turns.select(1);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(dice.calls, 1);
    expect(saves.length, 3);
    expect(turns.game.pos.take(2), [0, -1]);
    turns.dispose();
  });
  testWidgets('Interrupted pending bot turn returns to human', (tester) async {
    final state = MatchState(3, true)..turn = 1;
    state.pos[4] = 42;
    state.roll(1);
    final turns = TurnController(Random(1), (_) {}, (_) {});
    turns.start(MatchState.load(state.data()));
    await tester.pump(const Duration(milliseconds: 200));
    expect(state.pos[4], 42);
    expect(turns.game.pos[4], 42);
    await tester.pump(const Duration(milliseconds: 30));
    expect(turns.game.pos[4], 43);
    for (int i = 0; i < 100 && !turns.canRoll; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(turns.canRoll, isTrue);
    expect(turns.game.turn, 0);
    turns.human();
    turns.dispose();
    await tester.pump(const Duration(seconds: 1));
  });
  test(
    'Bot prefers finish, then capture, and rejects moves without dice',
    () {
      final g = MatchState(4, true);
      expect(g.best, throwsStateError);
      g.pos.setRange(0, 5, [46, 11, 17, 18, 1]);
      g.roll(1);
      expect(g.best(), 0);
      g.pos[0] = 47;
      expect(g.best(), 1);
    },
  );
  test(
    'A six with no legal move preserves turn, private paths never capture',
    () {
      final g = MatchState(3, false);
      g.pos.setRange(0, 4, [42, 43, 44, 45]);
      g.roll(6);
      expect(g.pending, 0);
      expect(g.turn, 0);
      g.roll(1);
      g.move(0);
      expect(g.pos[0], 43);
      expect(g.turn, 1);
      expect(() => g.move(0), throwsStateError);
    },
  );
}
