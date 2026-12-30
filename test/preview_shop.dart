// Run with flutter test test/preview_ui.dart. Real assets, simulated viewport.
import 'package:ludo_azurium/app/collection.dart';
import 'dart:io';
import 'dart:ui' as drawing;
import 'package:azurium_ui/azurium_ui.dart' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/main.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'game_widget_test.dart' show FakeAudio, Six, action;
import 'layout_test.dart' show press;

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
      final wallet = Wallet(prefs, (op) => op())..coins = 2000;
      wallet.flush();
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
      await press(tester, 'Pengaturan');
      await capture('settings');

      await press(tester, 'Misi');
      await capture('missions');
      await press(tester, 'Tonton 1');
      expect(Wallet(prefs, (op) => op()).coins, 2000);
      expect(find.textContaining('Iklan belum tersedia'), findsOneWidget);
      await press(tester, 'Toko');
      expect(action('Pakai klasik'), findsNothing);
      expect(action('Misi'), findsNothing);
      await capture('dice-shop');
      await press(tester, 'Latar');
      await capture('scene-shop');
      await press(tester, 'Dadu');
      await press(tester, 'Beli Mahkota');
      await capture('owned1');
      await press(tester, 'Pakai Mahkota');
      await capture('active1');
      await press(tester, 'Lepas Mahkota');
      expect(Wallet(prefs, (op) => op()).die, 0);
      await press(tester, 'Pakai Mahkota');
      await press(tester, 'Latar');
      await press(tester, 'Beli Gerhana');
      await capture('owned2');
      await press(tester, 'Pakai Gerhana');
      await capture('active2');
      await press(tester, 'Lepas Gerhana');
      expect(Wallet(prefs, (op) => op()).bg, 0);
      await press(tester, 'Pakai Gerhana');
      expect(Wallet(prefs, (op) => op()).coins, 1500);
      await press(tester, '\u00d7');
      await press(tester, '\u00d7');
      await press(tester, 'Mulai');
      await press(tester, 'Mabar satu HP');
      await press(tester, 'Mulai bermain');
      await capture('eclipse');
      await tester.tap(action('Lempar dadu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 510));
      await capture('royal');
      await tester.pumpAndSettle();
      if (size.width == 412) {
        for (int i = 1; i <= 5; i++) {
          await tester.pumpWidget(MaterialApp(
              home: RepaintBoundary(
                  key: boundary,
                  child: Stack(fit: StackFit.expand, children: [
                    CustomPaint(painter: Vista(i)),
                    Center(
                        child: Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                                color: ui.navy.withValues(alpha: .9),
                                borderRadius: BorderRadius.circular(24)),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(itemNames[i + 5],
                                      style: ui.title(26).copyWith(
                                          color: Colors.white,
                                          decoration: TextDecoration.none)),
                                  const SizedBox(height: 14),
                                  for (final first in [1, 4])
                                    Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          for (int f = first;
                                              f < first + 3;
                                              f++)
                                            Padding(
                                                padding:
                                                    const EdgeInsets.all(6),
                                                child: SizedBox.square(
                                                    dimension: 78,
                                                    child: skinDie(i, f)))
                                        ]),
                                  Text('Dadu ${itemNames[i]}',
                                      style: ui.title(21).copyWith(
                                          color: Colors.white,
                                          decoration: TextDecoration.none))
                                ])))
                  ]))));
          await tester.pump();
          await capture('look$i');
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
