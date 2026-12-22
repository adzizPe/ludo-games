import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/features/gameplay/data/game_store.dart';
import 'package:ludo_azurium/features/gameplay/domain/rules.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Plugin failure is reported without reordering subsequent saves',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final results = <bool>[];
    final store = GameStore(prefs, results.add);
    final gate = Completer<bool>();
    store.write(() => gate.future);
    store.write(() async => throw PlatformException(code: 'write_failed'));
    final state = MatchState(2, true)..roll(6);
    store.save(state);
    state.move(0);
    expect(store.saved, isFalse);
    gate.complete(false);
    await store.write(() async => true);
    expect(results, [true, true, false, false]);
    expect(store.restore().pending, 6);
    expect(store.restore().pos.first, -1);
  });
  test('Invalid volume and oversized save cannot bypass fallback or overwrite',
      () async {
    final corrupt = 'x' * 16385;
    SharedPreferences.setMockInitialValues(
        {'musicVolume': double.nan, 'soundVolume': -2.0, 'match': corrupt});
    final prefs = await SharedPreferences.getInstance();
    final store = GameStore(prefs, (_) {});
    expect(store.volume('musicVolume'), 1);
    expect(store.volume('soundVolume'), 1);
    expect(store.restore, throwsFormatException);
    expect(prefs.get('match'), corrupt);
  });
}
