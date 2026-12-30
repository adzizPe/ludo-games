import 'dart:convert';
import 'package:azurium_ui/azurium_ui.dart' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/features/gameplay/domain/rules.dart';
import 'game_widget_test.dart' show action, FakeAudio;
import 'recovery_test.dart' show launch;

Future<void> press(WidgetTester tester, String title) async {
  final button = action(title);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

class RecordingAudio extends FakeAudio {
  bool disposed = false;
  int stops = 0;
  @override
  Future<void> silence() async {
    stops++;
  }

  @override
  void dispose() {
    disposed = true;
  }
}

void main() {
  testWidgets('Menu music continues through settings and help', (tester) async {
    final audio = FakeAudio();
    await launch(tester, {}, audio: audio);
    await press(tester, 'Pengaturan');
    await press(tester, 'Bantuan');
    await press(tester, 'Mengerti');
    await press(tester, '×');
    expect(audio.events.where((e) => e == 'terrace'), hasLength(1));
    expect(audio.events, isNot(contains(null)));
  });
  testWidgets('Help and menu replace the previous view on the first frame',
      (tester) async {
    await launch(tester, {});
    await press(tester, 'Pengaturan');
    await tester.ensureVisible(action('Bantuan'));
    await tester.tap(action('Bantuan'));
    await tester.pump();
    expect(find.text('Cara bermain'), findsOneWidget);
    expect(find.text('Musik'), findsNothing);
    expect(
        find.descendant(
            of: action('Mengerti'), matching: find.byIcon(Icons.check_rounded)),
        findsNothing);
    await tester.ensureVisible(action('Mengerti'));
    await tester.tap(action('Mengerti'));
    await tester.pump();
    expect(find.text('Musik'), findsOneWidget);
    expect(find.text('Cara bermain'), findsNothing);
    await tester.tap(action('×'));
    await tester.pump();
    expect(action('Mulai').hitTestable(), findsOneWidget);
    expect(find.text('Musik'), findsNothing);
  });
  testWidgets('Two players keep blue at bottom and use direct pawn selection',
      (tester) async {
    final game = MatchState(2, false)..roll(6);
    await launch(tester, {'match': jsonEncode(game.data())});
    await press(tester, 'Lanjutkan');
    final middle = tester.getCenter(find.byType(ui.IslandBoard)).dy;
    expect(tester.getCenter(find.text('Pemain 1')).dy, greaterThan(middle));
    expect(tester.getCenter(find.text('Pemain 2')).dy, lessThan(middle));
    for (var i = 0; i < 4; i++) {
      expect(tester.getCenter(action('Pion $i')).dy, greaterThan(middle));
      expect(find.text('P${i + 1}'), findsNothing);
    }
    await tester.tap(action('Pion 2'));
    await tester.pump();
    expect(find.text('Pion keluar'), findsNothing);
    await tester.pump(const Duration(milliseconds: 240));
    await tester.pump(const Duration(milliseconds: 420));
    await tester.pumpAndSettle();
    expect(tester.getCenter(action('Lempar dadu')).dy, greaterThan(middle));
    await tester.tap(action('Lempar dadu'));
    await tester.pump();
    expect(find.text('Dadu berputar…'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('Start, pause, confirm and return keep one click per action',
      (tester) async {
    final audio = FakeAudio();
    final prefs = await launch(tester, {}, audio: audio);
    var clicks = 0;
    for (final name in [
      'Mulai',
      'Mabar satu HP',
      '3P',
      'Mulai bermain',
      'Jeda',
      'Simpan & keluar',
      'Batal',
      'Jeda',
      'Lanjutkan',
      'Pengaturan',
      'Simpan & keluar',
      'Simpan & keluar'
    ]) {
      if (name == 'Jeda') {
        expect(action('Jeda'), findsNothing);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      } else {
        await press(tester, name);
      }
      expect(audio.events.where((e) => e == 'tap'), hasLength(++clicks));
    }
    expect(action('Lanjutkan'), findsOneWidget);
    expect(jsonDecode(prefs.getString('match')!)['count'], 3);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Keluar game?'), findsOneWidget);
    await press(tester, 'Kembali');
    expect(action('Lanjutkan'), findsOneWidget);
  });

  testWidgets('Stacked pieces use direct taps with system motion disabled',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final game = MatchState(2, false);
    game.pos[0] = game.pos[1] = 0;
    final audio = FakeAudio();
    final prefs =
        await launch(tester, {'match': jsonEncode(game.data())}, audio: audio);
    await press(tester, 'Lanjutkan');
    await tester.tap(action('Lempar dadu'));
    await tester.pump();
    expect(find.byType(ui.DiceFlight), findsNothing);
    await tester.pump(const Duration(milliseconds: 410));
    expect(audio.events.where((e) => e == 'dice'), hasLength(1));
    expect(action('Pion 0'), findsOneWidget);
    expect(action('Pion 1'), findsOneWidget);
    expect(action('Pion 0').hitTestable(), findsOneWidget);
    expect(action('Pion 1').hitTestable(), findsOneWidget);
    expect(tester.getCenter(action('Pion 0')),
        isNot(tester.getCenter(action('Pion 1'))));
    await tester.tap(action('Pion 1'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    expect(jsonDecode(prefs.getString('match')!)['pos'].take(2), [0, 6]);
  });
  for (final size in const [
    Size(320, 480),
    Size(320, 568),
    Size(360, 640),
    Size(360, 800),
    Size(375, 812),
    Size(390, 844),
    Size(412, 915),
    Size(430, 932),
    Size(800, 1280),
  ]) {
    testWidgets('Settings, help and pawn controls at $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.view.resetPadding();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      final game = MatchState(4, false)..roll(6);
      await launch(tester, {'match': jsonEncode(game.data())});
      await press(tester, 'Pengaturan');
      expect(find.text('Musik'), findsOneWidget);
      await press(tester, 'Bantuan');
      expect(find.text('Cara bermain'), findsOneWidget);
      await press(tester, 'Mengerti');
      await press(tester, '×');
      await press(tester, 'Lanjutkan');
      final target = action('Pion 3');
      expect(tester.getSize(target).shortestSide, greaterThanOrEqualTo(48));
      expect(target.hitTestable(), findsOneWidget);
      expect(tester.getSemantics(target).label, contains('Pion 4 Biru'));
      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(action('Lempar dadu'), findsOneWidget);
    });
  }
  testWidgets(
    'Settings persist, pause stops effects and disposal releases audio',
    (tester) async {
      final audio = RecordingAudio();
      final prefs = await launch(tester, {}, audio: audio);
      await press(tester, 'Pengaturan');
      await tester.tap(find.byType(Slider).first);
      await tester.pump(const Duration(milliseconds: 120));
      expect(prefs.getDouble('musicVolume'), isNull);
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pumpAndSettle();
      expect(prefs.getDouble('musicVolume'), closeTo(.5, .1));
      expect(find.text('Kurangi gerakan'), findsNothing);
      expect(find.text('Getaran'), findsNothing);
      await press(tester, 'Matikan Musik');
      await press(tester, 'Matikan Efek suara');
      expect(find.byType(ui.PlayerChoices), findsNothing);
      expect(prefs.getBool('music'), isFalse);
      expect(prefs.getBool('sound'), isFalse);
      expect(prefs.containsKey('players'), isFalse);
      expect(prefs.containsKey('reduceMotion'), isFalse);
      expect(prefs.containsKey('vibration'), isFalse);
      expect(audio.stops, 1);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(audio.stops, 2);
      expect(audio.events.last, isNull);
      await press(tester, '×');
      await press(tester, 'Pengaturan');
      expect(action('Aktifkan Efek suara'), findsOneWidget);
      await press(tester, 'Aktifkan Musik');
      expect(tester.widget<Slider>(find.byType(Slider).first).value,
          closeTo(.5, .1));
      await tester.pumpWidget(const SizedBox());
      expect(audio.disposed, isTrue);
    },
  );
  testWidgets('Each local mode remembers only confirmed player counts',
      (tester) async {
    final prefs = await launch(tester, {'players': 3});
    await press(tester, 'Vs Komputer');
    expect(
        tester.widget<ui.PlayerChoices>(find.byType(ui.PlayerChoices)).players,
        3);
    await press(tester, '4P');
    await press(tester, 'Mulai bermain');
    expect(prefs.getInt('cpuPlayers'), 4);
    await press(tester, 'Kembali');
    await press(tester, 'Mabar');
    expect(
        tester.widget<ui.PlayerChoices>(find.byType(ui.PlayerChoices)).players,
        3);
    await press(tester, '2P');
    await press(tester, 'Mulai baru');
    expect(prefs.getInt('localPlayers'), 2);
    await press(tester, 'Kembali');
    await press(tester, 'Vs Komputer');
    expect(
        tester.widget<ui.PlayerChoices>(find.byType(ui.PlayerChoices)).players,
        4);
    await press(tester, '3P');
    await press(tester, 'Batal');
    expect(prefs.getInt('cpuPlayers'), 4);
    expect(jsonDecode(prefs.getString('match')!)['count'], 2);
  });
  testWidgets('Online fallback and explicit reset confirmation', (
    tester,
  ) async {
    final prefs = await launch(tester, {});
    await press(tester, 'Main Online');
    expect(find.text('Alamat server'), findsNothing);
    expect(find.text('Main cepat'), findsOneWidget);
    expect(find.text('Buat room'), findsOneWidget);
    expect(find.text('Gabung room'), findsOneWidget);
    await press(tester, 'Mabar satu HP');
    await press(tester, '2P');
    await press(tester, 'Mulai bermain');
    await press(tester, 'Pengaturan');
    expect(find.byType(ui.PlayerChoices), findsNothing);
    await press(tester, 'Reset');
    await press(tester, '3P');
    await press(tester, 'Batal');
    expect(jsonDecode(prefs.getString('match')!)['count'], 2);
    await press(tester, 'Pengaturan');
    await press(tester, 'Reset');
    await press(tester, '3P');
    await press(tester, 'Mulai baru');
    expect(jsonDecode(prefs.getString('match')!)['count'], 3);
    await press(tester, 'Kembali');
    await press(tester, 'Vs Komputer');
    await press(tester, '4P');
    await press(tester, 'Mulai baru');
    expect(jsonDecode(prefs.getString('match')!)['count'], 4);
    expect(jsonDecode(prefs.getString('match')!)['cpu'], true);
  });
  testWidgets('Win clears save and rematch starts fresh', (tester) async {
    final game = MatchState(2, false);
    game.pos.setRange(0, 4, [47, 47, 47, 46]);
    game.roll(1);
    final audio = FakeAudio();
    final prefs =
        await launch(tester, {'match': jsonEncode(game.data())}, audio: audio);
    await press(tester, 'Lanjutkan');
    for (var i = 0; i < 3; i++) {
      expect(find.byKey(ValueKey('finished-$i')), findsOneWidget);
    }
    await tester.tap(action('Pion 3'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.text('Biru menang!'), findsOneWidget);
    expect(audio.events.where((e) => e == 'victory'), hasLength(1));
    expect(find.image(const AssetImage('assets/Piala.png')), findsOneWidget);
    expect(find.image(const AssetImage('assets/confetti-loop.webp')),
        findsOneWidget);
    expect(prefs.containsKey('match'), isFalse);
    await press(tester, 'Main lagi');
    expect(jsonDecode(prefs.getString('match')!)['pos'], List.filled(8, -1));
  });
}
