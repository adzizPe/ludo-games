import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/rules.dart';

class GameStore {
  final SharedPreferences prefs;
  final void Function(bool failed) onWrite;
  GameStore(this.prefs, this.onWrite);

  Future<void> _tail = Future.value();
  bool get saved => prefs.containsKey('match');
  MatchState restore() {
    final encoded = prefs.get('match');
    if (encoded is! String || encoded.length > 16384)
      throw const FormatException('Simpanan tidak valid');
    return MatchState.load(jsonDecode(encoded));
  }

  int playersFor(bool cpu) {
    final value =
        prefs.get(cpu ? 'cpuPlayers' : 'localPlayers') ?? prefs.get('players');
    return value is int && value >= 2 && value <= 4 ? value : 2;
  }

  void rememberPlayers(bool cpu, int count) {
    write(() => prefs.setInt(cpu ? 'cpuPlayers' : 'localPlayers', count));
  }

  bool flag(String key, {bool fallback = true}) {
    final value = prefs.get(key);
    return value is bool ? value : fallback;
  }

  double volume(String key) {
    final value = prefs.get(key);
    return value is double && value.isFinite && value >= 0 && value <= 1
        ? value
        : 1;
  }

  // Capture now, then persist in turn order even when the plugin is slow.
  void save(MatchState game) {
    final encoded = game.won ? null : jsonEncode(game.data());
    write(
      () => encoded == null
          ? prefs.remove('match')
          : prefs.setString('match', encoded),
    );
  }

  Future<void> write(Future<bool> Function() operation) {
    return _tail = _tail.then((_) async {
      bool success;
      try {
        success = await operation();
      } on Exception {
        success = false;
      }
      onWrite(!success);
    });
  }
}
