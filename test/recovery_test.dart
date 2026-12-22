import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/features/gameplay/domain/rules.dart';
import 'package:ludo_azurium/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_widget_test.dart' show FakeAudio, Six, action;

Future<SharedPreferences> launch(
  WidgetTester tester,
  Map<String, Object> data, {
  FakeAudio? audio,
}) async {
  SharedPreferences.setMockInitialValues(data);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    MaterialApp(
      home: Game(prefs, audio: audio ?? FakeAudio(), random: Six()),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
  return prefs;
}

void main() {
  test('Invalid types, versions and impossible mixed stacks are rejected', () {
    final data = MatchState(2, false).data();
    for (final patch in [
      {'version': null},
      {'version': 1.0},
      {'cpu': 0},
      {'turn': '0'},
      {
        'pos': [1, -1, -1, -1, 23, -1, -1, -1],
      },
      {
        'pos': [1, -1, -1, -1, '23', -1, -1, -1],
      },
    ]) {
      expect(() => MatchState.load({...data, ...patch}), throwsFormatException);
    }
  });
  test('Saved positions are isolated from future moves', () {
    final game = MatchState(2, false)..roll(6);
    final snapshot = game.data();
    game.move(0);
    expect(MatchState.load(snapshot).pos.first, -1);
  });
  testWidgets('Wrong preference types still allow reaching the menu', (
    tester,
  ) async {
    await launch(tester, {'music': 42, 'sound': 'yes', 'players': false});
    expect(action('Mulai'), findsOneWidget);
  });
  testWidgets('Background freezes an in-flight move, resume commits once', (
    tester,
  ) async {
    final game = MatchState(2, false)..roll(6);
    final prefs = await launch(tester, {'match': jsonEncode(game.data())});
    await tester.tap(action('Lanjutkan'));
    await tester.pumpAndSettle();
    await tester.tap(action('Pintasan pion 0'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 1));
    final pending = jsonDecode(prefs.getString('match')!)['pending'];
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    for (int i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(pending, 6);
    expect(jsonDecode(prefs.getString('match')!)['pos'][0], 0);
    expect(action('Lempar dadu'), findsOneWidget);
  });
}
