import 'package:flutter/material.dart';
import 'package:azurium_ui/azurium_ui.dart' as ui;

class Attendance {
  static const key = 'daily.v1';
  final int count, last;
  const Attendance(this.count, this.last);
  factory Attendance.read(Object? data) {
    if (data is String) {
      final fields = data.split('/');
      if (fields.length == 2) {
        final day = int.tryParse(fields.first), n = int.tryParse(fields.last);
        if (day != null && n != null && n >= 1 && n <= 14)
          return Attendance(n, day);
      }
    }
    return const Attendance(0, 0);
  }
  Attendance visit(DateTime local) {
    final date = local.year * 10000 + local.month * 100 + local.day;
    return count >= 14 || date <= last ? this : Attendance(count + 1, date);
  }

  String get encoded => '$last/$count';
}

class AttendanceCard extends StatelessWidget {
  final int count;
  final VoidCallback close, click;
  const AttendanceCard(
      {super.key,
      required this.count,
      required this.close,
      required this.click});
  @override
  Widget build(BuildContext context) => ui.PearlPanel(
      heading: 'Absen harian',
      click: click,
      close: close,
      body: Column(children: [
        if (MediaQuery.sizeOf(context).height >= 560)
          const Icon(Icons.workspace_premium_rounded,
              size: 54, color: ui.amber),
        Text(
            count == 14
                ? 'Lencana Bintang Azurium terbuka!'
                : 'Hari ke-$count dari 14',
            textAlign: TextAlign.center,
            style: ui.title(20)),
        const SizedBox(height: 10),
        for (final first in [1, 8]) ...[
          Text('Hari $first–${first + 6}', style: ui.title(15)),
          const SizedBox(height: 6),
          Row(children: [
            for (int n = first; n < first + 7; n++)
              Expanded(
                  child: Semantics(
                      label: 'Hari $n, ${n <= count ? "hadir" : "belum"}',
                      excludeSemantics: true,
                      child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          height: 45,
                          decoration: ui.enamel(
                              n <= count ? ui.ocean : ui.pearl,
                              radius: 10),
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                    n == 14
                                        ? Icons.workspace_premium_rounded
                                        : n <= count
                                            ? Icons.star_rounded
                                            : Icons.lock_outline_rounded,
                                    size: 15,
                                    color: n <= count
                                        ? Colors.yellowAccent
                                        : ui.navy),
                                Flexible(
                                    child: FittedBox(
                                        child: Text('$n',
                                            style: ui.title(
                                                14,
                                                n <= count
                                                    ? Colors.white
                                                    : ui.navy))))
                              ]))))
          ]),
          const SizedBox(height: 14)
        ],
        Text(
            count == 14
                ? 'Lencana kini tampil di menu utama. Kamu juga mendapatkan hadiah eksklusif dari developer.'
                : 'Buka game pada 14 hari berbeda untuk membuka lencana Bintang Azurium dan mendapatkan hadiah eksklusif dari developer.',
            style: ui.title(15),
            textAlign: TextAlign.center),
        const SizedBox(height: 14),
        ui.Jewel('Mengerti', null, ui.mint, close, click,
            actionId: 'Tutup absensi')
      ]));
}
