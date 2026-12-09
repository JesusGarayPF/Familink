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
  RelayLink({
    required this.baseUrl,
    required this.nodeId,
    required this.token,
    required this.handler,
    this.pingEvery = const Duration(seconds: 20),
    this.deadAfter = const Duration(seconds: 50),
    this.firstRetry = const Duration(seconds: 3),
  });

  /// Dirección del relevo, p. ej. https://familia-relevo.ejemplo.workers.dev
  final String baseUrl;
  final String nodeId;
  final String token;
  final Future<Response> Function(Request) handler;

  /// Cada cuánto se manda «ping», y sin respuesta en cuánto tiempo se da la
  /// conexión por muerta (pasa tras suspender el PC o cambiar de wifi: el
  /// socket sigue «abierto» pero ya no llega nada).
  final Duration pingEvery;
  final Duration deadAfter;

  /// Primera espera antes de reconectar; luego se dobla, hasta 1 minuto.
  final Duration firstRetry;

  final state = ValueNotifier(RelayState.connecting);

  static const _maxBody = 60 * 1024 * 1024;

  /// Dirección por la que los móviles llegan a este PC a través del relevo.
  String get publicUrl => '$baseUrl/n/$nodeId';

  WebSocket? _ws;
  Timer? _ping;
  Timer? _retryTimer;
  DateTime _lastPong = DateTime.now();
  int _retries = 0;

  /// Número de la conexión actual: los avisos de una conexión vieja (que
  /// se cierra tarde) no deben tumbar la nueva.
  int _gen = 0;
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
    final ws = _ws;
    _ws = null;
    _gen++;
    await ws?.close().timeout(const Duration(seconds: 5), onTimeout: () {}).catchError((_) {});
    state.value = RelayState.offline;
  }

  bool _connecting = false;

  Future<void> _connect() async {
    if (_stopped || _connecting) return;
    _connecting = true;
    state.value = RelayState.connecting;
    final url = '${publicUrl.replaceFirst(RegExp('^http'), 'ws')}/conectar';
    try {
      final ws = await WebSocket.connect(url, headers: {'x-familia-token': token})
          .timeout(const Duration(seconds: 20));
      if (_stopped) {
        await ws.close();
        return;
      }
      final gen = ++_gen;
      _ws = ws;
      _retries = 0;
      _lastPong = DateTime.now();
      state.value = RelayState.connected;
      _ping?.cancel();
      _ping = Timer.periodic(pingEvery, (_) {
        // Sin respuesta en un rato: la conexión se ha quedado colgada. No se
        // espera a cerrarla (con la red caída el cierre puede no acabar
        // nunca): se da por perdida y se abre otra enseguida.
        if (DateTime.now().difference(_lastPong) > deadAfter) {
          debugPrint('Relevo: la conexión no responde; se abre otra');
          _lost(gen, quick: true);
          unawaited(ws.close().timeout(const Duration(seconds: 5), onTimeout: () {}).catchError((_) {}));
          return;
        }
        try {
          ws.add('ping');
        } catch (_) {
          _lost(gen, quick: true);
        }
      });
      ws.listen(_onMessage,
          onDone: () => _lost(gen), onError: (_) => _lost(gen), cancelOnError: true);
    } catch (e) {
      debugPrint('Relevo: no se pudo conectar: $e');
      if (e.toString().contains('403')) state.value = RelayState.rejected;
      _lost(_gen);
    } finally {
      _connecting = false;
    }
  }

  /// [quick]: la conexión iba bien hasta ahora; se reintenta enseguida.
  void _lost(int gen, {bool quick = false}) {
    if (gen != _gen) return;
    _gen++;
    _ping?.cancel();
    _ws = null;
    _incoming.clear();
    if (_stopped) return;
    if (state.value != RelayState.rejected) state.value = RelayState.offline;
    // Reintentos cada vez más espaciados: 3 s, 6 s, 12 s… hasta 1 min.
    if (quick) _retries = 0;
    final wait = firstRetry * min(20, pow(2, min(_retries, 5)).toInt());
    _retries++;
    _retryTimer?.cancel();
    _retryTimer = Timer(wait > const Duration(minutes: 1) ? const Duration(minutes: 1) : wait, _connect);
  }

  /// El sistema avisa de que ha vuelto la red o el PC se ha despertado:
  /// si no hay conexión, se intenta ya en vez de esperar al siguiente turno.
  void nudge() {
    if (_stopped || _ws != null) return;
    _retryTimer?.cancel();
    _retries = 0;
    _connect();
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
