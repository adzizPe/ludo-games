part 'bot.dart';

class MatchState {
  final int count;
  final bool cpu;
  late final List<int> pos;
  int turn = 0, pending = 0, last = 1;
  MatchState(this.count, this.cpu) {
    if (count < 2 || count > 4) throw ArgumentError.value(count);
    pos = List.filled(count * 4, -1);
  }
  factory MatchState.load(Object? data) {
    const invalid = FormatException('Simpanan tidak valid');
    if (data is! Map<String, dynamic> ||
        (data.containsKey('version') &&
            (data['version'] is! int || data['version'] != 1))) throw invalid;
    final count = data['count'], cpu = data['cpu'], positions = data['pos'];
    final turn = data['turn'], pending = data['pending'], last = data['last'];
    if (count is! int ||
        count < 2 ||
        count > 4 ||
        cpu is! bool ||
        positions is! List ||
        positions.length != 4 * count ||
        positions.any((x) => x is! int || x < -1 || x > 47) ||
        turn is! int ||
        turn < 0 ||
        turn >= count ||
        last is! int ||
        last < 1 ||
        last > 6 ||
        pending is! int ||
        (pending != 0 && pending != last)) throw invalid;
    final game = MatchState(count, cpu)
      ..turn = turn
      ..pending = pending
      ..last = last;
    game.pos.setAll(0, positions.cast<int>());
    if ((pending != 0 && game.choices.isEmpty) ||
        List.generate(count, game.done).contains(4)) throw invalid;
    for (var i = 0; i < positions.length; i++) {
      if (game.victims(i, game.pos[i]).isNotEmpty) throw invalid;
    }
    return game;
  }
  Map<String, dynamic> data() => {
        'version': 1,
        'count': count,
        'cpu': cpu,
        'turn': turn,
        'pos': List<int>.of(pos),
        'pending': pending,
        'last': last,
      };
  int team(int i) => count == 2 && i ~/ 4 == 1 ? 2 : i ~/ 4;
  bool get bot => cpu && turn != 0;
  int done(int player) =>
      pos.skip(player * 4).take(4).where((p) => p == 47).length;
  bool get won => done(turn) == 4;
  int cell(int i, int p) => (team(i) * 11 + p) % 44;
  int target(int i) => pos[i] < 0 ? 0 : pos[i] + pending;
  List<int> get choices => [
        for (int i = turn * 4; i < turn * 4 + 4; i++)
          if (pending > 0 && (pos[i] < 0 ? pending == 6 : target(i) <= 47)) i,
      ];
  bool safe(int i, int p) {
    final c = cell(i, p);
    return p > 42 || c % 11 == 0 || c % 11 == 9;
  }

  List<int> victims(int i, int p) {
    final c = cell(i, p);
    if (p < 0 || safe(i, p)) return [];
    return [
      for (int j = 0; j < pos.length; j++)
        if (j ~/ 4 != i ~/ 4 &&
            pos[j] >= 0 &&
            pos[j] <= 42 &&
            cell(j, pos[j]) == c)
          j,
    ];
  }

  void roll(int n) {
    if (won || pending != 0 || n < 1 || n > 6) throw StateError('Dadu');
    pending = last = n;
    if (choices.isEmpty) _advance();
  }

  void _advance() {
    if (pending != 6 && !won) turn = (turn + 1) % count;
    pending = 0;
  }

  int move(int i) {
    if (!choices.contains(i)) throw StateError('Pion');
    pos[i] = target(i);
    final hits = victims(i, pos[i]);
    for (final j in hits) {
      pos[j] = -1;
    }
    _advance();
    return hits.length;
  }
}
