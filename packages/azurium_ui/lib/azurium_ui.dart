import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
export 'dice.dart';
export 'effects.dart';
export 'table.dart';

const navy = Color(0xff103887),
    ocean = Color(0xff0577ff),
    coral = Color(0xffff2619),
    mint = Color(0xff67d900),
    amber = Color(0xffff9c00),
    plum = Color(0xff9635ed);
const family = 'packages/azurium_ui/Nunito';
TextStyle title(double size, [Color color = navy]) => TextStyle(
    fontSize: size,
    fontFamily: family,
    fontWeight: FontWeight.w700,
    color: color,
    height: 1.16);

class Lagoon extends StatelessWidget {
  final Widget child;
  final bool protectControls;
  const Lagoon({super.key, this.protectControls = true, required this.child});
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        Image.asset('assets/art/lagoon.webp',
            package: 'azurium_ui',
            fit: BoxFit.cover,
            excludeFromSemantics: true),
        const DecoratedBox(
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
              Colors.transparent,
              Color(0x05003183),
              Color(0x66003183)
            ]))),
        protectControls ? SafeArea(child: child) : child
      ]);
}

class Press extends StatefulWidget {
  final VoidCallback action, click;
  final Widget child;
  final String label;
  final String? actionId;
  const Press(
      {super.key,
      this.actionId,
      required this.action,
      required this.click,
      required this.child,
      required this.label});
  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> with SingleTickerProviderStateMixin {
  late final ctrl = AnimationController.unbounded(vsync: this, value: 1);
  bool held = false;
  int? pointer;
  TickerFuture? compression;
  void down() {
    held = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      if (ctrl.value > .994) ctrl.value = .994;
      compression = ctrl.animateTo(.96,
          duration: const Duration(milliseconds: 50), curve: Curves.easeOut);
    }
  }

  void release() {
    held = false;
    compression = null;
    if (ctrl.value != 1 || ctrl.isAnimating) {
      ctrl.animateWith(SpringSimulation(
          const SpringDescription(mass: 1, stiffness: 520, damping: 31),
          ctrl.value,
          1,
          0));
    }
  }

  void trigger() {
    if (!held) down();
    final press = compression;
    if (press == null) {
      release();
    } else {
      press.then((_) {
        if (mounted && press == compression) release();
      });
    }
    widget.click();
    widget.action();
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
      key: ValueKey('action-${widget.actionId ?? widget.label}'),
      button: true,
      label: widget.label,
      onTap: trigger,
      excludeSemantics: true,
      child: Listener(
          onPointerDown: (event) {
            if (pointer != null || event.buttons != 1) return;
            pointer = event.pointer;
            down();
          },
          onPointerCancel: (event) {
            if (pointer == event.pointer) {
              pointer = null;
              release();
            }
          },
          onPointerUp: (event) {
            if (pointer != event.pointer) return;
            pointer = null;
            // A scroll can win before GestureDetector sends onTapDown.
            // Wait for compression even if no tap callback arrives.
            final press = compression;
            if (press == null) {
              held = false;
            } else {
              press.then((_) {
                if (mounted && pointer == null && press == compression)
                  release();
              });
            }
          },
          child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapCancel: release,
              onTap: trigger,
              child: ScaleTransition(
                  scale: ctrl, child: RepaintBoundary(child: widget.child)))));
}

const pearl = Color(0xffdbe5ff);
Color edge(Color tone) => tone == mint
    ? const Color(0xff086817)
    : tone == amber
        ? const Color(0xffa23b00)
        : tone == coral
            ? const Color(0xffa60b11)
            : tone == plum
                ? const Color(0xff491190)
                : tone == pearl
                    ? const Color(0xff95aad8)
                    : const Color(0xff0638af);

TextStyle embossed(double size, Color outline) => title(size, Colors.white)
        .copyWith(fontWeight: FontWeight.w900, letterSpacing: -.25, shadows: [
      for (final x in [-1.45, 0.0, 1.45])
        for (final y in [-1.45, 0.0, 1.45])
          Shadow(color: outline, offset: Offset(x, y + .45), blurRadius: 1),
      Shadow(color: outline, offset: const Offset(0, 2.6), blurRadius: 2)
    ]);

