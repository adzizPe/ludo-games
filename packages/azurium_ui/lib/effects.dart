import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'dart:typed_data' show Uint8List;

/// Route existing SFX preference here. Do not also play the old tap effect.
class IslandEffects {
  final _clips = <String, Future<Uint8List>>{};
  final _voices = List.generate(4, (_) => AudioPlayer());
  int _next = 0;
  double volume = .75;
  bool _closed = false;
  void click() => _play('click');
  void impact() => _play('roll');
  Future<void> _play(String name) async {
    if (_closed || volume <= 0) return;
    try {
      final voice = _voices[_next++ % _voices.length];
      final clip = await _clips.putIfAbsent(name, () async {
        final data = await rootBundle
            .load('packages/azurium_ui/assets/audio/sfx/ui/$name.wav');
        return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      });
      if (_closed) return;
      await voice.stop();
      if (!_closed && volume > 0) {
        await voice.play(BytesSource(clip, mimeType: 'audio/wav'),
            volume: volume);
      }
    } catch (e) {
      debugPrint('SFX $name: $e');
    }
  }

  void dispose() {
    _closed = true;
    for (final v in _voices) {
      v.dispose();
    }
  }
}
