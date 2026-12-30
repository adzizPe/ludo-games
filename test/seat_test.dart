import 'package:azurium_ui/azurium_ui.dart' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/main.dart';
import 'package:ludo_azurium/features/gameplay/domain/rules.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_widget_test.dart' show FakeAudio, action;
import 'layout_test.dart' show press;
import 'table_fixture.dart';

void main() {
  for (int count = 2; count <= 4; count++) {
    for (int viewer = 0; viewer < count; viewer++) {
      testWidgets('Online $count players seat $viewer faces own die',
          (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        late TableFixture room;
        await tester.pumpWidget(MaterialApp(
            home: Game(prefs,
                audio: FakeAudio(),
                createRoom: (a, b, c) => room = TableFixture(a, b, c))));
        await tester.pump(const Duration(seconds: 2));
        await press(tester, 'Main Online');
        final game = MatchState(count, false)..turn = viewer;
        room.show(game, viewer);
        await tester.pumpAndSettle();
        final board = find.byType(ui.IslandBoard);
        final middle = tester.getCenter(board);
        final rotation = (2 - game.team(viewer * 4)) % 4;
        expect(tester.widget<ui.IslandBoard>(board).quarterTurns, rotation);
        for (int i = 0; i < count; i++) {
          final center = tester.getCenter(find.text('Pemain ${i + 1}'));
          final corner = (game.team(i * 4) + rotation) % 4;
          expect(center.dy > middle.dy, corner >= 2);
          expect(center.dx > middle.dx, corner == 1 || corner == 2);
        }
        final die = action('Lempar dadu');
        expect(tester.getCenter(die).dy, greaterThan(middle.dy));
        expect(tester.getCenter(die).dx, greaterThan(middle.dx));
        await tester.tap(die);
        await tester.pump();
        expect(room.sent, [-1]);
        game.roll(6);
        room.show(game, viewer, roll: 6);
        await tester.pump();
        final flight = tester.widget<ui.DiceFlight>(find.byType(ui.DiceFlight));
        expect(
            flight.origin!.dy, greaterThan(tester.getSize(board).height - 12));
        await tester.pump(const Duration(milliseconds: 1600));
        await tester.pumpAndSettle();
        for (int p = viewer * 4; p < viewer * 4 + 4; p++) {
          final center = tester.getCenter(action('Pion $p'));
          expect(center.dx, greaterThan(middle.dx));
          expect(center.dy, greaterThan(middle.dy));
        }
        await tester.tap(action('Pion ${viewer * 4}'));
        expect(room.sent, [-1, viewer * 4]);
        final opponent = (viewer + 1) % count;
        final next = MatchState(count, false)..turn = opponent;
        room.show(next, viewer);
        await tester.pumpAndSettle();
        expect(tester.widget<ui.IslandBoard>(board).quarterTurns, rotation);
        expect(action('Lempar dadu'), findsNothing);
        final remoteCard =
            tester.getCenter(find.text('Pemain ${opponent + 1}'));
        next.roll(6);
        room.show(next, viewer, roll: 6);
        await tester.pump();
        final origin =
            tester.widget<ui.DiceFlight>(find.byType(ui.DiceFlight)).origin!;
        expect(origin.dy < 0, remoteCard.dy < middle.dy);
        expect(origin.dx > tester.getSize(board).width / 2 - 6,
            remoteCard.dx > middle.dx);
        expect(prefs.containsKey('match'), false);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
