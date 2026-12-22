import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/app/menu_ads.dart';

void main() {
  test('Interstitial needs two actions and cooldown after dismissal', () {
    final gate = BreakPolicy();
    gate.actions++;
    expect(gate.eligible(Duration.zero), isFalse);
    gate.actions++;
    expect(gate.eligible(Duration.zero), isTrue);
    gate.dismissed(Duration.zero);
    expect(gate.eligible(const Duration(seconds: 20)), isFalse);
    gate.actions = 2;
    expect(gate.eligible(const Duration(seconds: 14)), isFalse);
    expect(gate.eligible(const Duration(seconds: 15)), isTrue);
  });
}
