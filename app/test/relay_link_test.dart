// El PC conectado a un relevo simulado (hace lo mismo que relevo/src/index.js):
// una petición que llega al relevo acaba en el PC y la respuesta vuelve.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:red_familiar/sync/relay_link.dart';
import 'package:red_familiar/sync/relay_protocol.dart';
import 'package:shelf/shelf.dart';

class _FakeRelay {
  late HttpServer server;
  WebSocket? node;
  String? token;

  /// Deja de contestar a los «ping» (como una conexión colgada tras
  /// suspender el PC) y cuántas veces se ha conectado el PC.
  bool silent = false;
  int connections = 0;
  int _next = 0;
  final _pending = <int, (Completer<(int, List<int>)>, BytesBuilder, List<int>)>{};

  String get base => 'http://127.0.0.1:${server.port}';

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final parts = req.uri.pathSegments;
      if (parts.length >= 3 && parts[2] == 'conectar') {
        token = req.headers.value('x-familia-token');
        final ws = await WebSocketTransformer.upgrade(req);
        node = ws;
        connections++;
        ws.listen((m) {
          if (m is String) {
            if (m == 'ping' && !silent) ws.add('pong');
            return;
          }
          final f = decodeRelayFrame(m as Uint8List);
          final p = _pending[f.id]!;
          if (f.first) p.$3.add(f.head!['s'] as int);
          p.$2.add(f.data);
          if (f.last) p.$1.complete((p.$3.single, p.$2.takeBytes()));
        });
        return;
      }
      final body = BytesBuilder();
      await for (final c in req) {
        body.add(c);
      }
      final id = ++_next;
      final done = Completer<(int, List<int>)>();
      _pending[id] = (done, BytesBuilder(), <int>[]);
      for (final f in encodeRelayFrames(id, {'m': req.method, 'p': '/${parts.skip(2).join('/')}'}, body.takeBytes())) {
        node!.add(f);
      }
      final (status, bytes) = await done.future;
      req.response.statusCode = status;
      req.response.add(bytes);
      await req.response.close();
    });
  }
}

void main() {
  test('una petición al relevo llega al PC y vuelve la respuesta, también grande', () async {
    final relay = _FakeRelay();
    await relay.start();
    final nodeId = 'c' * 32;
    final link = RelayLink(
      baseUrl: relay.base,
      nodeId: nodeId,
      token: 't' * 43,
      handler: (req) async {
        final body = await req.read().expand((c) => c).toList();
        // Devuelve la ruta y el cuerpo al revés, multiplicado para forzar trozos.
        return Response.ok([...req.url.path.codeUnits, ...List.generate(300000, (i) => body[i % body.length])]);
      },
    );
    link.start();
    for (var i = 0; i < 50 && link.state.value != RelayState.connected; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(link.state.value, RelayState.connected);
    expect(relay.token, 't' * 43);
    expect(link.publicUrl, '${relay.base}/n/$nodeId');

    final r = await http.post(Uri.parse('${link.publicUrl}/v1/fam/sync'), body: [9, 8, 7]);
    expect(r.statusCode, 200);
    expect(String.fromCharCodes(r.bodyBytes.take(11)), 'v1/fam/sync');
    expect(r.bodyBytes.length, 11 + 300000);
    expect(r.bodyBytes.sublist(11, 14), [9, 8, 7]);

    await link.stop();
    await relay.server.close(force: true);
  });

  test('si la conexión con el relevo se queda colgada, el PC abre otra solo', () async {
    final relay = _FakeRelay();
    await relay.start();
    final link = RelayLink(
      baseUrl: relay.base,
      nodeId: 'd' * 32,
      token: 't' * 43,
      handler: (req) async => Response.ok('hola'),
      pingEvery: const Duration(milliseconds: 100),
      deadAfter: const Duration(milliseconds: 350),
      firstRetry: const Duration(milliseconds: 50),
    );
    Future<void> until(bool Function() ok) async {
      for (var i = 0; i < 100 && !ok(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }

    link.start();
    await until(() => link.state.value == RelayState.connected);
    expect(relay.connections, 1);

    // El relevo deja de contestar: el PC se da cuenta y vuelve a conectar.
    relay.silent = true;
    await until(() => relay.connections >= 2);
    expect(relay.connections, greaterThanOrEqualTo(2));
    relay.silent = false;
    await until(() => link.state.value == RelayState.connected);
    expect(link.state.value, RelayState.connected);

    // Y las peticiones vuelven a llegar al PC por la conexión nueva.
    final r = await http.get(Uri.parse('${relay.base}/n/${'d' * 32}/v1/x'));
    expect(r.statusCode, 200);
    expect(r.body, 'hola');
    await link.stop();
    await relay.server.close(force: true);
  });
}
