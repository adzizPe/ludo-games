import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:azurium_ui/azurium_ui.dart';

void main() {
  testWidgets('Press responds before the scroll recognizer resolves',
      (tester) async {
    var count = 0;
    await tester.pumpWidget(MaterialApp(
        home: ListView(children: [
      Press(
          label: 'Tap',
          action: () => count++,
          click: () => count++,
          child: const SizedBox(height: 80)),
      const SizedBox(height: 1200)
    ])));
    final gesture = await tester.startGesture(const Offset(40, 40));
    await tester.pump();
    final scale = find.descendant(
        of: find.byType(Press), matching: find.byType(ScaleTransition));
    expect(tester.widget<ScaleTransition>(scale).scale.value, lessThan(1));
    await gesture.moveBy(const Offset(0, -70));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(count, 0);
    expect(tester.widget<ScaleTransition>(scale).scale.value, closeTo(1, .001));
  });
  testWidgets('Reparenting a held control never triggers an action',
      (tester) async {
    final key = GlobalKey();
    var calls = 0;
    Widget tree(bool moved) {
      final press = Press(
          key: key,
          label: 'Roll',
          click: () => calls++,
          action: () => calls++,
          child: const SizedBox.square(dimension: 60));
      return MaterialApp(home: moved ? Center(child: press) : press);
    }

    await tester.pumpWidget(tree(false));
    await tester.pumpWidget(tree(true));
    await tester.pumpAndSettle();
    expect(calls, 0);
    final control = find.byKey(const ValueKey('action-Roll'));
    final gesture = await tester.startGesture(tester.getCenter(control));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 50));
    final scale =
        find.descendant(of: control, matching: find.byType(ScaleTransition));
    expect(
        tester.widget<ScaleTransition>(scale).scale.value, closeTo(.96, .0001));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(tester.widget<ScaleTransition>(scale).scale.value, closeTo(1, .001));
  });
  testWidgets('Enam hasil, satu benturan dan satu callback per lemparan',
      (tester) async {
    for (var i = 1; i <= 6; i++) {
      var impacts = 0, landings = 0;
      await tester.pumpWidget(MaterialApp(
          home: DiceFlight(
              key: ValueKey(i),
              result: i,
              onImpact: () => impacts++,
              onLanded: () => landings++)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 720));
      expect(impacts, 1);
      await tester.pumpAndSettle();
      expect(landings, 1);
    }
  });
  testWidgets('Pengaturan layar kecil dan pintasan keluar', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    int exits = 0, taps = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SoundSettings(
                music: .7,
                sfx: .5,
                count: 2,
                changed: (_, __, ___) {},
                close: () {},
                click: () => taps++,
                help: () {},
                reset: () {},
                exit: () => exits++))));
    expect(find.text('Getaran'), findsNothing);
    expect(find.text('Kurangi gerakan'), findsNothing);
    final exit = find.text('Simpan & keluar');
    await tester.ensureVisible(exit);
    await tester.pumpAndSettle();
    await tester.tap(exit);
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(exits, 1);
    expect(tester.takeException(), isNull);
  });
}
