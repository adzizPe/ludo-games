// Run with flutter test test/preview_ui.dart. Real assets, simulated viewport.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as drawing;
import 'package:azurium_ui/azurium_ui.dart' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/main.dart';
import 'package:ludo_azurium/features/gameplay/domain/rules.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_widget_test.dart' show FakeAudio, Six, action;
import 'layout_test.dart' show press;
import 'table_fixture.dart';

void main() {
  for (final size in const [Size(320, 480), Size(360, 640), Size(412, 915)]) {
    testWidgets('Render $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final boundary = GlobalKey();
      Future<void> capture(String name) async {
        final render = boundary.currentContext!.findRenderObject()
            as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await render.toImage();
          final data =
              await image.toByteData(format: drawing.ImageByteFormat.png);
          final file = File('build/preview/${size.width.toInt()}-$name.png');
          file.parent.createSync(recursive: true);
          file.writeAsBytesSync(data!.buffer.asUint8List());
          image.dispose();
        });
      }

      await tester.pumpWidget(MaterialApp(
          home:
              RepaintBoundary(key: boundary, child: const SizedBox.expand())));
      await tester.runAsync(() async {
        for (final font in {
          ui.family: 'packages/azurium_ui/assets/fonts/Nunito_700Bold.ttf',
          'MaterialIcons': 'fonts/MaterialIcons-Regular.otf'
        }.entries) {
          await (FontLoader(font.key)..addFont(rootBundle.load(font.value)))
              .load();
        }
        await precacheImage(
            const AssetImage('assets/Piala.png'), boundary.currentContext!);
        for (final name in ['splash', 'menu']) {
          await precacheImage(
              AssetImage('assets/images/$name.webp'), boundary.currentContext!);
        }
        for (final file in ['lagoon', 'crown']) {
          await precacheImage(
              AssetImage('assets/art/$file.webp', package: 'azurium_ui'),
              boundary.currentContext!);
        }
      });
      SharedPreferences.setMockInitialValues({'players': 4});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(MaterialApp(
          theme: ThemeData(fontFamily: ui.family),
          home: RepaintBoundary(
              key: boundary,
              child: Game(prefs,
                  dailyLogin: true, audio: FakeAudio(), random: Six()))));
      await tester.pump(const Duration(milliseconds: 450));
      await capture('intro');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      await capture('daily');
      await press(tester, 'Tutup absensi');
      await capture('menu');
      await press(tester, 'Main Online');
      await capture('online');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await press(tester, 'Pengaturan');
      await capture('settings');
      await press(tester, 'Bantuan');
      await capture('help');
      await press(tester, 'Mengerti');
      await press(tester, '×');
      await press(tester, 'Mulai');
      await capture('mode');
      await press(tester, 'Pilih komputer');
      await press(tester, '3P');
      await capture('cpu-players');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await press(tester, 'Mabar satu HP');
      await capture('local-players');
      await press(tester, 'Mulai bermain');
      await capture('board');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await capture('pause');
      await press(tester, 'Lanjutkan');
      await tester.pump(const Duration(seconds: 25));
      await capture('timer');
      await tester.tap(action('Lempar dadu'));
      await tester.pump();
      // Save the flight at 20 fps for the offline gallery.
      var elapsed = 0;
      if (size.width == 360) {
        for (var frame = 0; frame < 23; frame++) {
          final time = frame * 50;
          if (time > 370 && elapsed < 370) {
            await tester.pump(Duration(milliseconds: 370 - elapsed));
            await capture('dice');
            elapsed = 370;
          }
          await tester.pump(Duration(milliseconds: time - elapsed));
          await capture('roll-$frame');
          if (frame == 3) await capture('from0');
          if (frame == 22) await capture('land');
          elapsed = time;
        }
      } else {
        await tester.pump(const Duration(milliseconds: 120));
        await capture('from0');
        await tester.pump(const Duration(milliseconds: 250));
        await capture('dice');
        await tester.pump(const Duration(milliseconds: 730));
        await capture('land');
        elapsed = 1100;
      }
      await tester.pump(Duration(milliseconds: 1190 - elapsed));
      await tester.pump(const Duration(milliseconds: 140));
      await tester.pump(const Duration(milliseconds: 140));
      await capture('burst');
      await tester.pumpAndSettle();
      await capture('choose');
      expect(action('Pion 3'), findsOneWidget);
      await press(tester, 'Pengaturan');
      await capture('options');
      final exit = action('Simpan & keluar');
      expect(
          tester.getBottomLeft(exit).dy, lessThanOrEqualTo(size.height - 22));
      expect(exit.hitTestable(), findsOneWidget);
      await press(tester, 'Reset');
      await capture('confirm');
      await press(tester, 'Batal');
      await press(tester, 'Kembali');
      final game = MatchState(2, false);
      game.pos.setRange(0, 4, [47, 47, 47, 46]);
      game.roll(1);
      await prefs.setString('match', jsonEncode(game.data()));
      await press(tester, 'Lanjutkan');
      await capture('finished');
      await tester.tap(action('Pion 3'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 260));
      await tester.pump(const Duration(milliseconds: 380));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 120)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await capture('win');
      expect(find.text('Biru menang!'), findsOneWidget);

      for (int player = 1; player < 4; player++) {
        final other = MatchState(4, false)..turn = player;
        await prefs.setString('match', jsonEncode(other.data()));
        if (player == 1) {
          await tester.ensureVisible(action('Menu'));
          await tester.tap(action('Menu'));
          await tester.pumpAndSettle();
        }
        await press(tester, 'Lanjutkan');
        await capture('bubble$player');
        await tester.tap(action('Lempar dadu'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));
        await capture('from$player');
        await tester.pump(const Duration(milliseconds: 1090));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        await press(tester, 'Kembali');
      }
      final duel = MatchState(2, false);
      await prefs.setString('match', jsonEncode(duel.data()));
      await press(tester, 'Lanjutkan');
      await capture('duel');
      await press(tester, 'Kembali');
      late TableFixture room;
      await tester.pumpWidget(MaterialApp(
          theme: ThemeData(fontFamily: ui.family),
          home: RepaintBoundary(
              key: boundary,
              child: Game(prefs,
                  key: UniqueKey(),
                  audio: FakeAudio(),
                  createRoom: (a, b, c) => room = TableFixture(a, b, c)))));
      await tester.pump(const Duration(seconds: 2));
      await press(tester, 'Main Online');
      room.ms = 42; // Simulated ping for offline previews.
      for (final players in [2, 3, 4]) {
        final game = MatchState(players, false)..turn = 1;
        for (int seat = 0; seat < players; seat++) {
          room.show(game, seat);
          await tester.pumpAndSettle();
          await capture('online-$players-seat${seat + 1}');
        }
      }
      for (final update in [false, true]) {
        await prefs.setString('daily.v1', '20010101/13');
        await tester.pumpWidget(MaterialApp(
            theme: ThemeData(fontFamily: ui.family),
            home: RepaintBoundary(
                key: boundary,
                child: Game(prefs,
                    key: UniqueKey(),
                    dailyLogin: true,
                    audio: FakeAudio(),
                    checkUpdate: () async => update))));
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        await capture(update ? 'update' : 'reward');
      }
      if (size.width == 360) {
        final icon = FileImage(File('packages/azurium_ui/launcher/master.png'));
        await tester
            .runAsync(() => precacheImage(icon, boundary.currentContext!));
        await tester.pumpWidget(RepaintBoundary(
            key: boundary,
            child: ColoredBox(
                color: ui.navy,
                child: Row(
                    textDirection: TextDirection.ltr,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ClipOval(child: Image(image: icon, width: 148)),
                      ClipPath(
                          clipper: ShapeBorderClipper(
                              shape: ContinuousRectangleBorder(
                                  borderRadius: BorderRadius.circular(82))),
                          child: Image(image: icon, width: 148))
                    ]))));
        await tester.pumpAndSettle();
        await capture('masks');
      }
    });
  }
}
