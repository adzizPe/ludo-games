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
  testWidgets('Start, pause, confirm and return keep one click per action',
      (tester) async {
    final audio = FakeAudio();
    final prefs = await launch(tester, {}, audio: audio);
    var clicks = 0;
    for (final name in [
      'Mulai',
      '3P',
      'Mabar satu HP',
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

  testWidgets('Stacked pieces use shortcuts with system motion disabled',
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
    expect(tester.getCenter(action('Pion 0')),
        isNot(tester.getCenter(action('Pion 1'))));
    await tester.tap(action('Pintasan pion 1'));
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
      final target = action('Pintasan pion 3');
      final rect = Rect.fromPoints(
        tester.getTopLeft(target),
        tester.getBottomRight(target),
      );
      expect(rect.shortestSide, greaterThanOrEqualTo(48));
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
      await press(tester, '4P');
      expect(prefs.getBool('music'), isFalse);
      expect(prefs.getBool('sound'), isFalse);
      expect(prefs.getInt('players'), 4);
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
  testWidgets('Online fallback and explicit reset confirmation', (
    tester,
  ) async {
    final prefs = await launch(tester, {});
    await press(tester, 'Main Online');
    expect(find.textContaining('belum tersedia'), findsOneWidget);
    await press(tester, 'Mabar satu HP');
    await press(tester, 'Pengaturan');
    await press(tester, '3P');
    await press(tester, 'Reset');
    await press(tester, 'Batal');
    expect(jsonDecode(prefs.getString('match')!)['count'], 2);
    await press(tester, 'Pengaturan');
    await press(tester, 'Reset');
    await press(tester, 'Mulai baru');
    expect(jsonDecode(prefs.getString('match')!)['count'], 3);
    await press(tester, 'Kembali');
    await press(tester, 'Vs Komputer');
    await press(tester, 'Mulai baru');
    expect(jsonDecode(prefs.getString('match')!)['cpu'], true);
  });
  testWidgets('Win clears save and rematch starts fresh', (tester) async {
    final game = MatchState(2, false);
    game.pos.setRange(0, 4, [47, 47, 47, 46]);
    game.roll(1);
    final prefs = await launch(tester, {'match': jsonEncode(game.data())});
    await press(tester, 'Lanjutkan');
    await tester.tap(action('Pintasan pion 3'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.text('Biru menang!'), findsOneWidget);
    expect(prefs.containsKey('match'), isFalse);
    await press(tester, 'Main lagi');
    expect(jsonDecode(prefs.getString('match')!)['pos'], List.filled(8, -1));
  });
}
