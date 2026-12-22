part of 'rules.dart';

extension BotStrategy on MatchState {
  // Estimate exposure from visible pieces only. Never draw a random number.
  bool _exposed(int i, int p) {
    if (p < 0 || safe(i, p)) return false;
    for (int j = 0; j < pos.length; j++) {
      if (j ~/ 4 == i ~/ 4 || pos[j] < 0 || pos[j] >= 42) continue;
      final distance = (cell(i, p) - cell(j, pos[j])) % 44;
      if (distance >= 1 && distance <= 6 && pos[j] + distance <= 42)
        return true;
    }
    return false;
  }

  int score(int i) {
    final dest = target(i);
    return dest +
        (dest == 47 ? 200 : 0) +
        victims(i, dest).length * 100 +
        (pos[i] < 0 ? 34 : 0) +
        (safe(i, dest) ? 8 : 0) +
        (_exposed(i, pos[i]) ? 6 : 0) -
        (_exposed(i, dest) ? 12 : 0);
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
