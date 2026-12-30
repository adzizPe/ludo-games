import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../domain/rules.dart';

class TurnController extends ChangeNotifier {
  final Random random;
  Map<int, int> returning = {};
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
  final stepFrames = ValueNotifier<int>(0);
  final seconds = ValueNotifier<int>(30);
  final faces = List<int>.filled(4, 1);
  void _clock({bool reset = false}) {
    _countdown?.cancel();
    if (reset && !online) seconds.value = 30;
    if (online) return;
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

  void Function(int)? send;
  int seat = 0;
  bool connected = false;
  bool get online => send != null;
  bool get mine => !online || (game.turn == seat && connected);
  DateTime deadline = DateTime.now();
  void replay(Map event) {
    if (event['roll'] != null) {
      _roll(event['roll']);
    } else {
      _move(event['pawn']);
    }
  }

  bool get available =>
      mine && _enabled && !_closed && !_paused && !busy && !game.won;
  bool get canRoll => available && !game.bot && game.pending == 0;

  void start(MatchState next) {
    if (busy || _closed) return;
    game = next;
    face = next.last;
    faces.fillRange(0, 4, 1);
    if (next.pending > 0) faces[next.turn] = next.pending;
    seconds.value = 30;
    returning = {};
    moving = step = -1;
    hint = '';
    if (!online) save(game);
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
    if (canRoll) {
      if (online) {
        send!(-1);
      } else {
        _roll();
      }
    }
  }

  void select(int i) {
    if (available && !game.bot && game.choices.contains(i)) {
      if (online) {
        send!(i);
      } else {
        _move(i);
      }
    }
  }

  Future<void> _roll([int? remote]) async {
    busy = true;
    _clock();
    hint = 'Dadu berputar…';
    if (game.bot) {
      notifyListeners();
      if (!await _wait(480)) return;
    }
    final result = remote ?? (1 + random.nextInt(6));
    // Persist the outcome immediately. Keep showing the old player until landing.
    final resolved = MatchState.load(game.data())..roll(result);
    if (!online) save(resolved);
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
    final automatic = game.automaticPawn;
    if (automatic != null) return _move(automatic);
    if (game.pending == 0 || game.bot) {
      notifyListeners();
      if (!await _wait(game.pending == 0 ? 480 : 120)) return;
    }
    _unlock();
  }

  Future<void> _move(int i) async {
    busy = true;
    moving = i;
    step = game.pos[i];
    final dest = game.target(i);
    hint = step < 0 ? 'Pion keluar' : 'Pion melangkah';
    var firstStep = true;
    while (step < dest) {
      step = reduced ? dest : step + 1;
      effect('step');
      if (firstStep) {
        firstStep = false;
        notifyListeners();
      } else {
        stepFrames.value++;
      }
      if (!await _wait(reduced ? 60 : 230)) return;
    }
    returning = game.move(i);
    moving = -1;
    if (!online) save(game);
    if (returning.isNotEmpty) {
      effect('capture');
      hint = 'Lawan tertendang! Lempar lagi';
      notifyListeners();
      if (!await _wait(reduced ? 60 : 360)) return;
      returning = {};
    } else if (game.won) {
      effect('victory');
    } else if (dest == 47 || face == 6) {
      hint = dest == 47 ? 'Finis! Lempar lagi' : 'Enam! Lempar lagi';
      notifyListeners();
      effect(dest == 47 ? 'finish' : 'six');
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
    stepFrames.dispose();
    _timer?.cancel();
    if (_delay?.isCompleted == false) _delay!.complete();
    _resume?.complete();
    super.dispose();
  }
}
