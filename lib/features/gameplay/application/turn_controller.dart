import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../domain/rules.dart';

class TurnController extends ChangeNotifier {
  final Random random;
  int rollId = 0;
  int? flight;
  bool _impacted = false;

  void impact(int id) {
    if (_closed || _paused || flight == null || rollId != id || _impacted)
      return;
    _impacted = true;
    effect('dice');
  }

  void land(int id) {
    if (_closed || flight == null || rollId != id) return;
    impact(id);
    if (_delay?.isCompleted == false) {
      _timer?.cancel();
      _delay!.complete();
    }
  }

  final void Function(String) effect;
  final void Function(MatchState) save;
  TurnController(this.random, this.effect, this.save);

  MatchState game = MatchState(2, false);
  int face = 1, moving = -1, step = -1;
  String hint = '';
  bool busy = false, reduced = false;
  bool _paused = false, _enabled = false, _closed = false;
  Timer? _timer, _countdown;
  final seconds = ValueNotifier<int>(30);
  final faces = List<int>.filled(4, 1);
  void _clock({bool reset = false}) {
    _countdown?.cancel();
    if (reset) seconds.value = 30;
    if (!canRoll) return;
    final initial = seconds.value;
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!canRoll) {
        timer.cancel();
        return;
      }
      seconds.value = max(0, initial - timer.tick);
      if (seconds.value == 0) human();
    });
  }

  Completer<void>? _delay;
  Completer<void>? _resume;

  bool get available => _enabled && !_closed && !_paused && !busy && !game.won;
  bool get canRoll => available && !game.bot && game.pending == 0;

  void start(MatchState next) {
    if (busy || _closed) return;
    game = next;
    face = next.last;
    faces.fillRange(0, 4, 1);
    if (next.pending > 0) faces[next.turn] = next.pending;
    seconds.value = 30;
    moving = step = -1;
    hint = '';
    save(game);
    enable(true);
  }

  void enable(bool active) {
    _enabled = active;
    _clock();
    _bot();
  }

  void pause(bool value) {
    if (value == _paused) return;
    _paused = value;
    _clock();
    if (value) {
      _resume = Completer<void>();
    } else {
      _resume?.complete();
      _resume = null;
      _bot();
    }
  }

  Future<bool> _wait(int ms) async {
    final delay = Completer<void>();
    _delay = delay;
    _timer = Timer(Duration(milliseconds: ms), delay.complete);
    await delay.future;
    _delay = null;
    while (_paused && !_closed) {
      await _resume!.future;
    }
    return !_closed;
  }

  void _bot() {
    if (!available || !game.bot) return;
    if (game.pending == 0) {
      _roll();
    } else {
      _move(game.best());
    }
  }

  void human() {
    if (canRoll) _roll();
  }

  void select(int i) {
    if (available && !game.bot && game.choices.contains(i)) _move(i);
  }

  Future<void> _roll() async {
    busy = true;
    _clock();
    hint = 'Dadu berputar…';
    if (game.bot) {
      notifyListeners();
      if (!await _wait(480)) return;
    }
    final result = 1 + random.nextInt(6);
    // Persist the outcome immediately. Keep showing the old player until landing.
    final resolved = MatchState.load(game.data())..roll(result);
    save(resolved);
    flight = result;
    rollId++;
    _impacted = false;
    if (!reduced) {
      // The flight normally ends on landing. A detached view must not freeze a turn.
      final landing = _wait(1500);
      notifyListeners();
      if (!await landing) return;
    }
    impact(rollId);
    flight = null;
    face = result;
    faces[game.turn] = result;
    game = resolved;
    hint = game.pending == 0 ? '$result • Tidak ada langkah' : 'Dadu $result';
    notifyListeners();
    if (!await _wait(game.pending == 0 ? 480 : 120)) return;
    _unlock();
  }

  Future<void> _move(int i) async {
    busy = true;
    moving = i;
    step = game.pos[i];
    final dest = game.target(i);
    hint = step < 0 ? 'Pion keluar' : 'Pion melangkah';
    while (step < dest) {
      step = reduced ? dest : step + 1;
      effect('step');
      notifyListeners();
      if (!await _wait(reduced ? 60 : 230)) return;
    }
    final hits = game.move(i);
    moving = -1;
    save(game);
    hint = hits > 0
        ? 'Kena! $hits pion pulang'
        : dest == 47
            ? 'Masuk finis!'
            : face == 6
                ? 'Enam! Lempar lagi'
                : game.safe(i, dest)
                    ? 'Pion aman'
                    : '';
    if (game.won) {
      effect(game.bot ? 'defeat' : 'victory');
    } else if (hint.isNotEmpty) {
      notifyListeners();
      if (hits > 0 || dest == 47 || face == 6)
        effect(
          hits > 0
              ? 'capture'
              : dest == 47
                  ? 'finish'
                  : 'six',
        );
      if (!await _wait(410)) return;
    }
    _unlock();
  }

  void _unlock() {
    hint = '';
    busy = false;
    _clock(reset: true);
    notifyListeners();
    _bot();
  }

  @override
  void dispose() {
    _closed = true;
    _countdown?.cancel();
    seconds.dispose();
    _timer?.cancel();
    if (_delay?.isCompleted == false) _delay!.complete();
    _resume?.complete();
    super.dispose();
  }
}
