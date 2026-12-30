import 'dart:io';
import 'dart:math';
import '../lib/features/gameplay/domain/rules.dart';

void main(List<String> args) {
  final runs = args.isEmpty ? 10000 : int.parse(args.first);
  if (runs < 1) throw ArgumentError.value(runs);
  var longest = 0;
  for (var seed = 0; seed < runs; seed++) {
    final random = Random(seed);
    var game = MatchState(2 + seed % 3, true);
    var turns = 0;
    while (!game.won && turns < 5000) {
      turns++;
      final before = game.turn;
      final value = random.nextInt(6) + 1;
      game.roll(value);
      if (game.last != value || value < 1 || value > 6)
        throw StateError('Dadu seed $seed langkah $turns');
      if (turns % 37 == 0) game = MatchState.load(game.data());
      final previous = List<int>.of(game.pos);
      if (game.pending != 0) game.move(game.automaticPawn ?? game.best());
      final captured = previous
          .asMap()
          .entries
          .any((e) => e.value >= 0 && game.pos[e.key] == -1);
      final finished = previous.where((p) => p == 47).length <
          game.pos.where((p) => p == 47).length;
      final expected = game.won || finished || captured || value == 6
          ? before
          : (before + 1) % game.count;
      final winners = [
        for (int p = 0; p < game.count; p++)
          if (game.done(p) == 4) p,
      ];
      if (game.turn != expected ||
          (winners.isNotEmpty &&
              (winners.length != 1 || winners.single != game.turn))) {
        throw StateError(
          'Giliran atau pemenang tidak valid, seed $seed langkah $turns',
        );
      }
      if (game.pos.any((p) => p < -1 || p > 47) || game.pending != 0) {
        throw StateError('Posisi tidak valid, seed $seed langkah $turns');
      }
    }
    if (!game.won) throw StateError('Buntu, seed $seed');
    longest = max(longest, turns);
  }
  stdout.writeln('$runs pertandingan selesai. Maksimum $longest lemparan.');
}