BoxDecoration enamel(Color tone, {double radius = 28}) => BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              tone == mint
                  ? const Color(0xffc4ff33)
                  : tone == ocean
                      ? const Color(0xff43d4ff)
                      : Color.lerp(tone, Colors.white, .37)!,
              tone,
              Color.lerp(tone, edge(tone), .19)!,
              Color.lerp(tone, Colors.white, .28)!
            ],
            stops: const [
              0,
              .09,
              .64,
              .9,
              1
            ]),
        border:
            Border.all(color: Color.lerp(tone, Colors.white, .36)!, width: 1.6),
        boxShadow: [
          BoxShadow(color: edge(tone), spreadRadius: 1.3),
          BoxShadow(
              color: edge(tone), offset: const Offset(0, 3), spreadRadius: 1),
          const BoxShadow(
              color: Color(0x55002269), blurRadius: 6, offset: Offset(0, 6))
        ]);

class Jewel extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final VoidCallback action, click;
  final String? actionId, description;
  final bool compact;
  const Jewel(this.label, this.icon, this.color, this.action, this.click,
      {super.key, this.actionId, this.description, this.compact = false});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Press(
          action: action,
          click: click,
          label: description ?? label,
          actionId: actionId ?? label,
          child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: EdgeInsets.symmetric(
                  horizontal: compact ? 6 : 10, vertical: 6),
              decoration: enamel(color),
              child: Row(children: [
                if (icon != null) ...[
                  SizedBox(
                      width: compact ? 24 : 42,
                      child: Icon(
                          label == 'Bantuan' ? Icons.help_rounded : icon,
                          color: Colors.white,
                          size: compact ? 22 : 34,
                          shadows: [
                            Shadow(
                                color: edge(color),
                                blurRadius: 3,
                                offset: const Offset(0, 2))
                          ])),
                  const SizedBox(width: 4)
                ],
                Expanded(
                    child: Text(label,
                        textAlign: TextAlign.center,
                        style: embossed(compact ? 15 : 20, edge(color)))),
                if (!compact && icon != null)
                  SizedBox(
                      width: label == 'Main Online' ? 28 : 18,
                      child: label == 'Main Online'
                          ? const Icon(Icons.wifi_rounded, color: Colors.white)
                          : null)
              ]))));
}

class CrownMenu extends StatelessWidget {
  final bool saved, background;
  final Widget? illustration, daily;
  final VoidCallback click, start, bot, online, local, settings;
  const CrownMenu(
      {super.key,
      this.background = true,
      this.illustration,
      this.daily,
      required this.saved,
      required this.click,
      required this.start,
      required this.bot,
      required this.online,
      required this.local,
      required this.settings});
  @override
  Widget build(BuildContext context) {
    final content = LayoutBuilder(builder: (context, box) {
      final compact = box.maxHeight < 565;
      final headerHeight = (box.maxHeight - 310)
          .clamp(144.0, box.maxWidth.clamp(160.0, 525.0))
          .toDouble();

      return SingleChildScrollView(
          child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Stack(alignment: Alignment.topCenter, children: [
                      if (illustration != null)
                        SizedBox(
                            height: headerHeight,
                            width: box.maxWidth,
                            child: Center(
                                child: AspectRatio(
                                    aspectRatio: 900 / 842,
                                    child: illustration))),
                      if (daily != null)
                        Positioned(top: 6, left: 12, child: daily!),
                      Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 6, 12, 0),
                              child: Press(
                                  label: 'Pengaturan',
                                  click: click,
                                  action: settings,
                                  child: Container(
                                      width: 48,
                                      height: 48,
                                      decoration: enamel(ocean, radius: 25),
                                      child: const Icon(Icons.settings_rounded,
                                          color: Colors.white))))),
                    ]),
                    if (illustration == null)
                      SizedBox(
                          height: compact
                              ? (box.maxHeight - 363)
                                  .clamp(92.0, 165.0)
                                  .toDouble()
                              : (box.maxHeight * .32)
                                  .clamp(122.0, 278.0)
                                  .toDouble(),
                          width: box.maxWidth * .84,
                          child: Image.asset('assets/art/crown.webp',
                              package: 'azurium_ui',
                              semanticLabel: 'Ludo Games')),
                    Padding(
                        padding: EdgeInsets.fromLTRB(
                            box.maxWidth * .145, 14, box.maxWidth * .145, 6),
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 305),
                            child: Column(children: [
                              Jewel(saved ? 'Lanjutkan' : 'Mulai',
                                  Icons.play_arrow_rounded, mint, start, click),
                              Jewel('Vs Komputer', Icons.smart_toy_rounded,
                                  ocean, bot, click),
                              Jewel('Main Online', Icons.public_rounded, amber,
                                  online, click,
                                  description: 'Main Online'),
                              Jewel('Mabar', Icons.groups_rounded, plum, local,
                                  click),
                            ]))),
                    Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                  width: 48,
                                  child: Divider(
                                      color: Colors.cyanAccent, thickness: 2)),
                              const SizedBox(width: 8),
                              Flexible(
                                  child: Text('Azurium Digital Studio',
                                      style: title(14, Colors.white).copyWith(
                                          shadows: const [
                                            Shadow(
                                                color: navy,
                                                blurRadius: 4,
                                                offset: Offset(0, 1))
                                          ]))),
                              const SizedBox(width: 8),
                              const SizedBox(
                                  width: 48,
                                  child: Divider(
                                      color: Colors.cyanAccent, thickness: 2))
                            ]))
                  ])));
    });
    return background ? Lagoon(child: content) : content;
  }
}

