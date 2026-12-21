import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

abstract interface class GameAudio {
  Future<void> scene(String? track);
  Future<void> play(String cue);
  Future<void> silence();
  void dispose();
}

class TableAudio implements GameAudio {
  final _music = AudioPlayer();
  final _voices = List.generate(4, (_) => AudioPlayer());
  final _variants = <String, int>{};
  Future<void> _queue = Future.value();
  String? _track;
  int _index = 0;
  bool _closed = false;

  Future<void> _guard(Future<void> Function() action) async {
    try {
      if (!_closed) await action();
    } catch (error) {
      debugPrint('Audio: $error');
    }
  }

  @override
  Future<void> scene(String? track) {
    _queue = _queue.then((_) => _guard(() async {
      if (track == null) {
        await _music.pause();
      } else if (_track == track) {
        await _music.resume();
      } else {
        await _music.stop();
        await _music.setReleaseMode(ReleaseMode.loop);
        await _music.play(AssetSource('audio/bgm/$track.ogg'),
            volume: track == 'table' ? .21 : .32);
        _track = track;
      }
    }));
    return _queue;
  }

  @override
  Future<void> play(String cue) => _guard(() async {
    var file = cue;
    if (cue == 'dice' || cue == 'step') {
      final variant = _variants[cue] ?? 0;
      file += variant.toString();
      _variants[cue] = (variant + 1) % 3;
    }
    final voice = _voices[_index++ % _voices.length];
    await voice.stop();
    await voice.play(AssetSource('audio/sfx/$file.wav'),
        volume: cue == 'step' || cue == 'tap' ? .38 : .72);
  });

  @override
  Future<void> silence() async {
    await Future.wait(_voices.map((v) => _guard(v.stop)));
  }

  @override
  void dispose() {
    _closed = true;
    for (final player in [_music, ..._voices]) {
      player.dispose();
    }
  }
}
