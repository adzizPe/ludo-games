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

part 'dialogs.dart';
part '../features/gameplay/presentation/board.dart';

class Game extends StatefulWidget {
  final SharedPreferences prefs;
  final GameAudio? audio;
  final Random? random;
  final bool dailyLogin, adsEnabled;
  final Future<bool?> Function()? checkUpdate, openStore;
  const Game(this.prefs,
      {this.dailyLogin = false,
      this.adsEnabled = false,
      this.checkUpdate,
      this.openStore,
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
  final gridKey = GlobalKey();
  final diceKeys = List.generate(4, (_) => GlobalKey());
  MatchState get g => turns.game;
  bool get busy => turns.busy;
  bool splash = true, playing = false, paused = false;
  late bool music = store.flag('music'), sound = store.flag('sound');
  late double musicVolume = store.volume('musicVolume'),
      soundVolume = store.volume('soundVolume');
  late int count = store.players;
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
    turns.dispose();
    ads?.dispose();
    audio.dispose();
    super.dispose();
  }

  void start(bool cpu, {bool resume = false}) {
    if (busy || paused) return;
    final MatchState next;
    try {
      next = resume ? store.restore() : MatchState(count, cpu);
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
    if (saved) {
      open(cpu ? 'cpu' : 'local');
    } else {
      start(cpu);
    }
  }

  void open(String s) {
    if (busy) return;
    flushVolumes();
    setState(() => panel = s);
    turns.enable(playing && panel.isEmpty);
  }

  void leave() {
    if (!busy) {
      _boardStage = null;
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
    if (panel == 'help') {
      open('settings');
    } else if (panel == 'win') {
      atBreak(leave);
    } else if (!playing && (panel == 'mode' || panel == 'online')) {
      atBreak(() => open(''));
    } else if (panel != '') {
      open('');
    } else if (playing) {
      open('pause');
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
    store.write(() => widget.prefs.setInt('players', n));
  }

  void changeSettings(double m, double s, int n) {
    choosePlayers(n);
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
                            child: RepaintBoundary(child: stage())))),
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
