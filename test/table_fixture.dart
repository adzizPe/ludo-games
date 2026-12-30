import 'package:ludo_azurium/app/network.dart';
import 'package:ludo_azurium/features/gameplay/domain/rules.dart';

class TableFixture extends OnlineRoom {
  TableFixture(super.changed, super.table, super.ended);
  final sent = <int>[];
  @override
  void play(int pawn) => sent.add(pawn);
  void show(MatchState state, int viewer, {int? roll}) {
    seat = viewer;
    total = state.count;
    linked = true;
    table({
      'left': 30000,
      'rev': rev + 1,
      'game': state.data(),
      'event': roll == null ? null : {'roll': roll}
    });
    changed();
  }
}
