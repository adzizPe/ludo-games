import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

abstract interface class GameAudio {
  Future<void> scene(String? track);
  Future<void> play(String cue);
  Future<void> silence();
  void dispose();
}

abstract interface class VolumeControl {
  set gameplay(bool value);
  void volumes(double music, double sound);
}

class TableAudio implements GameAudio, VolumeControl {
  static final _effectContext = AudioContext(
      android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.none));
  static const _ui = 'packages/azurium_ui/assets/audio/sfx/ui';
  static const _click = 'assets/audio/sfx/click.wav', _roll = '$_ui/roll.wav';
  static const _pop = 'assets/audio/sfx/confetti-pop-sound.mp3';
  TableAudio() : this.withPlayers(AudioPlayer.new, preload: true);

  @visibleForTesting
  TableAudio.withPlayers(AudioPlayer Function() create, {bool preload = false})
      : _music = create(),
        _voices = List.generate(_channels, (_) => create()) {
    // The game never displays a playhead. The default updater schedules
    // another Flutter frame even while a looping track is the only activity.
    for (final player in [_music, ..._voices]) {
      player.positionUpdater = null;
    }
    final cache = AudioCache(prefix: '');
    for (final voice in _voices) {
      voice.audioCache = cache;
    }
    if (!preload) return;
    _guard(() async {
      await cache.loadAll([_click, _roll, _pop, 'assets/audio/sfx/step0.wav']);
    });
  }
  double _bgm = 1, _sfx = 1;
  int _epoch = 0;
  static const _channels = 4;
  final _effects = List.generate(_channels, (_) => Future<void>.value());
  double _level(String? track) => (track == 'table' ? .16 : .64) * _bgm;
  @override
  void volumes(double music, double sound) {
    _bgm = music;
    _sfx = sound;
    _queue = _queue.then(
      (_) => _guard(() async {
        if (_track != null) await _music.setVolume(_level(_track));
      }),
    );
    if (sound == 0) silence();
  }

  final AudioPlayer _music;
  final List<AudioPlayer> _voices;
  final _variants = <String, int>{};
  Future<void> _queue = Future.value();
  String? _track;
  bool _playing = false;
  @override
  bool gameplay = false;
  int _index = 0;
  bool _closed = false;

  Future<void> _guard(Future<void> Function() action) async {
    try {
      if (!_closed) await action();
    } catch (error) {
      debugPrint('Audio tidak tersedia (${error.runtimeType})');
    }
  }

  @override
  Future<void> scene(String? track) {
    if (track != null) gameplay = track == "table";
    _queue = _queue.then(
      (_) => _guard(() async {
        if (track == null) {
          if (_playing) await _music.pause();
          _playing = false;
        } else {
          if (_track == null) {
            await _music.setReleaseMode(ReleaseMode.loop);
            await _music.play(AssetSource('audio/bgm/bgm.mp3'),
                volume: _level(track));
          } else {
            if (_track != track) await _music.setVolume(_level(track));
            if (!_playing) await _music.resume();
          }
          _track = track;
          _playing = true;
        }
      }),
    );
    return _queue;
  }

  double _gain(String cue) {
    if (cue == 'victory') return 1;

    if (cue == 'step' || cue == 'tap') return gameplay ? .64 : .38;
    return gameplay ? .92 : .72;
  }

  @override
  Future<void> play(String cue) {
    if (_closed || _sfx == 0) return Future.value();
    var file = cue;
    if (cue == 'step') {
      final variant = _variants[cue] ?? 0;
      file += '$variant';
      _variants[cue] = (variant + 1) % 3;
    }
    final index = _index++ % _voices.length;
    final voice = _voices[index];
    final epoch = _epoch;
    return _effects[index] = _effects[index].then(
      (_) => _guard(() async {
        if (epoch != _epoch) return;
        await voice.stop();
        if (_closed || epoch != _epoch) return;
        await voice.play(
          AssetSource(switch (cue) {
            'victory' => _pop,
            'tap' => _click,
            'dice' => _roll,
            _ => 'assets/audio/sfx/$file.wav',
          }),
          ctx: _effectContext,
          mode: PlayerMode.lowLatency,
          volume: _gain(cue) * _sfx,
        );
      }),
    );
  }

  @override
  Future<void> silence() async {
    _epoch++;
    for (var i = 0; i < _voices.length; i++) {
      final voice = _voices[i];
      _effects[i] = _effects[i].then((_) => _guard(voice.stop));
    }
    await Future.wait(_effects);
  }

  @override
  void dispose() {
    if (_closed) return;
    _closed = true;
    _epoch++;
    _release(_music, _queue);
    for (var i = 0; i < _voices.length; i++) {
      _release(_voices[i], _effects[i]);
    }
  }

  Future<void> _release(AudioPlayer player, Future<void> pending) async {
    await pending;
    try {
      await player.dispose();
    } on Exception catch (error) {
      debugPrint('Gagal melepas audio (${error.runtimeType})');
    }
  }
}
