import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/core/audio/game_audio.dart';
import 'package:ludo_azurium/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAudio implements GameAudio {
  final events = <String?>[];
  @override
  Future<void> scene(String? track) async {
    events.add(track);
  }

  @override
  Future<void> play(String cue) async {
    events.add(cue);
  }

  @override
  Future<void> silence() async {}
  @override
  void dispose() {}
}

class Six implements Random {
  @override
  int nextInt(int max) => max - 1;
  @override
  double nextDouble() => .99;
  @override
  bool nextBool() => true;
}

Finder action(String text) => find.byKey(ValueKey('action-$text'));
void main() {
  for (final reduced in [false, true]) {
    testWidgets('Original splash uses loading dots, reduced motion = $reduced',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(MaterialApp(
          home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: Game(prefs, audio: FakeAudio()))));
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.image(const AssetImage('assets/images/splash.webp')),
          findsWidgets);
      expect(find.text('Memuat...'), findsOneWidget);
      final dots = find.byKey(const ValueKey('loading-dots'));
      double angle() => tester.widget<RotationTransition>(dots).turns.value;
      final start = angle();
      await tester.pump(const Duration(milliseconds: 250));
      expect(angle(), reduced ? equals(start) : greaterThan(start));
      await tester.pump(const Duration(milliseconds: 400));
      expect(action('Mulai'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(dots, findsNothing);
      expect(action('Mulai'), findsOneWidget);
    });
  }
  testWidgets('Dadu 6, pilih pion, simpan, kembali dan lanjutkan', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final audio = FakeAudio();
    await tester.pumpWidget(
      MaterialApp(
        home: Game(prefs, audio: audio, random: Six()),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(action('Mabar'));
    await tester.pumpAndSettle();
    await tester.tap(action('Mulai bermain'));
    await tester.pump();
    expect(action('Lempar sekarang'), findsNothing);
    expect(find.byKey(const ValueKey('roll-bubble')), findsOneWidget);
    await tester.tap(action('Lempar dadu'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    for (var i = 0; i < 4; i++) {
      expect(action('Pion $i'), findsOneWidget);
    }
    await tester.tap(action('Pion 0'));
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pump(const Duration(seconds: 1));
    expect(jsonDecode(prefs.getString('match')!)['pos'][0], 0);
    await tester.tap(action('Kembali'));
    await tester.pump();
    await tester.tap(action('Lanjutkan'));
    await tester.pumpAndSettle();
    expect(action('Lempar dadu'), findsOneWidget);
    expect(
      audio.events,
      containsAllInOrder([
        'terrace',
        'table',
        'dice',
        'step',
        'six',
        'terrace',
        'table',
      ]),
    );
  });
  testWidgets('Simpanan rusak tidak tertimpa', (tester) async {
    SharedPreferences.setMockInitialValues({'match': 'rusak'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(MaterialApp(home: Game(prefs, audio: FakeAudio())));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(action('Lanjutkan'));
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat'), findsOneWidget);
    expect(prefs.getString('match'), 'rusak');
  });
}
