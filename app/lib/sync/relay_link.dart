// Conexión del PC (nodo) con el relevo, para que los móviles que están
// fuera de casa lleguen a él sin abrir puertos en el router.
//
// El PC abre desde dentro una conexión WebSocket con el relevo y la
// mantiene. Por ella le llegan las peticiones de los móviles, que se
// contestan con el mismo código que las de la red de casa.
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:shelf/shelf.dart';

import 'relay_protocol.dart';

enum RelayState { connecting, connected, offline, rejected }

class RelayLink {
  RelayLink({required this.baseUrl, required this.nodeId, required this.token, required this.handler});

  /// Dirección del relevo, p. ej. https://familia-relevo.ejemplo.workers.dev
  final String baseUrl;
  final String nodeId;
  final String token;
  final Future<Response> Function(Request) handler;

  final state = ValueNotifier(RelayState.connecting);

  static const _maxBody = 60 * 1024 * 1024;

  /// Dirección por la que los móviles llegan a este PC a través del relevo.
  String get publicUrl => '$baseUrl/n/$nodeId';

  WebSocket? _ws;
  Timer? _ping;
  Timer? _retryTimer;
  DateTime _lastPong = DateTime.now();
  int _retries = 0;
  bool _stopped = false;
  final _incoming = <int, ({Map<String, dynamic> head, BytesBuilder body})>{};

  void start() {
    _stopped = false;
    _connect();
  }

  Future<void> stop() async {
    _stopped = true;
    _retryTimer?.cancel();
    _ping?.cancel();
    await _ws?.close();
    _ws = null;
    state.value = RelayState.offline;
  }

  Future<void> _connect() async {
    if (_stopped) return;
    state.value = RelayState.connecting;
    final url = '${publicUrl.replaceFirst(RegExp('^http'), 'ws')}/conectar';
    try {
      final ws = await WebSocket.connect(url, headers: {'x-familia-token': token})
          .timeout(const Duration(seconds: 20));
      if (_stopped) {
        await ws.close();
        return;
      }
      _ws = ws;
      _retries = 0;
      _lastPong = DateTime.now();
      state.value = RelayState.connected;
      _ping = Timer.periodic(const Duration(seconds: 30), (_) {
        // Sin respuesta en un rato: la conexión se ha quedado colgada.
        if (DateTime.now().difference(_lastPong) > const Duration(seconds: 95)) {
          ws.close();
          return;
        }
        ws.add('ping');
      });
      ws.listen(_onMessage, onDone: _lost, onError: (_) => _lost(), cancelOnError: true);
    } catch (e) {
      debugPrint('Relevo: no se pudo conectar: $e');
      if (e.toString().contains('403')) state.value = RelayState.rejected;
      _lost();
    }
  }

  void _lost() {
    _ping?.cancel();
    _ws = null;
    _incoming.clear();
    if (_stopped) return;
    if (state.value != RelayState.rejected) state.value = RelayState.offline;
    // Reintentos cada vez más espaciados: 5 s, 10 s, 20 s… hasta 2 min.
    final wait = Duration(seconds: min(120, 5 * pow(2, min(_retries, 5)).toInt()));
    _retries++;
    _retryTimer?.cancel();
    _retryTimer = Timer(wait, _connect);
  }

  void _onMessage(dynamic msg) {
    if (msg is String) {
      if (msg == 'pong') _lastPong = DateTime.now();
      return;
    }
    final f = decodeRelayFrame(msg is Uint8List ? msg : Uint8List.fromList(msg as List<int>));
    _lastPong = DateTime.now();
    if (f.first) _incoming[f.id] = (head: f.head ?? const {}, body: BytesBuilder(copy: false));
    final part = _incoming[f.id];
    if (part == null) return;
    part.body.add(f.data);
    if (part.body.length > _maxBody) {
      _incoming.remove(f.id);
      _reply(f.id, 413, const []);
      return;
    }
    if (!f.last) return;
    _incoming.remove(f.id);
    _answer(f.id, part.head, part.body.takeBytes());
  }

  Future<void> _answer(int id, Map<String, dynamic> head, Uint8List body) async {
    var status = 500;
    List<int> out = const [];
    try {
      final path = head['p'] as String? ?? '/';
      if (!path.startsWith('/v1/')) throw const FormatException('ruta');
      final res = await handler(Request(head['m'] as String? ?? 'GET', Uri.parse('http://relevo$path'), body: body));
      final b = BytesBuilder(copy: false);
      await for (final c in res.read()) {
        b.add(c);
      }
      status = res.statusCode;
      out = b.takeBytes();
    } catch (e) {
      debugPrint('Relevo: error al contestar: $e');
    }
    _reply(id, status, out);
  }

  void _reply(int id, int status, List<int> body) {
    final ws = _ws;
    if (ws == null) return;
    for (final f in encodeRelayFrames(id, {'s': status}, body)) {
      ws.add(f);
    }
  }
}
