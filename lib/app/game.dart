import 'package:azurium_ui/azurium_ui.dart' as ui;
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/audio/game_audio.dart';
import '../features/gameplay/application/turn_controller.dart';
import '../features/gameplay/data/game_store.dart';
import '../features/gameplay/domain/rules.dart';
import '../features/gameplay/presentation/art.dart';
import '../shared/game_button.dart';
import 'original_art.dart';
import 'daily.dart';
import 'menu_ads.dart';

import 'collection.dart';
import 'network.dart';
import 'package:flutter/foundation.dart' show kDebugMode, listEquals;
part 'boutique.dart';
part 'lobby.dart';
part 'dialogs.dart';
part '../features/gameplay/presentation/board.dart';

class Game extends StatefulWidget {
  final SharedPreferences prefs;
  final GameAudio? audio;
  final RoomFactory createRoom;
  final Random? random;
  final bool dailyLogin, adsEnabled;
  final Future<bool?> Function()? checkUpdate, openStore;
  const Game(this.prefs,
      {this.dailyLogin = false,
      this.adsEnabled = false,
      this.checkUpdate,
      this.openStore,
      this.createRoom = OnlineRoom.new,
      this.audio,
      this.random,
      super.key});
  @override
  State<Game> createState() => _Game();
}

class _Game extends State<Game> with WidgetsBindingObserver {
  late final MenuAds? ads = widget.adsEnabled
      ? MenuAds(
          () =>
              mounted &&
              !paused &&
              !playing &&
              !splash &&
              !requiredUpdate &&
              panel.isEmpty, () {
          if (mounted) setState(() {});
        })
      : null;
  VoidCallback? _pendingNavigation;
  void atBreak(VoidCallback next) {
    if (ads == null) {
      next();
      return;
    }
    ads!.transition(() {
      if (!mounted || requiredUpdate) return;
      if (paused) {
        _pendingNavigation = next;
      } else {
        next();
      }
    });
  }

  late final GameAudio audio = widget.audio ?? TableAudio();

  late final store = GameStore(widget.prefs, _writeResult);
  late final turns = TurnController(
    widget.random ?? Random(),
    effect,
    store.save,
  );
  late final room = widget.createRoom(roomChanged, receiveTable, endRoom);
  static const endpoint = String.fromEnvironment('LUDO_SERVER',
      defaultValue: 'https://129.226.88.24');
  final pin = TextEditingController();
  int capacity = 2;
  String notice = '';
  Map<String, dynamic>? queued;
  bool get online => turns.online;
  void roomChanged() {
    if (!mounted) return;
    turns.connected = room.linked;
    setState(() {
      if (online) _boardStage = null;
    });
  }

  void endRoom(String reason) {
    if (!mounted) return;
    if (g.won && online) return;
    if (busy) {
      queued = {'end': reason};
      return;
    }
    if (online)
      leave();
    else
      room.close();
    setState(() {
      notice = reason;
      panel = 'online';
    });
  }

  void receiveTable(Map<String, dynamic> packet) {
    try {
      applyTable(packet);
    } on FormatException {
      endRoom('Data permainan tidak valid.');
    }
  }

  void applyTable(Map<String, dynamic> packet) {
    if (!mounted) return;
    if (packet['end'] != null) {
      endRoom(packet['end']);
      return;
    }
    if (busy) {
      queued = packet;
      return;
    }
    final rev = packet['rev'] as int;
    final snapshot = MatchState.load(Map<String, dynamic>.from(packet['game']),
        allowWinner: true);
    if (snapshot.cpu || snapshot.count != room.total)
      throw const FormatException();
    turns.deadline = DateTime.now().add(Duration(milliseconds: packet['left']));
    turns.seconds.value = (packet['left'] / 1000).ceil();
    if (rev <= room.rev) return;
    final event = packet['event'];
    bool replay = false;
    if (online && rev == room.rev + 1 && event is Map && !g.won) {
      final check = MatchState.load(g.data());
      final roll = event['roll'], pawn = event['pawn'];
      if (roll is int && roll >= 1 && roll <= 6 && g.pending == 0) {
        check.roll(roll);
        if (check.automaticPawn != null) check.move(check.automaticPawn!);
      } else if (roll == null && pawn is int && check.choices.contains(pawn)) {
        check.move(pawn);
      } else {
        throw const FormatException();
      }
      replay = check.turn == snapshot.turn &&
          check.pending == snapshot.pending &&
          check.last == snapshot.last &&
          listEquals(check.pos, snapshot.pos);
    }
    room.rev = rev;
    turns
      ..send = room.play
      ..seat = room.seat
      ..connected = true;
    if (replay) {
      turns.replay(packet['event']);
      return;
    }
    setState(() {
      playing = true;
      panel = snapshot.won ? 'win' : '';
      _boardStage = null;
    });
    turns.start(snapshot);
    syncMusic();
  }

