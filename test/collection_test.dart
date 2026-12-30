import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ludo_azurium/app/collection.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Daily grants once, inactive time excluded, ownership persists',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    Wallet read() => Wallet(prefs, (op) => op());
    final w = read();
    expect(w.coins, 0);
    expect(w.equip(1), false);
    for (final n in [1, 2, 3, 3, 2, 1]) {
      w.earn(n);
    }
    expect(read().coins, 6);
    w.tick(false);
    for (int i = 0; i < 1799; i++) {
      w.tick(true);
    }
    expect(w.coins, 6);
    w.tick(true);
    w.tick(true);
    expect(read().coins, 14);
    w.day = 0;
    w.tick(false);
    expect(w.seconds, 0);
    expect(w.complete(2), false);
    w.coins = 500;
    expect(w.buy(5), true);
    expect(w.buy(5), false);
    expect(w.buy(10), true);
    expect(read().die, 0);
    expect(read().bg, 0);
    expect(w.equip(5), true);
    expect(w.equip(10), true);
    expect(read().coins, 0);
    w.equip(0);
    w.equip(0, scene: true);
    expect(read().bg, 0);
    expect(w.equip(5), true);
    expect(w.equip(10), true);
    expect(read().die, 5);
    expect(read().bg, 5);
    expect(read().coins, 0);
  });
}