class PearlPanel extends StatelessWidget {
  final String heading;
  final Widget body;
  final VoidCallback close, click;
  const PearlPanel(
      {super.key,
      required this.heading,
      required this.body,
      required this.close,
      required this.click});
  @override
  Widget build(BuildContext context) {
    final settings = heading == 'Pengaturan';
    return SafeArea(
        child: Center(
            child: Material(
                color: Colors.transparent,
                child: Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                                top: 21,
                                child: DecoratedBox(
                                    decoration: BoxDecoration(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                                top: Radius.circular(24)),
                                        gradient: const LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Color(0xff9bffff),
                                              ocean,
                                              Color(0xff0454d5)
                                            ])))),
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 39),
                                child: Container(
                                    decoration: enamel(ocean),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 9, horizontal: 6),
                                    constraints:
                                        const BoxConstraints(minHeight: 49),
                                    child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (settings) ...[
                                            const Icon(Icons.settings_rounded,
                                                size: 30,
                                                color: Colors.white,
                                                shadows: [
                                                  Shadow(
                                                      color: navy,
                                                      blurRadius: 4,
                                                      offset: Offset(0, 2))
                                                ]),
                                            const SizedBox(width: 7)
                                          ],
                                          Flexible(
                                              child: Text(heading,
                                                  textAlign: TextAlign.center,
                                                  style: embossed(
                                                      22, edge(ocean))))
                                        ]))),
                            Positioned(
                                right: -7,
                                top: 0,
                                child: Press(
                                    label: 'Tutup dialog',
                                    actionId: '×',
                                    action: close,
                                    click: click,
                                    child: Container(
                                        width: 48,
                                        height: 48,
                                        padding: const EdgeInsets.all(4),
                                        decoration: enamel(ocean),
                                        child: Container(
                                            decoration: enamel(coral),
                                            child: const Icon(
                                                Icons.close_rounded,
                                                size: 31,
                                                color: Colors.white)))))
                          ]),
                      Flexible(
                          child: Container(
                              decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(25)),
                                  color: ocean,
                                  border: const Border(
                                      bottom: BorderSide(
                                          color: Color(0xff39cfff), width: 3)),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Color(0xff053694),
                                        offset: Offset(0, 4)),
                                    BoxShadow(
                                        color: Colors.black38,
                                        blurRadius: 9,
                                        offset: Offset(0, 9))
                                  ]),
                              padding: const EdgeInsets.fromLTRB(6, 0, 6, 5),
                              child: Container(
                                  width: double.infinity,
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xfff8faff),
                                            Color(0xffe9f1ff),
                                            Color(0xffd1dfff)
                                          ]),
                                      border: Border.all(
                                          color: const Color(0xffa6c5ff),
                                          width: 2),
                                      borderRadius: const BorderRadius.vertical(
                                          bottom: Radius.circular(20),
                                          top: Radius.circular(9))),
                                  child: SingleChildScrollView(
                                      padding: const EdgeInsets.fromLTRB(
                                          13, 12, 13, 5),
                                      child: body))))
                    ])))));
  }
}