  void disconnectRoom() {
    queued = null;
    room.close();
    turns.send = null;
  }

  final gridKey = GlobalKey();
  final diceKeys = List.generate(4, (_) => GlobalKey());
  MatchState get g => turns.game;
  bool get busy => turns.busy;
  bool splash = true, playing = false, paused = false;
  late bool music = store.flag('music'), sound = store.flag('sound');
  late double musicVolume = store.volume('musicVolume'),
      soundVolume = store.volume('soundVolume');
  int count = 2;
  String setupOrigin = '';
  late final wallet = Wallet(widget.prefs, store.write);
  late final Timer ticker;
  bool watching = false, scenes = false;
  String shopMessage = '';
  void watch(int n) async {
    if (watching || wallet.complete(n)) return;
    if (ads?.ready != true) {
      shopMessage = 'Iklan belum tersedia. Coba lagi nanti.';
      refreshShop();
      return;
    }
    watching = true;
    shopMessage = 'Memuat iklan...';
    refreshShop();
    final earned = await ads!.reward(
        () => mounted && !paused && !requiredUpdate && panel == 'missions',
        () => wallet.earn(n));
    watching = false;

    shopMessage = earned
        ? '+$n koin diterima!'
        : 'Iklan belum selesai atau tidak tersedia.';
    if (mounted) setState(() {});
  }

  bool get activePlay =>
      playing &&
      (!online || room.linked) &&
      !paused &&
      !requiredUpdate &&
      panel.isEmpty &&
      !watching;
  void refreshShop() {
    if (mounted)
      setState(() {
        _boardStage = null;
      });
  }

  String panel = '';
  late Attendance attendance =
      Attendance.read(widget.prefs.get(Attendance.key));
  bool requiredUpdate = false, checking = false, storeError = false;
  void visit() {
    if (!widget.dailyLogin || playing || requiredUpdate || panel.isNotEmpty)
      return;
    final next = attendance.visit(DateTime.now());
    if (next == attendance) return;
    attendance = next;
    panel = 'daily';
    final prefs = widget.prefs;
    store.write(() => prefs.setString(Attendance.key, next.encoded));
  }

  Future<void> checkPlay() async {
    if (checking || widget.checkUpdate == null) return;
    checking = true;
    try {
      final available =
          await widget.checkUpdate!().timeout(const Duration(seconds: 8));
      if (mounted && available != null && requiredUpdate != available) {
        setState(() {
          requiredUpdate = available;
          if (!splash && !available) visit();
        });
        turns.pause(paused || requiredUpdate);
        if (requiredUpdate) audio.silence();
        syncMusic();
      }
    } on Exception {
      // Offline play remains available until Play confirms an update.
    } finally {
      checking = false;
    }
  }

  Future<void> launchStore() async {
    bool ok = false;
    try {
      ok = await widget.openStore?.call() ?? false;
    } on Exception {
      ok = false;
    }
    if (mounted) setState(() => storeError = !ok);
  }

