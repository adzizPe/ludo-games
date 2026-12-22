import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:azurium_ui/azurium_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: Demo()));
}

class Demo extends StatefulWidget {
  const Demo({super.key});
  @override
  State<Demo> createState() => _Demo();
}

class _Demo extends State<Demo> {
  final fx = IslandEffects();
  double music = .5;
  int players = 2, face = 0;
  bool table = false, rolling = false;
  @override
  void dispose() {
    fx.dispose();
    super.dispose();
  }

  void enter() => setState(() {
        table = true;
        face = 0;
      });
  void roll() {
    if (rolling) return;
    setState(() {
      face = 1 + Random().nextInt(6);
      rolling = true;
    });
  }

  void info(String message) {
    showDialog<void>(
        context: context,
        useSafeArea: false,
        builder: (ctx) => PearlPanel(
            heading: 'Demo Ludo',
            body: Text(message, style: title(17)),
            click: fx.click,
            close: () => Navigator.pop(ctx)));
  }

  void settings() {
    showDialog<void>(
        context: context,
        useSafeArea: false,
        builder: (ctx) => SoundSettings(
            music: music,
            sfx: fx.volume,
            count: players,
            click: fx.click,
            changed: (m, s, p) {
              music = m;
              fx.volume = s;
              players = p;
            },
            close: () => Navigator.pop(ctx),
            help: () => info(
                'Ketuk Lempar dadu untuk mencoba kubus 3D. Demo ini hanya menampilkan desain dan SFX.'),
            exit: () {
              Navigator.pop(ctx);
              if (table) {
                setState(() => table = false);
              } else {
                SystemNavigator.pop();
              }
            },
            reset: table
                ? () {
                    Navigator.pop(ctx);
                    enter();
                  }
                : null));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      body: !table
          ? CrownMenu(
              saved: false,
              click: fx.click,
              start: enter,
              bot: enter,
              local: enter,
              online: () => info('Mode online belum tersedia.'),
              settings: settings)
          : Lagoon(
              child: Stack(fit: StackFit.expand, children: [
              AbsorbPointer(
                  absorbing: rolling,
                  child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Column(children: [
                        Row(children: [
                          Press(
                              label: 'Menu',
                              action: () => setState(() => table = false),
                              click: fx.click,
                              child: const SizedBox.square(
                                  dimension: 54,
                                  child: Icon(Icons.arrow_back_rounded,
                                      color: Colors.white))),
                          Expanded(
                              child: Text('Uji papan',
                                  style: title(22, Colors.white),
                                  textAlign: TextAlign.center)),
                          Press(
                              label: 'Pengaturan',
                              action: settings,
                              click: fx.click,
                              child: const SizedBox.square(
                                  dimension: 54,
                                  child: Icon(Icons.settings_rounded,
                                      color: Colors.white)))
                        ]),
                        Expanded(
                            child: Center(
                                child: IslandBoard(
                                    overlay: (_) => const SizedBox.shrink()))),
                        Semantics(
                            liveRegion: true,
                            child: Text(
                                rolling
                                    ? 'Dadu meluncur…'
                                    : face == 0
                                        ? 'Coba lemparan'
                                        : 'Hasil dadu $face',
                                style: title(21, Colors.white))),
                        const SizedBox(height: 12),
                        Jewel('Lempar dadu', Icons.casino_rounded, mint, roll,
                            fx.click)
                      ]))),
              if (rolling)
                DiceFlight(
                    result: face,
                    onImpact: fx.impact,
                    onLanded: () => setState(() => rolling = false))
            ])));
}
