import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ludo_azurium/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Android memuat menu dan bantuan', (tester) async {
    await app.main();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('action-Pengaturan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('action-Bantuan')));
    await tester.pumpAndSettle();
    expect(find.text('Cara bermain'), findsOneWidget);
  });
}