class SoundSettings extends StatefulWidget {
  final double music, sfx, previousMusic, previousSfx;
  final int count;
  final bool showPlayerCount;
  final void Function(double music, double sfx, int count) changed;
  final VoidCallback close, click, help, exit;
  final VoidCallback? reset, privacy;
  final Widget? extras;
  const SoundSettings(
      {super.key,
      this.previousMusic = .6,
      this.previousSfx = .8,
      required this.music,
      required this.sfx,
      required this.count,
      this.showPlayerCount = true,
      required this.changed,
      required this.close,
      required this.click,
      required this.help,
      required this.exit,
      this.privacy,
      this.extras,
      this.reset});
  @override
  State<SoundSettings> createState() => _SoundSettingsState();
}

class _SoundSettingsState extends State<SoundSettings> {
  late final levels = [widget.music, widget.sfx];
  late final previous = [
    widget.music > 0 ? widget.music : widget.previousMusic,
    widget.sfx > 0 ? widget.sfx : widget.previousSfx
  ];
  late int players = widget.count;
  void notify() => widget.changed(levels[0], levels[1], players);
  void level(int index, double value) {
    setState(() {
      levels[index] = value;
      if (value > 0) previous[index] = value;
    });
    notify();
  }

  Widget channel(int i) {
    final name = i == 0 ? 'Musik' : 'Efek suara';
    final on = levels[i] > 0;
    return Column(children: [
      Row(children: [
        Icon(i == 0 ? Icons.music_note_rounded : Icons.volume_up_rounded,
            color: edge(ocean), size: 34),
        const SizedBox(width: 7),
        Expanded(
            child: Text(name,
                style: title(17).copyWith(fontWeight: FontWeight.w900))),
        Press(
            label: (on ? 'Matikan ' : 'Aktifkan ') + name,
            click: widget.click,
            action: () => level(i, on ? 0 : previous[i]),
            child: SizedBox(
                width: 100,
                height: 48,
                child: Center(
                    child: Container(
                        height: 33,
                        decoration: enamel(pearl),
                        child: Row(children: [
                          for (final enabled in [true, false])
                            Expanded(
                                child: Container(
                                    alignment: Alignment.center,
                                    decoration: on == enabled
                                        ? enamel(enabled ? mint : coral)
                                        : null,
                                    child: FittedBox(
                                        child: Text(enabled ? 'ON' : 'OFF',
                                            style: on == enabled
                                                ? embossed(
                                                    14,
                                                    edge(
                                                        enabled ? mint : coral))
                                                : title(14,
                                                    const Color(0xff647da7))))))
                        ])))))
      ]),
      SizedBox(
          height: compactActions ? 24 : 32,
          child: Row(children: [
            Expanded(
                child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                        trackHeight: 7,
                        activeTrackColor: ocean,
                        inactiveTrackColor: const Color(0xffc5e2fa),
                        thumbColor: ocean,
                        overlayColor: const Color(0x22056ce0)),
                    child: Semantics(
                        label: name,
                        child: Slider(
                            value: levels[i],
                            onChangeStart: (_) => widget.click(),
                            onChanged: (v) => level(i, v))))),
            SizedBox(
                width: 45,
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('${(levels[i] * 100).round()}%',
                        style: title(13))))
          ]))
    ]);
  }

  bool get compactActions =>
      widget.reset != null &&
      MediaQuery.sizeOf(context).height -
              MediaQuery.paddingOf(context).vertical <
          570 &&
      MediaQuery.textScalerOf(context).scale(16) <= 18;

  @override
  Widget build(BuildContext context) => PearlPanel(
      heading: 'Pengaturan',
      close: widget.close,
      click: widget.click,
      body: Column(children: [
        channel(0),
        const Divider(height: 1, color: Color(0xffb4c8ec)),
        channel(1),
        const Divider(color: Color(0xffb6daf1)),
        if (widget.showPlayerCount) ...[
          Text(
              widget.reset == null
                  ? 'Jumlah pemain'
                  : 'Jumlah pemain saat reset',
              style: title(17).copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          PlayerChoices(
              players: players,
              click: widget.click,
              select: (n) {
                setState(() => players = n);
                notify();
              }),
        ],
        SizedBox(height: compactActions ? 12 : 19),
        if (compactActions)
          Row(children: [
            Expanded(
                child: Jewel('Reset', Icons.refresh_rounded, mint,
                    widget.reset!, widget.click,
                    actionId: 'Reset', compact: true)),
            const SizedBox(width: 8),
            Expanded(
                child: Jewel('Bantuan', Icons.help_outline_rounded, ocean,
                    widget.help, widget.click,
                    compact: true))
          ])
        else ...[
          if (widget.reset != null)
            Jewel('Reset', Icons.refresh_rounded, mint, widget.reset!,
                widget.click,
                actionId: 'Reset'),
          Jewel('Bantuan', Icons.help_outline_rounded,
              widget.reset == null ? mint : ocean, widget.help, widget.click)
        ],
        if (!compactActions && widget.extras != null) widget.extras!,
        if (widget.privacy != null)
          Jewel('Privasi iklan', Icons.privacy_tip_rounded, ocean,
              widget.privacy!, widget.click),
        Jewel(widget.reset == null ? 'Keluar' : 'Simpan & keluar',
            Icons.logout_rounded, coral, widget.exit, widget.click),
        if (compactActions && widget.extras != null) widget.extras!
      ]));
}

