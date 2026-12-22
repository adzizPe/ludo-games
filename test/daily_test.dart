import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:ludo_azurium/app/daily.dart';
import 'package:ludo_azurium/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_widget_test.dart' show action, FakeAudio;
import 'layout_test.dart' show press;

void main() {
  test('One local check-in per day, gaps allowed, cap at 14', () {
    var data = Attendance.read(null);
    for (var n = 1; n <= 15; n++) {
      final day = DateTime(2026, 10, n * 2);
      data = Attendance.read(data.visit(day).encoded);
      expect(data.count, n > 14 ? 14 : n);
      expect(data.visit(day), same(data));
      expect(data.visit(day.subtract(const Duration(days: 1))), same(data));
    }
  });
  testWidgets('Daily login once, day 14 badge persists', (tester) async {
    SharedPreferences.setMockInitialValues({Attendance.key: '20000101/13'});
    final p = await SharedPreferences.getInstance();
    Future<void> start() async {
      await tester.pumpWidget(MaterialApp(
          home:
              Game(p, key: UniqueKey(), dailyLogin: true, audio: FakeAudio())));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    }

    await start();
    expect(find.textContaining('terbuka'), findsOneWidget);
    expect(find.textContaining('hadiah eksklusif'), findsOneWidget);
    expect(
        find.descendant(
            of: action('Tutup absensi'),
            matching: find.byIcon(Icons.star_rounded)),
        findsNothing);
    await press(tester, 'Tutup absensi');
    await start();
    expect(action('Tutup absensi'), findsNothing);
    expect(Attendance.read(p.get(Attendance.key)).count, 14);
  });
  testWidgets('Mandatory update blocks interaction and routes to store',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    var visits = 0;
    var available = true;
    await tester.pumpWidget(MaterialApp(
        home: Game(p,
            audio: FakeAudio(),
            dailyLogin: true,
            checkUpdate: () async => available,
            openStore: () async {
              visits++;
              return true;
            })));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(action('Mulai').hitTestable(), findsNothing);
    await press(tester, 'Perbarui sekarang');
    expect(visits, 1);
    expect(find.text('Wajib update'), findsOneWidget);
    available = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Wajib update'), findsNothing);
    expect(action('Tutup absensi'), findsOneWidget);
    expect(Attendance.read(p.get(Attendance.key)).count, 1);
  });
}
