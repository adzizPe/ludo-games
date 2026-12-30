import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;

typedef RoomFactory = OnlineRoom Function(void Function() changed,
    void Function(Map<String, dynamic>) table, void Function(String) ended);

class OnlineRoom {
  final void Function() changed;
  final void Function(Map<String, dynamic>) table;
  final void Function(String) ended;
  OnlineRoom(this.changed, this.table, this.ended);
  io.Socket? socket;
  Map<String, dynamic>? ticket;
  Timer? pulse;
  final ping = Stopwatch();
  String status = '', code = '';
  int seat = 0, rev = -1, ms = 0, joined = 0, total = 0;
  bool linked = false, away = false;
  bool get active => socket != null;
  void enter(String url, String mode, int count, String pin) {
    if (active) return;
    status = 'Menghubungkan...';
    final s = io.io(url, {
      'transports': ['websocket'],
      'forceNew': true,
      'autoConnect': false,
      'timeout': 6000,
      'reconnectionDelayMax': 4000
    });
    socket = s;
    void probe() {
      if (!s.connected) return;
      ping
        ..reset()
        ..start();
      s.emit('pingTime');
    }

    s.onConnect((_) {
      if (s != socket) return;
      s.emit('enter', ticket ?? {'mode': mode, 'count': count, 'code': pin});
      probe();
    });
    s.on('ticket', (data) {
      if (s != socket) return;
      if (data is! Map || data['token'] is! String || data['code'] is! String)
        return;
      ticket = {'mode': 'resume', 'code': data['code'], 'token': data['token']};
    });
    s.on('pongTime', (_) {
      if (s != socket) return;
      ms = ping.elapsedMilliseconds;
      changed();
    });
    s.on('table', (data) {
      if (s != socket) return;
      if (data is! Map ||
          data['code'] is! String ||
          data['seat'] is! int ||
          data['count'] is! int ||
          data['joined'] is! int ||
          data['away'] is! bool ||
          data['rev'] is! int ||
          data['left'] is! int ||
          data['seat'] < 0 ||
          data['seat'] >= data['count'] ||
          data['count'] > 4 ||
          data['count'] < 2 ||
          data['game'] != null && data['game'] is! Map) {
        ended('Data server tidak sesuai.');
        return;
      }
      linked = true;
      code = data['code'];
      seat = data['seat'];
      joined = data['joined'];
      total = data['count'];
      away = data['away'];
      status = mode == 'quick' ? 'Mencari lawan...' : 'Kode room $code';
      if (data['game'] != null) table(Map<String, dynamic>.from(data));
      changed();
    });
    void lost(dynamic reason) {
      if (s != socket) return;
      if (reason == 'io server disconnect' ||
          (!linked && ticket == null && !s.active)) {
        ended('Server tidak dapat dihubungi.');
        return;
      }
      if (rev < 0) ticket = null;
      linked = false;
      status = 'Koneksi terputus. Mencoba lagi...';
      changed();
    }

    s.onDisconnect(lost);
    s.onConnectError(lost);
    s.on('ended', (reason) {
      if (s == socket) ended(reason.toString());
    });
    pulse = Timer.periodic(const Duration(seconds: 5), (_) => probe());
    s.connect();
    changed();
  }

  void play(int pawn) {
    if (linked && socket?.connected == true)
      socket!.emit('play', {'pawn': pawn, 'rev': rev});
  }

  void close() {
    final s = socket;
    socket = null;
    pulse?.cancel();
    if (s?.connected == true) s!.emit('leave');
    s?.dispose();
    ticket = null;
    linked = false;
    away = false;
    rev = -1;
    ms = joined = 0;
    status = code = '';
  }
}
