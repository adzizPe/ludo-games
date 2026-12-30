import 'dart:ui' show FrameTiming;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ludo_azurium/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  testWidgets('Android memuat menu dan bantuan', (tester) async {
    Finder action(String title) => find.byKey(ValueKey('action-$title'));
    Future<void> settle() async {
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle(const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate, const Duration(seconds: 8));
    }

    Future<void> press(String title) async {
      debugPrint('Android test: $title');
      expect(action(title), findsOneWidget);
      await tester.ensureVisible(action(title));
      await tester.pump();
      await tester.tap(action(title));
      await settle();
    }

    final stopwatch = Stopwatch()..start();
    await app.main();
    await tester.pump();
    for (int i = 0; i < 100 && action('Pengaturan').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final menuMs = stopwatch.elapsedMilliseconds;
    await settle();
    final frames = <FrameTiming>[];
    void collect(List<FrameTiming> batch) => frames.addAll(batch);
    binding.addTimingsCallback(collect);
    addTearDown(() => binding.removeTimingsCallback(collect));
    if (action('Tutup absensi').evaluate().isNotEmpty)
      await press('Tutup absensi');
    await press('Pengaturan');
    await press('Bantuan');
    expect(find.text('Cara bermain'), findsOneWidget);
    await press('Mengerti');
    await press('×');
    // Preserve any existing match on the tester's phone.
    final fresh = action('Mulai').evaluate().isNotEmpty;
    if (fresh) {
      await press('Mabar');
      await press('Mulai bermain');
      await tester.tap(action('Lempar dadu'));
      await tester.pump(const Duration(seconds: 2));
      await settle();
      for (int i = 0; i < 10; i++) {
        await press('Kembali');
        await press('Lanjutkan');
      }
      await press('Kembali');
      expect(action('Lanjutkan'), findsOneWidget);
    }
    await tester.pump(const Duration(seconds: 1));
    if (kProfileMode) {
      expect(frames, isNotEmpty);
      final ui =
          frames.where((f) => f.buildDuration.inMicroseconds > 16667).length;
      final raster =
          frames.where((f) => f.rasterDuration.inMicroseconds > 16667).length;
      binding.reportData = {
        'menuFromDartMs': menuMs,
        'cycles': fresh ? 10 : 0,
        'frames': frames.length,
        'slowUi': ui,
        'slowRaster': raster,
        'slowUi120':
            frames.where((f) => f.buildDuration.inMicroseconds > 8333).length,
        'slowRaster120':
            frames.where((f) => f.rasterDuration.inMicroseconds > 8333).length
      };
      debugPrint('Ludo profile ${binding.reportData}');
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}
