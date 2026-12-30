part of 'game.dart';

extension _Dialogs on _Game {
  Widget button(String title, IconData? icon, Color color, VoidCallback action,
          {String? id}) =>
      ui.Jewel(title, icon, color, action, click, actionId: id);

  Widget note(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(text, style: ui.title(17), textAlign: TextAlign.center));

  Widget instruction(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
            width: 36,
            height: 36,
            decoration: ui.enamel(ui.ocean, radius: 14),
            child: Icon(icon, color: Colors.white, size: 21)),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: ui.title(16).copyWith(height: 1.32)))
      ]));

  Widget settings() => ui.SoundSettings(
      music: music ? musicVolume : 0,
      sfx: sound ? soundVolume : 0,
      previousMusic: musicVolume > 0 ? musicVolume : 1,
      previousSfx: soundVolume > 0 ? soundVolume : 1,
      count: count,
      showPlayerCount: false,
      extras: Row(children: [
        Expanded(
            child: ui.Jewel('Misi', Icons.flag_rounded, ui.ocean,
                () => open('missions'), click,
                compact: true)),
        const SizedBox(width: 8),
        Expanded(
            child: ui.Jewel('Toko', Icons.storefront_rounded, ui.mint,
                () => open('shop'), click,
                compact: true))
      ]),
      changed: (music, sound, _) => changeSettings(music, sound),
      click: click,
      close: back,
      privacy: !playing && ads?.privacy == true ? ads!.options : null,
      help: () => open('help'),
      reset: playing ? () => open('reset') : null,
      exit: () => open(playing ? 'leave' : 'exit'));

  Widget playerSetup(String current) {
    final cpu = current == 'reset' ? g.cpu : current == 'cpu';
    final replace = current == 'reset' || saved;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      note('Jumlah pemain'),
      ui.PlayerChoices(players: count, click: click, select: choosePlayers),
      const SizedBox(height: 16),
      instruction(
          cpu ? Icons.smart_toy_rounded : Icons.groups_rounded,
          cpu
              ? 'Kamu melawan ${count - 1} bot.'
              : '$count pemain bergiliran di satu HP.'),
      if (replace)
        note('Memulai permainan baru akan mengganti progres sebelumnya.'),
      button(replace ? 'Mulai baru' : 'Mulai bermain', Icons.play_arrow_rounded,
          ui.mint, () => start(cpu)),
      if (replace) button('Batal', Icons.undo_rounded, ui.coral, back)
    ]);
  }

  Widget dialog() {
    if (panel == 'missions' || panel == 'shop') return boutique();
    if (panel == 'daily')
      return AttendanceCard(
          key: const ValueKey('daily'),
          count: attendance.count,
          close: back,
          click: click);
    const titles = {
      'invalid': 'Gagal memuat',
      'mode': 'Pilih mode',
      'settings': 'Pengaturan',
      'help': 'Cara bermain',
      'online': 'Main Online',
      'win': 'Hasil permainan',
      'exit': 'Keluar game?',
      'cpu': 'Vs Komputer',
      'local': 'Mabar satu HP',
      'reset': 'Ulang dari awal?',
      'leave': 'Kembali ke menu?',
      'pause': 'Jeda permainan',
    };
    final current = panel;
    final title = titles[current]!;
    return RepaintBoundary(
        key: ValueKey(current),
        child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            label: title,
            explicitChildNodes: true,
            child: current == 'settings'
                ? settings()
                : ui.PearlPanel(
                    heading: title,
                    click: click,
                    close: back,
                    body: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (current == 'invalid')
                            note(
                                'Simpanan rusak atau tidak kompatibel. Data tetap ada sampai kamu menyetujui permainan baru.'),
                          if (current == 'online') lobby(),
                          if (current == 'mode' ||
                              current == 'online' && !room.active) ...[
                            button('Vs Komputer', Icons.smart_toy_rounded,
                                ui.ocean, () => ask(true),
                                id: 'Pilih komputer'),
                            button('Mabar satu HP', Icons.groups_rounded,
                                ui.plum, () => ask(false)),
                          ],
                          if (current == 'help') ...[
                            instruction(Icons.casino_rounded,
                                'Ketuk dadu pada kartu pemain aktif. Setelah 30 detik dadu dilempar otomatis. Saat mendapat 6, pilih pion untuk keluar atau maju. Kamu mendapat giliran tambahan.'),
                            instruction(Icons.touch_app_rounded,
                                'Ketuk langsung pion yang bersinar. Pion bergerak searah jarum jam.'),
                            instruction(Icons.star_rounded,
                                'Mendarat di petak lawan menendang pionnya ke rumah. Lempar lagi! Petak awal dan bintang aman.'),
                            instruction(Icons.emoji_events_rounded,
                                'Setiap pion yang finis memberi satu lemparan lagi. Pion terakhir di luar rumah otomatis maju jika langkahnya pas atau kurang. Finiskan keempat pion untuk menang.'),
                            button('Mengerti', null, ui.mint, back),
                          ],
                          if (current == 'pause') ...[
                            note(
                                'Giliran ${names[g.team(g.turn * 4)]} • ${g.done(g.turn)}/4 finis'),
                            button('Lanjutkan', Icons.play_arrow_rounded,
                                ui.mint, back),
                            button('Pengaturan', Icons.settings_rounded,
                                ui.ocean, () => open('settings'),
                                id: 'Atur saat jeda'),
                            button('Simpan & keluar', Icons.logout_rounded,
                                ui.coral, () => open('leave')),
                          ],
                          if (current == 'win') ...[
                            Celebration(reduced: turns.reduced),
                            Padding(
                                padding: const EdgeInsets.only(bottom: 18),
                                child: Text(
                                    '${names[g.team(g.turn * 4)]} menang!',
                                    style: ui.title(25),
                                    textAlign: TextAlign.center)),
                            if (!online)
                              button('Main lagi', Icons.replay_rounded, ui.mint,
                                  () => atBreak(() => start(g.cpu))),
                            button('Menu', Icons.home_rounded, ui.ocean,
                                () => atBreak(leave)),
                          ],
                          if (['cpu', 'local', 'reset'].contains(current)) ...[
                            playerSetup(current),
                          ],
                          if (current == 'exit' || current == 'leave') ...[
                            note(online
                                ? "Keluar akan mengakhiri pertandingan untuk semua pemain."
                                : playing
                                    ? 'Kamu bisa melanjutkan permainan ini dari menu utama.'
                                    : 'Tutup Ludo Games sekarang?'),
                            button(
                                online
                                    ? 'Keluar room'
                                    : playing
                                        ? 'Simpan & keluar'
                                        : 'Keluar',
                                Icons.logout_rounded,
                                ui.coral,
                                playing ? leave : () => SystemNavigator.pop()),
                            button(playing ? 'Batal' : 'Kembali',
                                Icons.undo_rounded, ui.mint, back)
                          ],
                        ]))));
  }
}
