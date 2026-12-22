part of '../../../app/game.dart';

extension _Board on _Game {
  Widget tap(String title, VoidCallback action, Widget child,
          [String? description]) =>
      GameButton(
          title: title,
          description: description,
          click: click,
          onTap: () {
            if (!paused && !busy && panel.isEmpty) action();
          },
          child: child);

  Widget nav(String label, IconData icon, VoidCallback action) {
    final button = Container(
        width: 48,
        height: 48,
        decoration: ui.enamel(busy ? ui.navy : ui.ocean, radius: 22),
        child: Icon(icon, color: busy ? Colors.white54 : Colors.white));
    return busy ? ExcludeSemantics(child: button) : tap(label, action, button);
  }

  Widget card(int player) {
    if (player >= g.count) return const SizedBox.shrink();
    final team = g.team(player * 4), active = g.turn == player;
    final who = g.cpu && player > 0 ? 'Bot' : 'Pemain';
    final ready = active && turns.canRoll;
    final die = Center(
        child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: ready ? Colors.amber : const Color(0xffa4bde4),
                    width: 2),
                boxShadow: [
                  BoxShadow(
                      color: ready ? Colors.yellowAccent : ui.navy,
                      blurRadius: ready ? 6 : 2,
                      offset: const Offset(0, 2))
                ]),
            child: CustomPaint(painter: CardDie(turns.faces[player]))));
    return ui.TeamBadge(
        die: SizedBox.square(
            key: diceKeys[player],
            dimension: 48,
            child: ready
                ? tap('Lempar dadu', turns.human, die,
                    'Lempar sekarang, pemain ${player + 1}, ${names[team]}')
                : Semantics(label: 'Dadu ${turns.faces[player]}', child: die)),
        team: colors[team],
        name: '$who ${player + 1}',
        finished: g.done(player),
        active: active,
        avatar: CustomPaint(painter: HeroArt(team, active)));
  }

  Widget badges(int left, int right) => Row(children: [
        Expanded(child: card(left)),
        const SizedBox(width: 10),
        Expanded(child: card(right))
      ]);

  List<Widget> pieces(double size) {
    final unit = size / 13;
    final moving = turns.moving, step = turns.step;
    final choices = turns.available && !g.bot ? g.choices : const <int>[];
    final groups = <Offset, List<int>>{};
    for (int i = 0; i < g.pos.length; i++) {
      final p = moving == i ? step : g.pos[i];
      if (p == 47) continue;
      groups
          .putIfAbsent(slot(g.team(i), i % 4, p, size: size), () => [])
          .add(i);
    }
    final result = <Widget>[];
    for (final e in groups.entries) {
      final ids = e.value;
      for (final i in ids) {
        final can = choices.contains(i);
        final k = ids.indexOf(i);
        final columns = sqrt(ids.length).ceil();
        final rows = (ids.length / columns).ceil();
        final w = ids.length == 1
            ? (g.pos[i] < 0 && moving != i ? unit * 1.29 : unit * .98)
            : min(unit * .72, unit * 1.32 / columns);
        final dx = (k % columns - (columns - 1) / 2) * w * .72;
        final dy = (k ~/ columns - (rows - 1) / 2) * w * .60;
        final hero = CustomPaint(painter: HeroArt(g.team(i), can));
        final avatar = can && g.pos[i] < 0
            ? Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
                hero,
                Positioned(
                    top: -w * .23,
                    right: -w * .1,
                    child: Container(
                        decoration: const BoxDecoration(
                            color: ui.navy, shape: BoxShape.circle),
                        child: Icon(Icons.north_east_rounded,
                            size: w * .52, color: Colors.yellowAccent)))
              ])
            : hero;
        result.add(
          AnimatedPositioned(
            key: ValueKey(i),
            duration: turns.reduced
                ? Duration.zero
                : const Duration(milliseconds: 210),
            curve: Curves.easeOut,
            left: e.key.dx + dx - w / 2,
            top: e.key.dy + dy - w * .59,
            width: w,
            height: w * 1.13,
            child: moving == i && !turns.reduced
                ? TweenAnimationBuilder<double>(
                    key: ValueKey(step),
                    tween: Tween(begin: 0, end: pi),
                    duration: const Duration(milliseconds: 210),
                    builder: (_, v, child) => Transform.translate(
                      offset: Offset(0, -sin(v) * unit * .34),
                      child: child,
                    ),
                    child: avatar,
                  )
                : can
                    ? tap(
                        'Pion $i',
                        () => turns.select(i),
                        turns.reduced
                            ? avatar
                            : TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: 1),
                                duration: const Duration(milliseconds: 850),
                                builder: (_, t, child) => Transform.translate(
                                    offset: Offset(
                                        0, -w * .10 * pow(sin(t * pi * 2), 2)),
                                    child: child),
                                child: avatar),
                        pawnLabel(i))
                    : IgnorePointer(child: avatar),
          ),
        );
      }
    }
    return result;
  }

  String pawnLabel(int i) =>
      'Pion ${i % 4 + 1} ${names[g.team(i)]}, ${g.pos[i] < 0 ? "keluar markas" : "ke petak ${g.target(i)}"}';

  Widget rollBubble(int team, {bool header = false}) {
    final top = team < 2;
    final left = !header || team == 0;
    return ValueListenableBuilder<int>(
        key: const ValueKey('roll-bubble'),
        valueListenable: turns.seconds,
        builder: (_, seconds, child) {
          final urgent = seconds <= 5;
          return Semantics(
              label: 'Ketuk dadu ${names[team]}, otomatis dalam $seconds detik',
              excludeSemantics: true,
              child: CustomPaint(
                  painter: _SpeechTail(top, left),
                  child: Container(
                      height: 39,
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: ui.navy, width: 2)),
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.casino_rounded,
                                color: colors[team], size: 22),
                            const SizedBox(width: 5),
                            Text('Lempar yuk!', style: ui.title(16)),
                            const SizedBox(width: 6),
                            Container(
                                alignment: Alignment.center,
                                width: 29,
                                height: 29,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: urgent
                                        ? const Color(0xffc61a32)
                                        : ui.navy),
                                child: Text('$seconds',
                                    style: ui.title(15, Colors.white)))
                          ])))));
        });
  }

  Widget alignedBubble(int team) => Row(children: [
        if (team == 1 || team == 2) const Spacer(),
        Expanded(
            child:
                Align(alignment: Alignment.topLeft, child: rollBubble(team))),
        if (team == 0 || team == 3) const Spacer(),
      ]);

  Widget controls() {
    if (turns.available && !g.bot && g.pending != 0) {
      return Row(children: [
        for (final i in g.choices)
          Expanded(
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: tap(
                      'Pintasan pion $i',
                      () => turns.select(i),
                      Container(
                          height: 52,
                          alignment: Alignment.center,
                          decoration: ui.enamel(ui.mint, radius: 18),
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('P${i % 4 + 1}',
                                  style: ui.title(20, Colors.white)))),
                      pawnLabel(i))))
      ]);
    }
    if (turns.canRoll) {
      final team = g.team(g.turn * 4);
      return team < 2 ? const SizedBox.shrink() : alignedBubble(team);
    }
    return Container(
        height: 54,
        alignment: Alignment.center,
        decoration: ui.enamel(ui.navy),
        child: FittedBox(
            child: Text(turns.hint.isEmpty ? 'Menunggu…' : turns.hint,
                style: ui.title(18, Colors.white))));
  }

  Offset flightSource(double size) {
    final from =
        diceKeys[g.turn].currentContext?.findRenderObject() as RenderBox?;
    final to = gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (from != null && to != null && from.hasSize && to.hasSize) {
      return to
          .globalToLocal(from.localToGlobal(from.size.center(Offset.zero)));
    }
    final team = g.team(g.turn * 4);
    return Offset(team == 0 || team == 3 ? 0 : size, team < 2 ? 0 : size);
  }

  Widget board() {
    final team = names[g.team(g.turn * 4)];
    final id = turns.rollId;
    final status = busy
        ? 'Giliran $team'
        : g.bot
            ? 'Giliran bot'
            : g.pending > 0
                ? (g.pending == 6 && g.choices.any((i) => g.pos[i] < 0)
                    ? '6 • Bisa keluar markas!'
                    : 'Dadu ${g.pending} • Pilih pion')
                : 'Giliran $team';
    return Stack(fit: StackFit.expand, children: [
      Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: LayoutBuilder(builder: (context, box) {
                final compact = box.maxHeight < 580;
                final extra =
                    box.maxHeight - box.maxWidth - (g.count > 2 ? 300 : 240);
                final separateBubble = box.maxHeight - box.maxWidth > 350;
                final gap = SizedBox(height: compact ? 8 : 14);
                return Padding(
                    padding: EdgeInsets.fromLTRB(
                        10, compact ? 4 : 10, 10, compact ? 9 : 16),
                    child: Column(children: [
                      Row(children: [
                        nav('Kembali', Icons.home_rounded, leave),
                        Expanded(
                            child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: !separateBubble &&
                                        turns.canRoll &&
                                        g.team(g.turn * 4) < 2
                                    ? Align(
                                        alignment: g.turn == 0
                                            ? Alignment.centerLeft
                                            : Alignment.centerRight,
                                        child: rollBubble(g.turn, header: true))
                                    : Semantics(
                                        liveRegion: true,
                                        container: true,
                                        excludeSemantics: true,
                                        label:
                                            'Pemain ${g.turn + 1}, $team. ${busy ? turns.hint : status}',
                                        child: Container(
                                            height: 46,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 7, vertical: 3),
                                            decoration: BoxDecoration(
                                                color: const Color(0xda07285e),
                                                borderRadius:
                                                    BorderRadius.circular(21),
                                                border: Border.all(
                                                    color:
                                                        const Color(0xffbcefff),
                                                    width: 1.5)),
                                            child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(status,
                                                    style: ui.title(17, Colors.white))))))),
                        nav('Pengaturan', Icons.settings_rounded,
                            () => open('settings'))
                      ]),
                      gap,
                      if (extra > 140)
                        SizedBox(
                            height: min(115, (extra - 54) * .66),
                            child: Image.asset('assets/art/crown.webp',
                                package: 'azurium_ui',
                                excludeFromSemantics: true)),
                      Expanded(
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                            if (separateBubble)
                              SizedBox(
                                  height: 54,
                                  child: turns.canRoll && g.team(g.turn * 4) < 2
                                      ? alignedBubble(g.turn)
                                      : null),
                            badges(0, g.count == 2 ? 4 : 1),
                            gap,
                            Flexible(
                                child: ui.IslandBoard(
                                    overlay: (size) => Stack(
                                            clipBehavior: Clip.none,
                                            key: gridKey,
                                            children: [
                                              ...pieces(size),
                                              if (turns.flight != null)
                                                Positioned.fill(
                                                    child: ui.DiceFlight(
                                                        key: ValueKey(
                                                            'roll-$id'),
                                                        origin:
                                                            flightSource(size),
                                                        result: turns.flight!,
                                                        onImpact: () =>
                                                            turns.impact(id),
                                                        onLanded: () =>
                                                            turns.land(id))),
                                              if (g.pending == 6 &&
                                                  !turns.reduced &&
                                                  !busy &&
                                                  !g.bot)
                                                const Positioned.fill(
                                                    child: IgnorePointer(
                                                        child: PartyBurst()))
                                            ]))),
                            gap,
                            badges(3, g.count == 2 ? 1 : 2),
                            gap,
                            SizedBox(
                                height: 54,
                                child: Center(
                                    child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                            maxWidth: turns.canRoll
                                                ? box.maxWidth
                                                : 390),
                                        child: controls())))
                          ]))
                    ]));
              }))),
    ]);
  }
}

class _SpeechTail extends CustomPainter {
  final bool top, left;
  const _SpeechTail(this.top, this.left);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (!left) {
      canvas.translate(size.width * .68, 0);
      canvas.scale(-1, 1);
    }
    if (!top) {
      canvas.translate(0, size.height);
      canvas.scale(1, -1);
    }
    final h = size.height;
    final path = Path()
      ..moveTo(17, h - 4)
      ..quadraticBezierTo(14, h + 5, 4, h + 12)
      ..quadraticBezierTo(26, h + 11, 36, h - 3);
    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
        path,
        Paint()
          ..color = ui.navy
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpeechTail old) => top != old.top || left != old.left;
}
