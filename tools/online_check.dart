import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../lib/app/network.dart';
import '../lib/features/gameplay/domain/rules.dart';

Future<void> main() async {
  final server = await Process.start('node', ['server/main.js'],
      environment: {'HOST': '127.0.0.1', 'PORT': '0', 'NODE_ENV': 'test'});
  server.stderr.transform(utf8.decoder).listen(stderr.write);
  final clients = <OnlineRoom>[];
  try {
    final line = await server.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .first
        .timeout(const Duration(seconds: 5));
    final port = RegExp(r'port: (\d+)').firstMatch(line)!.group(1);
    for (final n in [2, 3, 4]) {
      final done = Completer<void>();
      final local = MatchState(n, false);
      final tables = <int, Map<String, dynamic>>{};
      var revision = 0;
      void fail(String message) {
        if (!done.isCompleted) done.completeError(StateError(message));
      }

      void onTable(Map<String, dynamic> packet) {
        if (done.isCompleted) return;
        tables[packet['seat']] = packet;
        if (tables.length != n) return;
        final state = packet['game'];
        if (tables.values.any((p) =>
            p['rev'] != revision || jsonEncode(p['game']) != jsonEncode(state)))
          return fail('clients diverged');
        final event = packet['event'];
        if (event != null) {
          if (event['roll'] != null) {
            local.roll(event['roll']);
            if (local.automaticPawn != null) local.move(local.automaticPawn!);
          } else {
            local.move(event['pawn']);
          }
        }
        if (local.data().entries.any((e) =>
                e.key != 'version' &&
                jsonEncode(e.value) != jsonEncode(state[e.key])) ||
            local.won != state['won'])
          return fail('rules mismatch at $revision');
        if (local.won) {
          done.complete();
          return;
        }
        for (final c in clients) {
          c.rev = revision;
        }
        revision++;
        tables.clear();
        clients
            .singleWhere((c) => c.seat == local.turn)
            .play(local.pending == 0 ? -1 : local.best());
      }

      for (int i = 0; i < n; i++) {
        final client = OnlineRoom(() {}, onTable, fail);
        clients.add(client);
        client.enter('http://127.0.0.1:$port', 'quick', n, '');
      }
      await done.future.timeout(const Duration(seconds: 45));
      stdout.writeln('$n players, $revision actions, winner ${local.turn + 1}');
      for (final c in clients) {
        c.close();
      }
      clients.clear();
    }
  } finally {
    for (final c in clients) {
      c.close();
    }
    server.kill();
    await server.exitCode;
  }
}
