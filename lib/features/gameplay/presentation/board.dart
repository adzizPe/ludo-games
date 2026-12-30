part of '../../../app/game.dart';

extension _Board on _Game {
  // Rotate the presentation only. Save data, team IDs and routes stay unchanged.
  // Corner 2 is bottom right. Use team rather than seat for diagonal duels.
  int get boardRotation => online ? (2 - g.team(turns.seat * 4)) % 4 : 2;
  int corner(int pawn) => (g.team(pawn) + boardRotation) % 4;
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

  Widget card(int? player) {
    if (player == null) return const SizedBox.shrink();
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
            child: skinDie(wallet.die, turns.faces[player])));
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

  Widget badges(int? left, int? right) => Row(children: [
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
      groups
          .putIfAbsent(slot(corner(i), i % 4, p, size: size), () => [])
          .add(i);
    }
    final result = <Widget>[];
    final targets = <int, Offset>{};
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
        final finished = (moving == i ? step : g.pos[i]) == 47;
        final hero = CustomPaint(
            key: finished ? ValueKey('finished-$i') : null,
            painter: HeroArt(g.team(i), can));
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
        final center = e.key + Offset(dx, dy - w * .025);
        if (can) targets[i] = center;
        final hitWidth = max(48.0, w), hitHeight = max(48.0, w * 1.13);
        final token = SizedBox(width: w, height: w * 1.13, child: avatar);
        final from = turns.returning[i];
        final animate = (moving == i || from != null) && !turns.reduced;
        final travel = animate
            ? slot(corner(i), i % 4, from ?? (step - 1), size: size) - center
            : Offset.zero;
        result.add(
          Positioned(
            key: ValueKey(i),
            left: center.dx - hitWidth / 2,
            top: center.dy - hitHeight / 2,
            width: hitWidth,
            height: hitHeight,
            child: animate
                ? RepaintBoundary(
                    child: TweenAnimationBuilder<double>(
                    key: ValueKey(step),
                    tween: Tween(begin: 0, end: pi),
                    duration: Duration(milliseconds: from == null ? 210 : 320),
                    builder: (_, v, child) => Transform.translate(
                      offset: travel * (1 - v / pi) +
                          Offset(
                              0, -sin(v) * unit * (from == null ? 0.34 : 1.6)),
                      child: child,
                    ),
                    child: IgnorePointer(
                        child: RepaintBoundary(child: Center(child: token))),
                  ))
                : can
                    ? _PawnTarget(
                        id: i,
                        centers: targets,
                        child: tap(
                            'Pion $i',
                            () => turns.select(i),
                            turns.reduced
                                ? Center(child: token)
                                : RepaintBoundary(
                                    child: TweenAnimationBuilder<double>(
                                        tween: Tween(begin: 0, end: 1),
                                        duration:
                                            const Duration(milliseconds: 440),
                                        builder: (_, t, child) =>
                                            Transform.translate(
                                                offset: Offset(
                                                    0, -w * .10 * sin(t * pi)),
                                                child: child),
                                        child: RepaintBoundary(
                                            child: Center(child: token)))),
                            pawnLabel(i)))
                    : IgnorePointer(child: Center(child: token)),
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
    final colorTeam = g.team(g.turn * 4);
    final left = !header || team == 0;
    return ValueListenableBuilder<int>(
        key: const ValueKey('roll-bubble'),
        valueListenable: turns.seconds,
        builder: (_, seconds, child) {
          final urgent = seconds <= 5;
          return Semantics(
              label:
                  'Ketuk dadu ${names[colorTeam]}, otomatis dalam $seconds detik',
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
                                color: colors[colorTeam], size: 22),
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

  Offset flightSource(double size) {
    final from =
        diceKeys[g.turn].currentContext?.findRenderObject() as RenderBox?;
    final to = gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (from != null && to != null && from.hasSize && to.hasSize) {
      return to
          .globalToLocal(from.localToGlobal(from.size.center(Offset.zero)));
    }
    final team = corner(g.turn * 4);
    return Offset(team == 0 || team == 3 ? 0 : size, team < 2 ? 0 : size);
  }

  Widget board() {
    final team = names[g.team(g.turn * 4)];
    final id = turns.rollId;
    final activeCorner = corner(g.turn * 4);
    final seats = List<int?>.filled(4, null);
    for (int player = 0; player < g.count; player++) {
      seats[corner(player * 4)] = player;
    }
    final status = online
        ? (!room.linked
            ? 'Menghubungkan ulang...'
            : room.away
                ? 'Lawan terputus'
                : 'Kamu ${names[g.team(turns.seat * 4)]} | ${g.turn == turns.seat ? (g.pending == 0 ? "Lempar" : "Pilih pion") : "Giliran $team"}')
        : busy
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
                        nav('Kembali', Icons.home_rounded,
                            online ? () => open('leave') : leave),
                        Expanded(
                            child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: !online &&
                                        !separateBubble &&
                                        turns.canRoll &&
                                        activeCorner < 2
                                    ? Align(
                                        alignment: activeCorner == 0
                                            ? Alignment.centerLeft
                                            : Alignment.centerRight,
                                        child: rollBubble(activeCorner,
                                            header: true))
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
                                                child:
                                                    Text(status, style: ui.title(17, Colors.white))))))),
                        if (online)
                          Container(
                              width: 61,
                              height: 48,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 3),
                              decoration: BoxDecoration(
                                  color: const Color(0xe007285e),
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(
                                      color: const Color(0xffbcefff),
                                      width: 1.5)),
                              child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                            room.linked && room.ms > 0
                                                ? '${room.ms} ms'
                                                : '-- ms',
                                            style: ui.title(
                                                12, const Color(0xffa6f5ff))),
                                        ValueListenableBuilder<int>(
                                            valueListenable: turns.seconds,
                                            builder: (_, n, child) => Text(
                                                '${n}s',
                                                style:
                                                    ui.title(16, Colors.white)))
                                      ])))
                        else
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
                                  child: turns.canRoll && activeCorner < 2
                                      ? alignedBubble(activeCorner)
                                      : null),
                            badges(seats[0], seats[1]),
                            gap,
                            Flexible(
                                child: ui.IslandBoard(
                                    quarterTurns: boardRotation,
                                    overlay: (size) => ListenableBuilder(
                                        listenable: turns.stepFrames,
                                        builder: (_, child) => Stack(
                                                clipBehavior: Clip.none,
                                                key: gridKey,
                                                children: [
                                                  ...pieces(size),
                                                  if (turns.flight != null)
                                                    Positioned.fill(
                                                        child: ui.DiceFlight(
                                                            skin: wallet
                                                                        .die ==
                                                                    0
                                                                ? null
                                                                : skins[wallet
                                                                    .die],
                                                            key: ValueKey(
                                                                'roll-$id'),
                                                            origin:
                                                                flightSource(
                                                                    size),
                                                            result:
                                                                turns.flight!,
                                                            onImpact: () =>
                                                                turns
                                                                    .impact(id),
                                                            onLanded: () =>
                                                                turns
                                                                    .land(id))),
                                                  if (g.pending == 6 &&
                                                      !turns.reduced &&
                                                      !busy &&
                                                      !g.bot)
                                                    const Positioned.fill(
                                                        child: IgnorePointer(
                                                            child:
                                                                PartyBurst()))
                                                ])))),
                            gap,
                            badges(seats[3], seats[2]),
                            gap,
                            SizedBox(
                                height: 54,
                                child: turns.canRoll && activeCorner >= 2
                                    ? alignedBubble(activeCorner)
                                    : null)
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

// Nearby 48 dp touch areas overlap. Route each point to the closest legal pawn.
class _PawnTarget extends SingleChildRenderObjectWidget {
  final int id;
  final Map<int, Offset> centers;
  const _PawnTarget(
      {required this.id, required this.centers, required super.child});
  @override
  _PawnHitBox createRenderObject(BuildContext context) =>
      _PawnHitBox(id, centers);
  @override
  void updateRenderObject(BuildContext context, _PawnHitBox box) {
    box.id = id;
    box.centers = centers;
  }
}

class _PawnHitBox extends RenderProxyBox {
  int id;
  Map<int, Offset> centers;
  _PawnHitBox(this.id, this.centers);
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    final delta = position - size.center(Offset.zero);
    final point = centers[id]! + delta;
    for (final other in centers.entries) {
      if (other.key == id) continue;
      final d = point - other.value;
      if (d.dx.abs() < 24 &&
          d.dy.abs() < 24 &&
          d.distanceSquared < delta.distanceSquared) return false;
    }
    return super.hitTest(result, position: position);
  }
}
