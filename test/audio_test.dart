import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_azurium/core/audio/game_audio.dart';

class RecordingPlayer implements AudioPlayer {
  @override
  late AudioCache audioCache;
  AudioContext? context;
  bool positionPolling = true;
  @override
  set positionUpdater(PositionUpdater? updater) {
    positionPolling = updater != null;
  }

  final events = <String>[];
  final levels = <double>[];
  Completer<void>? stopping;

  @override
  Future<void> play(Source source,
      {double? volume,
      double? balance,
      AudioContext? ctx,
      Duration? position,
      PlayerMode? mode}) async {
    context = ctx;
    events.add((source as AssetSource).path);
    levels.add(volume!);
  }

  @override
  Future<void> setReleaseMode(ReleaseMode mode) async {
    events.add(mode.name);
  }

  @override
  Future<void> setVolume(double volume) async {
    levels.add(volume);
  }

  @override
  Future<void> stop() async {
    events.add('stop');
    await stopping?.future;
  }

  @override
  Future<void> pause() async {
    events.add('pause');
  }

  @override
  Future<void> resume() async {
    events.add('resume');
  }

  @override
  Future<void> dispose() async {
    events.add('dispose');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late List<RecordingPlayer> players;
  late TableAudio audio;
  setUp(() {
    players = [];
    audio = TableAudio.withPlayers(() {
      final player = RecordingPlayer();
      players.add(player);
      return player;
    });
  });
  tearDown(() => audio.dispose());
  test('Looping music and effects do not request unused frame callbacks', () {
    expect(players.where((p) => p.positionPolling), isEmpty);
  });
  test('A scene loops once and resumes at the independent music volume',
      () async {
    await audio.scene('terrace');
    await audio.scene(null);
    audio.volumes(.5, .25);
    await audio.scene('terrace');
    await audio.scene('table');
    expect(
        players.first.events, ['loop', 'audio/bgm/bgm.mp3', 'pause', 'resume']);
    expect(players.first.levels, [.64, .32, .08]);
    for (int i = 0; i < 4; i++) {
      await audio.play('step');
    }
    expect(players.skip(1).map((p) => p.events.last), [
      for (final i in [0, 1, 2, 0]) 'assets/audio/sfx/step$i.wav'
    ]);
    expect(players[1].levels.single, .16);
    await audio.play('dice');
    await audio.play('tap');
    expect(players[1].levels.last, .23);
    expect(players[1].audioCache.prefix, isEmpty);
    const base = 'packages/azurium_ui/assets/audio/sfx/ui';
    expect(players[1].events.last, '$base/roll.wav');
    expect(players[2].events.last, 'assets/audio/sfx/click.wav');
    await audio.play('victory');
    expect(players[3].events.last, 'assets/audio/sfx/confetti-pop-sound.mp3');
  });
  test('Gameplay effects stay boosted without music', () async {
    await audio.play('tap');
    audio.gameplay = true;
    await audio.scene(null);
    await audio.play('tap');
    expect(players[2].levels.single, greaterThan(players[1].levels.single));
    expect(players.first.events, isEmpty);
  });
  test('Settings click never takes Android focus from looping BGM', () async {
    await audio.scene('terrace');
    await audio.play('tap');
    expect(players[1].context?.android.audioFocus, AndroidAudioFocus.none);
    expect(players.first.events.last, 'audio/bgm/bgm.mp3');
  });
  test('Mute invalidates pending cues even when a voice is still stopping',
      () async {
    final player = players[1];
    player.stopping = Completer<void>();
    final cue = audio.play('tap');
    await Future<void>.delayed(Duration.zero);
    final silence = audio.silence();
    player.stopping!.complete();
    await Future.wait([cue, silence]);
    expect(player.events, ['stop', 'stop']);
    audio.dispose();
    audio.dispose();
    await Future<void>.delayed(Duration.zero);
    expect(
        players.every((p) => p.events.where((e) => e == 'dispose').length == 1),
        isTrue);
  });
}
