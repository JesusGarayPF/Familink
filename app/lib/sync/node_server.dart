// Servidor del nodo familiar (solo en la versión de escritorio).
//
// Escucha en el puerto 47800. Todo el contenido entra y sale cifrado con
// la clave de la familia: una petición que no se puede descifrar se
// rechaza, así que solo los dispositivos de la familia pueden usarlo.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

import '../data/file_store.dart';
import 'family_cipher.dart';
import 'relay_link.dart';
import 'relay_protocol.dart';
import 'sync_service.dart';
import 'sync_store.dart';

class NodeServer {
  NodeServer(this.sync);

  final SyncService sync;
  HttpServer? _server;
  RelayLink? _relay;

  /// Estado de la conexión con el relevo (null: no hay relevo configurado).
  final relayState = ValueNotifier<RelayState?>(null);

  /// Tope de una petición: una foto original cabe de sobra.
  static const maxBody = 60 * 1024 * 1024;

  bool get running => _server != null;

  Future<void> start() async {
    if (_server != null) return;
    _server = await shelf_io.serve(handle, InternetAddress.anyIPv4, nodePort);
    await publishAddresses();
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
    await _stopRelay();
  }

  Future<void> _stopRelay() async {
    final r = _relay;
    _relay = null;
    r?.state.removeListener(_relayChanged);
    await r?.stop();
    relayState.value = null;
  }

  void _relayChanged() => relayState.value = _relay?.state.value;

  /// Conecta con el relevo si hay uno configurado y la familia ya tiene
  /// clave. Se puede llamar cuantas veces haga falta.
  Future<void> _ensureRelay() async {
    final store = sync.store;
    final base = await store.relayUrl();
    final key = await store.setting('familyKey');
    if (base == null || key == null) return _stopRelay();
    final id = await store.deviceId();
    if (_relay?.baseUrl == base) return;
    await _stopRelay();
    final link = RelayLink(
      baseUrl: base,
      nodeId: id,
      token: relayToken(base64Url.decode(key), id),
      handler: handle,
    );
    _relay = link;
    link.state.addListener(_relayChanged);
    _relayChanged();
    link.start();
  }

  /// Al volver a la app (o despertar el PC): si el relevo se había caído,
  /// se reconecta ya.
  void nudgeRelay() => _relay?.nudge();

  /// Vuelve a leer la dirección del relevo (tras cambiarla a mano).
  Future<void> relayChanged() async {
    await _ensureRelay();
    await publishAddresses();
  }

  /// Direcciones por las que se llega a este equipo: las de casa y, si hay
  /// relevo, la suya (siempre la última: es la más lenta).
  Future<List<String>> ownUrls() async => [
        ...await localUrls(),
        if (_relay != null) _relay!.publicUrl,
      ];

  /// Direcciones de este equipo en la red local.
  static Future<List<String>> localUrls() async {
    final out = <String>[];
    for (final ni in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
      // Las redes de máquinas virtuales (VirtualBox, Hyper-V, WSL…) no
      // llevan a ningún sitio: solo harían perder tiempo a los móviles.
      if (RegExp('virtualbox|vmware|vethernet|hyper-v|wsl|docker', caseSensitive: false).hasMatch(ni.name)) continue;
      for (final a in ni.addresses) {
        if (!a.isLoopback && !a.isLinkLocal) out.add('http://${a.address}:$nodePort');
      }
    }
    return out;
  }

  /// Anuncia a la familia en qué direcciones está este nodo.
  Future<void> publishAddresses() async {
    final store = sync.store;
    if (await store.setting('familyId') == null) return;
    if (_server != null) await _ensureRelay();
    final id = await store.deviceId();
    final urls = jsonEncode(await ownUrls());
    final row = await store.db
        .customSelect('SELECT urls FROM nodes WHERE id = ?', variables: [Variable.withString(id)])
        .getSingleOrNull();
    if (row?.read<String>('urls') == urls) return;
    await store.db.customStatement(
      'INSERT OR REPLACE INTO nodes (id, name, urls, updated_at) VALUES (?, ?, ?, ?)',
      [id, 'PC ${Platform.localHostname}', urls, DateTime.now().millisecondsSinceEpoch ~/ 1000],
    );
  }

  Future<Response> handle(Request req) async {
    final seg = req.url.pathSegments;
    if (seg.length == 1 && seg.first == 'hola') {
      return Response.ok('familia', headers: {'content-type': 'text/plain'});
    }
    if (seg.length < 3 || seg[0] != 'v1') return Response.notFound('');
    final store = sync.store;
    final familyId = await store.setting('familyId');
    final key = await store.setting('familyKey');
    if (familyId == null || key == null || seg[1] != familyId) return Response.notFound('');
    final cipher = FamilyCipher(base64Url.decode(key));
    if ((req.contentLength ?? 0) > maxBody) return Response(413);

    try {
      final rest = seg.sublist(2);
      if (req.method == 'POST' && rest.length == 1 && rest.first == 'sync') {
        return await _json(cipher, await sync.answerSync(await _readJson(req, cipher)));
      }
      if (req.method == 'POST' && rest.length == 1 && rest.first == 'wait') {
        return await _json(cipher, await sync.answerWait(await _readJson(req, cipher)));
      }
      if (req.method == 'POST' && rest.join('/') == 'files/missing') {
        return await _json(cipher, await sync.answerMissing(await _readJson(req, cipher)));
      }
      if (rest.length == 3 && rest[0] == 'files' && fileKinds.contains(rest[1])) {
        final kind = rest[1], name = p.basename(rest[2]);
        final file = await sync.files.local(kind, name);
        if (req.method == 'GET') {
          if (!await file.exists()) return Response.notFound('');
          return Response.ok(await cipher.seal(await file.readAsBytes()));
        }
        if (req.method == 'PUT') {
          final bytes = await cipher.open(await _bytes(req));
          final ok = await sync.files.saveIncoming(kind, name, bytes);
          return ok ? Response.ok('') : Response.badRequest();
        }
      }
      return Response.notFound('');
    } catch (e) {
      // Casi siempre: la petición no se ha podido descifrar.
      return Response.forbidden('');
    }
  }

  Future<List<int>> _bytes(Request req) async {
    final out = BytesBuilder(copy: false);
    await for (final chunk in req.read()) {
      out.add(chunk);
      if (out.length > maxBody) throw const HttpException('Petición demasiado grande');
    }
    return out.takeBytes();
  }

  Future<Map<String, dynamic>> _readJson(Request req, FamilyCipher cipher) async =>
      jsonDecode(utf8.decode(await cipher.open(await _bytes(req)))) as Map<String, dynamic>;

  Future<Response> _json(FamilyCipher cipher, Map<String, Object?> body) async =>
      Response.ok(await cipher.seal(utf8.encode(jsonEncode(body))),
          headers: {'content-type': 'application/octet-stream'});
}