  Widget updatePanel() => ui.PearlPanel(
      heading: 'Wajib update',
      click: () => effect('tap'),
      close: () => SystemNavigator.pop(),
      body: Column(children: [
        const Icon(Icons.system_update_rounded, color: ui.ocean, size: 60),
        note(
            'Versi baru Ludo Games tersedia. Perbarui lewat Google Play untuk melanjutkan.'),
        if (storeError)
          note('Buka Google Play dan cari Ludo Games dengan akun penguji.'),
        ui.Jewel('Perbarui sekarang', Icons.download_rounded, ui.mint,
            launchStore, () => effect('tap')),
        ui.Jewel('Keluar', Icons.logout_rounded, ui.coral,
            () => SystemNavigator.pop(), () => effect('tap'))
      ]));
  Timer? _splashTimer, _volumeTimer;
  static const _bars = SystemUiOverlayStyle.light;
  void fullscreen() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setSystemUIOverlayStyle(_bars.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false));
  }

  bool get saved => store.saved;
  void _writeResult(bool failed) {
    if (!mounted || !failed) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal menyimpan. Periksa ruang penyimpanan perangkat.',
          ),
        ),
      );
  }

  @override
  void initState() {
    super.initState();
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (online)
        turns.seconds.value =
            (turns.deadline.difference(DateTime.now()).inMilliseconds / 1000)
                .ceil()
                .clamp(0, 30);
      if (wallet.tick(activePlay)) setState(() {});
    });
    WidgetsBinding.instance.addObserver(this);
    turns.addListener(_changed);
    if (musicVolume == 0) {
      music = false;
      musicVolume = 1;
    }
    if (soundVolume == 0) {
      sound = false;
      soundVolume = 1;
    }
    fullscreen();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _volumes();
      checkPlay();
      await precacheImage(const AssetImage('assets/images/menu.webp'), context);
    });
    _splashTimer = Timer(OriginalSplash.duration, () {
      if (mounted) {
        setState(() {
          splash = false;
          visit();
        });
        syncMusic();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    turns.reduced = MediaQuery.disableAnimationsOf(context);
  }

  void _changed() {
    if (!busy && online && queued != null) {
      final next = queued!;
      queued = null;
      scheduleMicrotask(() {
        if (mounted && online) receiveTable(next);
      });
    }
    if (g.won) {
      setState(() => panel = 'win');
      syncMusic();
    }
  }

  void _volumes() {
    final player = audio;
    if (player is VolumeControl)
      (player as VolumeControl).volumes(musicVolume, soundVolume);
  }

  void syncMusic() {
    final player = audio;
    if (player is VolumeControl) (player as VolumeControl).gameplay = playing;
    audio.scene(
      !music || paused || requiredUpdate || splash || panel == 'win'
          ? null
          : playing
              ? 'table'
              : 'terrace',
    );
  }

  void effect(String name) {
    if (sound && !paused) audio.play(name);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    wallet.flush();
    paused = state != AppLifecycleState.resumed;
    if (paused) {
      flushVolumes();
      audio.silence();
    } else {
      fullscreen();
    }
    if (!paused) {
      checkPlay();
      if (!splash) visit();
    }
    turns.pause(paused || requiredUpdate);
    if (!paused) {
      final action = _pendingNavigation;
      _pendingNavigation = null;
      if (!requiredUpdate) action?.call();
    }
    syncMusic();
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _splashTimer?.cancel();
    flushVolumes();
    ticker.cancel();
    wallet.flush();
    room.close();
    pin.dispose();
    turns.dispose();
    ads?.dispose();
    audio.dispose();
    super.dispose();
  }

  void start(bool cpu, {bool resume = false}) {
    if (busy || paused) return;
    final MatchState next;
    try {
      final players = panel == 'win' ? g.count : count;
      next = resume ? store.restore() : MatchState(players, cpu);
      if (!resume) store.rememberPlayers(cpu, next.count);
    } on FormatException {
      open('invalid');
      return;
    }
    setState(() {
      playing = true;
      panel = '';
    });
    syncMusic();
    _boardStage = null;
    turns.start(next);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !playing) return;
      await precacheImage(
          const AssetImage('assets/art/crown.webp', package: 'azurium_ui'),
          context);
      if (!mounted || !playing) return;
      await precacheImage(Celebration.trophy, context);
      if (!mounted || !playing || turns.reduced) return;
      await precacheImage(Celebration.confetti, context);
    });
  }

  void ask(bool cpu) {
    setupOrigin = panel;
    count = store.playersFor(cpu);
    open(cpu ? 'cpu' : 'local');
  }

  void open(String s) {
    if (busy) return;
    flushVolumes();
    if (s == 'reset') count = g.count;
    if (s == 'missions') wallet.resetDay();
    if (playing && panel.isEmpty) wallet.flush();
    shopMessage = '';
    setState(() => panel = s);
    turns.enable(playing && panel.isEmpty);
  }

  void leave() {
    if (!busy) {
      _boardStage = null;
      if (online) disconnectRoom();
      turns.enable(false);
      setState(() {
        playing = false;
        panel = '';
      });
      syncMusic();
    }
  }

  void back() {
    if (busy || splash || paused) return;
    if (panel == 'online' && room.active) {
      room.close();
      roomChanged();
      return;
    }
    if (panel == 'cpu' || panel == 'local') {
      open(setupOrigin);
    } else if (panel == 'help' || panel == 'missions' || panel == 'shop') {
      open('settings');
    } else if (panel == 'win') {
      atBreak(leave);
    } else if (!playing && (panel == 'mode' || panel == 'online')) {
      atBreak(() => open(''));
    } else if (panel != '') {
      open('');
    } else if (playing) {
      open(online ? 'leave' : 'pause');
    } else {
      open('exit');
    }
  }

  void click() {
    if (!busy && !paused) {
      ads?.policy.actions++;
      effect('tap');
    }
  }

  void choosePlayers(int n) {
    if (count == n) return;
    setState(() => count = n);
  }

  void changeSettings(double m, double s) {
    final prefs = widget.prefs;
    final restoreMusic = !music && m > 0;
    final restoreSound = !sound && s > 0;
    if (music != (m > 0)) {
      music = m > 0;
      final enabled = music;
      store.write(() => prefs.setBool('music', enabled));
      syncMusic();
    }
    if (sound != (s > 0)) {
      sound = s > 0;
      final enabled = sound;
      if (!sound) audio.silence();
      store.write(() => prefs.setBool('sound', enabled));
    }
    if (restoreMusic ||
        restoreSound ||
        (m > 0 && musicVolume != m) ||
        (s > 0 && soundVolume != s)) {
      if (m > 0) musicVolume = m;
      if (s > 0) soundVolume = s;
      _volumes();
      _volumeTimer?.cancel();
      _volumeTimer = Timer(const Duration(milliseconds: 220), flushVolumes);
    }
  }

  void flushVolumes() {
    if (_volumeTimer == null) return;
    _volumeTimer!.cancel();
    _volumeTimer = null;
    final prefs = widget.prefs, m = musicVolume, s = soundVolume;
    store.write(() => prefs.setDouble('musicVolume', m));
    store.write(() => prefs.setDouble('soundVolume', s));
  }

  Widget? _boardStage, _menuStage;
  (bool, int)? _menuState;

  // Reuse the underlying subtree while only a modal changes.
  Widget stage() {
    if (splash) return const OriginalSplash();
    if (playing) {
      return _boardStage ??= SafeArea(
          child: ListenableBuilder(
              listenable: turns, builder: (_, child) => board()));
    }
    final state = (saved, attendance.count);
    if (_menuState != state) {
      _menuState = state;
      _menuStage = SafeArea(child: menu());
    }
    if (ads == null) return _menuStage!;
    if (!paused && !requiredUpdate && panel.isEmpty)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ads?.menu();
      });
    return Column(children: [
      Expanded(child: _menuStage!),
      if (ads!.ready)
        SafeArea(
            top: false,
            child: Offstage(
                offstage: panel.isNotEmpty || requiredUpdate,
                child: const MenuBanner()))
    ]);
  }

  Widget menu() {
    return ui.CrownMenu(
        background: false,
        daily: widget.dailyLogin
            ? ui.Press(
                label: 'Absen harian',
                click: click,
                action: () => open('daily'),
                child: Container(
                    width: 48,
                    height: 48,
                    decoration:
                        ui.enamel(attendance.count == 14 ? ui.amber : ui.ocean),
                    child: Icon(
                        attendance.count == 14
                            ? Icons.workspace_premium_rounded
                            : Icons.calendar_month_rounded,
                        color: Colors.white)))
            : null,
        illustration: const OriginalMenuArt(),
        saved: saved,
        click: click,
        start: () {
          if (saved) {
            start(false, resume: true);
          } else {
            open('mode');
          }
        },
        local: () => ask(false),
        bot: () => ask(true),
        online: () => open('online'),
        settings: () => open('settings'));
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (ads?.showing == true) return;
        if (requiredUpdate) {
          if (!didPop) SystemNavigator.pop();
          return;
        }
        if (!didPop && !busy && !paused && !splash) {
          click();
          back();
        }
      },
      child: Scaffold(
          backgroundColor: const Color(0xff062694),
          body: TickerMode(
              enabled: !paused,
              child: Stack(fit: StackFit.expand, children: [
                ui.Lagoon(
                    protectControls: false,
                    child: ExcludeSemantics(
                        excluding: panel.isNotEmpty || requiredUpdate,
                        child: IgnorePointer(
                            ignoring:
                                panel.isNotEmpty || paused || requiredUpdate,
                            child: Stack(fit: StackFit.expand, children: [
                              if (playing && wallet.bg > 0)
                                RepaintBoundary(
                                    child:
                                        CustomPaint(painter: Vista(wallet.bg))),
                              RepaintBoundary(child: stage())
                            ])))),
                if (panel.isNotEmpty || requiredUpdate)
                  const ColoredBox(color: Color(0x97031d51)),
                IgnorePointer(
                    ignoring: paused,
                    child: requiredUpdate
                        ? updatePanel()
                        : panel.isEmpty
                            ? const SizedBox.shrink()
                            : dialog())
              ]))));
}
