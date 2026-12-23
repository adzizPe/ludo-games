part of 'rules.dart';

extension BotStrategy on MatchState {
  int score(int i) {
    final dest = target(i);
    return dest +
        (victims(i).isEmpty ? 0 : 60) +
        (dest == 47 ? 200 : 0) +
        (pos[i] < 0 ? 34 : 0);
  }

  int best() {
    var chosen = -1, highest = -100;
    for (final i in choices) {
      final value = score(i);
      if (value > highest) {
        highest = value;
        chosen = i;
      }
    }
    if (chosen < 0) throw StateError('Tidak ada langkah legal');
    return chosen;
  }
}
