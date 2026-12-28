part of 'game.dart';

extension _Lobby on _Game {
  void connectRoom(String mode) {
    final uri = Uri.tryParse(_Game.endpoint.trim());
    final local =
        kDebugMode && uri?.scheme == 'http' && uri?.host == '127.0.0.1';
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        !['', '/'].contains(uri.path) ||
        (!local && uri.scheme != 'https')) {
      notice = 'Konfigurasi server tidak valid.';
      roomChanged();
      return;
    }
    if (mode == 'join' && pin.text.length != 6) {
      notice = 'Masukkan 6 digit kode room.';
      roomChanged();
      return;
    }
    notice = '';
    FocusManager.instance.primaryFocus?.unfocus();
    room.enter(uri.origin, mode, capacity, pin.text);
  }

  Widget lobby() {
    if (room.active)
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.groups_rounded, size: 54, color: ui.ocean),
        note(room.status),
        if (room.linked)
          note('${room.joined}/${room.total} pemain • ${room.ms} ms'),
        note('Permainan dimulai saat room penuh.'),
        button('Batal', Icons.close_rounded, ui.coral, back)
      ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (notice.isNotEmpty) note(notice),
      note('Pilih jumlah pemain atau gabung dengan kode room.'),
      ui.PlayerChoices(
          players: capacity,
          click: click,
          select: (n) {
            capacity = n;
            roomChanged();
          }),
      const SizedBox(height: 14),
      button('Main cepat', Icons.bolt_rounded, ui.mint,
          () => connectRoom('quick')),
      button('Buat room', Icons.groups_rounded, ui.ocean,
          () => connectRoom('create')),
      TextField(
          controller: pin,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          maxLength: 6,
          decoration: const InputDecoration(
              labelText: 'Kode room', border: OutlineInputBorder())),
      button('Gabung room', Icons.login_rounded, ui.plum,
          () => connectRoom('join')),
      const Divider(),
      note('Atau main offline')
    ]);
  }
}