class PlayerChoices extends StatelessWidget {
  final int players;
  final VoidCallback click;
  final ValueChanged<int> select;
  const PlayerChoices(
      {super.key,
      required this.players,
      required this.click,
      required this.select});
  @override
  Widget build(BuildContext context) => Row(children: [
        for (int n = 2; n <= 4; n++)
          Expanded(
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Press(
                      actionId: '${n}P',
                      label: '$n pemain${players == n ? ", terpilih" : ""}',
                      click: click,
                      action: () => select(n),
                      child: Container(
                          alignment: Alignment.center,
                          constraints: const BoxConstraints(minHeight: 48),
                          decoration:
                              enamel(players == n ? ocean : pearl, radius: 25),
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('${n}P',
                                        style: players == n
                                            ? embossed(17, navy)
                                            : title(17))
                                  ]))))))
      ]);
}

class TeamBadge extends StatelessWidget {
  final Color team;
  final String name;
  final Widget avatar;
  final Widget? die;
  final int finished;
  final bool active;
  const TeamBadge(
      {super.key,
      required this.team,
      required this.name,
      required this.avatar,
      this.die,
      required this.finished,
      required this.active});
  @override
  Widget build(BuildContext context) => Semantics(
      label: '$name, $finished dari 4 finis${active ? ", sedang bermain" : ""}',
      explicitChildNodes: true,
      child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 155),
          decoration:
              enamel(active ? team : Color.lerp(team, navy, .24)!, radius: 18),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(children: [
            SizedBox.square(dimension: 25, child: avatar),
            const SizedBox(width: 5),
            Expanded(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(name, style: embossed(14, navy))),
                  Row(children: [
                    if (active)
                      const Icon(Icons.play_arrow_rounded,
                          color: Color(0xffffeb84), size: 16),
                    Flexible(
                        child:
                            Text('$finished/4', style: title(13, Colors.white)))
                  ])
                ])),
            if (die != null) die!
          ])));
}

Widget islandTransition(BuildContext context, Animation<double> animation,
    Animation<double> secondary, Widget child) {
  if (MediaQuery.disableAnimationsOf(context)) return child;
  final progress = animation.drive(CurveTween(curve: Curves.easeOutCubic));
  return FadeTransition(
      opacity: progress,
      child: ScaleTransition(
          scale: Tween<double>(begin: .925, end: 1).animate(progress),
          child: child));
}
