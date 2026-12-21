import 'dart:io';
import 'dart:math';
import '../lib/features/gameplay/domain/rules.dart';

void main(List<String> args) {
  final runs = args.isEmpty ? 10000 : int.parse(args.first);
  if (runs < 1) throw ArgumentError.value(runs);
  var longest = 0;
  for (var seed = 0; seed < runs; seed++) {
    final random = Random(seed);
    final game = MatchState(2 + seed % 3, true);
    var turns = 0;
    while (!game.won && turns < 5000) {
      turns++;
      game.roll(random.nextInt(6) + 1);
      if (game.pending != 0) game.move(game.best());
      if (game.pos.any((p) => p < -1 || p > 47) || game.pending != 0) {
        throw StateError('Posisi tidak valid, seed $seed langkah $turns');
      }
    }
    if (!game.won) throw StateError('Buntu, seed $seed');
    longest = max(longest, turns);
  }
  stdout.writeln('$runs pertandingan selesai. Maksimum $longest lemparan.');
}
