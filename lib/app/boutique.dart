part of 'game.dart';

extension _Boutique on _Game {
  Widget boutique() {
    final shop = panel == 'shop';
    final start = scenes ? 6 : 1;
    final progress = wallet.seconds;
    Widget tile(Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .89),
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: const Color(0xff95d9ff), width: 2)),
        child: child);
    Widget badge(String text, Color color, VoidCallback action, {String? id}) =>
        ui.Press(
            label: id ?? text,
            actionId: id ?? text,
            click: click,
            action: action,
            child: Container(
                height: 48,
                alignment: Alignment.center,
                decoration: ui.enamel(color, radius: 16),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                    child: Text(text,
                        style: ui.title(16).copyWith(color: Colors.white)))));
    Widget row(Widget icon, String title, String detail, Widget action) =>
        tile(Row(children: [
          SizedBox.square(dimension: 46, child: icon),
          const SizedBox(width: 8),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title, style: ui.title(15)),
                Text(detail, style: ui.title(13).copyWith(color: ui.ocean))
              ])),
          const SizedBox(width: 4),
          SizedBox(width: 74, child: action)
        ]));
    Widget item(int i) {
      final active = scenes ? wallet.bg == i - 5 : wallet.die == i;
      final owned = wallet.has(i);
      return row(
          scenes
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: CustomPaint(painter: Vista(i - 5)))
              : skinDie(i, i + 1),
          itemNames[i],
          owned ? 'Koleksi' : '${prices[i]} koin',
          active
              ? Center(child: Text('Dipakai', style: ui.title(13)))
              : badge(owned ? 'Pakai' : 'Beli', owned ? ui.ocean : ui.mint, () {
                  if (owned) {
                    wallet.equip(i);
                    shopMessage = '${itemNames[i]} dipakai';
                  } else if (wallet.coins < prices[i]) {
                    shopMessage =
                        'Kurang ${prices[i] - wallet.coins} koin. Buka Misi.';
                  } else {
                    wallet.equip(i);
                    shopMessage = '${itemNames[i]} dibeli dan dipakai';
                  }
                  refreshShop();
                }, id: '${owned ? "Pakai" : "Beli"} ${itemNames[i]}'));
    }

    return ui.PearlPanel(
        key: ValueKey(panel),
        heading: shop ? 'Toko' : 'Misi harian',
        click: click,
        close: back,
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(
              child: Container(
                  decoration: ui.enamel(ui.navy, radius: 24),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.monetization_on_rounded,
                        color: Color(0xffffd753), size: 28),
                    const SizedBox(width: 7),
                    Text('${wallet.coins} koin',
                        style: ui.title(18).copyWith(color: Colors.white))
                  ]))),
          const SizedBox(height: 12),
          if (shopMessage.isNotEmpty)
            Semantics(liveRegion: true, child: note(shopMessage)),
          if (shop) ...[
            Row(children: [
              for (final b in [false, true])
                Expanded(
                    child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: badge(b ? 'Latar' : 'Dadu',
                            scenes == b ? ui.mint : ui.ocean, () {
                          scenes = b;
                          shopMessage = '';
                          refreshShop();
                        })))
            ]),
            const SizedBox(height: 10),
            for (int i = start; i < start + 5; i++) item(i),
            button('Pakai klasik', Icons.restore_rounded, ui.ocean, () {
              wallet.equip(0, scene: scenes);
              shopMessage = 'Klasik dipakai';
              refreshShop();
            }),
            button('Misi', Icons.flag_rounded, ui.mint, () => open('missions'))
          ] else ...[
            for (int n = 1; n <= 3; n++)
              row(
                  const Icon(Icons.ondemand_video_rounded,
                      color: ui.ocean, size: 34),
                  'Tonton iklan',
                  '+$n koin',
                  wallet.complete(n)
                      ? const Icon(Icons.check_circle, color: ui.mint)
                      : watching
                          ? const Icon(Icons.hourglass_top_rounded)
                          : badge('Tonton', ui.ocean, () => watch(n),
                              id: 'Tonton $n')),
            tile(Column(children: [
              Row(children: [
                const Icon(Icons.timer_rounded, color: ui.ocean),
                const SizedBox(width: 6),
                Expanded(child: Text('Main 30 menit', style: ui.title(16))),
                Text('+8 koin', style: ui.title(14))
              ]),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                  value: progress / 1800,
                  minHeight: 9,
                  borderRadius: BorderRadius.circular(8),
                  color: ui.mint),
              Text(
                  progress == 1800
                      ? 'Hadiah diterima'
                      : '${progress ~/ 60}:${(progress % 60).toString().padLeft(2, "0")} / 30:00',
                  style: ui.title(14))
            ])),
            Text(
                'Setiap misi bisa diselesaikan sekali sehari. Koin masuk otomatis setelah iklan selesai atau waktu bermain tercapai.',
                style: ui.title(14),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            button(
                'Toko', Icons.storefront_rounded, ui.mint, () => open('shop'))
          ]
        ]));
  }
}
