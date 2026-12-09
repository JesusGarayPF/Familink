// Sincroniza este dispositivo con los nodos de la familia.
//
// Con cada nodo: 1) recibe lo que le falta, 2) envía lo que le falta al
// nodo, 3) intercambia archivos. Los móviles descargan todas las
// miniaturas y suben sus originales; los nodos guardan todos los originales.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../data/file_store.dart';
import 'family_cipher.dart';
import 'sync_store.dart';

class SyncStatus {
  const SyncStatus({
    this.running = false,
    this.lastOk,
    this.lastError,
    this.reachable = 0,
    this.peers = 0,
    this.step,
    this.checked = false,
  });
  final bool running;

  /// Ya se ha intentado sincronizar al menos una vez.
  final bool checked;
  final DateTime? lastOk;
  final String? lastError;
  final int reachable;

  /// Direcciones de servidores que conoce este dispositivo.
  final int peers;

  /// Qué está haciendo ahora mismo («Bajando fotos: 12 de 340»), mientras
  /// sincroniza.
  final String? step;

  SyncStatus copyWith({String? step}) => SyncStatus(
      running: running,
      lastOk: lastOk,
      lastError: lastError,
      reachable: reachable,
      peers: peers,
      step: step,
      checked: checked);
}

class SyncService {
  SyncService(this.store, this.files, {required this.isNode});

  final SyncStore store;
  final FileStore files;

  /// Este dispositivo guarda todos los originales (versión de escritorio).
  final bool isNode;

  final status = ValueNotifier(const SyncStatus());

  /// Se llama tras recibir datos (p. ej. para completar una unión).
  Future<void> Function()? afterSync;

  /// Se llama en cuanto llegan datos nuevos, antes de bajar las fotos: así
  /// quien se une entra enseguida y las miniaturas siguen llegando después.
  Future<void> Function()? afterReceive;

  void _step(String text) {
    if (status.value.running) status.value = status.value.copyWith(step: text);
  }
  Timer? _timer;
  bool _busy = false;
  bool _again = false;
  StreamSubscription<void>? _local;
  Timer? _localDebounce;

  /// Dirección por la que funcionó la última sincronización (la de casa o
  /// la del relevo): ahí se deja la petición en espera.
  String? _lastGood;
  bool _watching = false;
  int _watchGen = 0;

  /// Lista de archivos que ya se comprobó con cada servidor: si no cambia,
  /// no hace falta volver a mandarla.
  final _filesSent = <String, int>{};

  Future<({String familyId, FamilyCipher cipher})?> _family() async {
    final key = await store.setting('familyKey');
    final fam = await store.setting('familyId');
    if (key == null || fam == null) return null;
    return (familyId: fam, cipher: FamilyCipher(base64Url.decode(key)));
  }

  /// Servidores a los que conectarse: los añadidos a mano y los nodos
  /// que la familia conoce (menos este mismo).
  Future<List<String>> peers() async => [for (final g in await peerGroups()) ...g];

  /// Las direcciones agrupadas por servidor: con cada uno basta sincronizar
  /// por una. Van primero las de casa y al final la del relevo.
  Future<List<List<String>>> peerGroups() async {
    final me = await store.deviceId();
    final seen = <String>{};
    final groups = <List<String>>[];
    final rows = await store.db.customSelect('SELECT id, urls FROM nodes').get();
    for (final r in rows) {
      if (r.read<String>('id') == me) continue;
      final urls = (jsonDecode(r.read<String>('urls')) as List).cast<String>().where(seen.add).toList();
      if (urls.isNotEmpty) groups.add(urls);
    }
    for (final u in await store.manualPeers()) {
      if (seen.add(u)) groups.add([u]);
    }
    return groups;
  }

  /// Comprobación rápida antes de probar una dirección de casa: fuera de
  /// casa no responde, y así no se esperan 30 s antes de pasar al relevo.
  Future<bool> _answers(String url) async {
    try {
      final r = await http.get(Uri.parse('$url/hola')).timeout(const Duration(seconds: 3));
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  void start({Duration every = const Duration(seconds: 20)}) {
    _timer?.cancel();
    _timer = Timer.periodic(every, (_) => syncNow());
    // Cualquier cambio hecho aquí (un mensaje, un «me gusta»…) sale al
    // momento, sin esperar a la siguiente vuelta.
    _local?.cancel();
    _local = store.db.tableUpdates().listen((_) {
      _localDebounce?.cancel();
      _localDebounce = Timer(const Duration(milliseconds: 250), () async {
        if (await store.flush() > 0) kick();
      });
    });
    syncNow();
    if (!isNode) watch(true);
  }

  void stop() {
    _timer?.cancel();
    _local?.cancel();
    _localDebounce?.cancel();
    watch(false);
  }

  /// Sincroniza ya; si hay una sincronización en marcha, otra al acabar.
  void kick() {
    if (_busy) {
      _again = true;
    } else {
      syncNow();
    }
  }

  /// Con la app a la vista, el móvil deja una petición en espera en el PC
  /// de la familia, que contesta en cuanto hay algo nuevo: así los mensajes
  /// llegan al instante. En segundo plano se deja de esperar.
  void watch(bool on) {
    if (on == _watching || isNode) return;
    _watching = on;
    _watchGen++;
    if (on) _watchLoop(_watchGen);
  }

  Future<void> _watchLoop(int gen) async {
    var fails = 0;
    while (_watching && gen == _watchGen) {
      final url = _lastGood;
      final fam = await _family();
      if (url == null || fam == null) {
        await Future.delayed(const Duration(seconds: 3));
        continue;
      }
      try {
        final res = await _post(url, fam.familyId, fam.cipher, 'wait', {'have': await store.vector()},
            timeout: const Duration(seconds: 45));
        fails = 0;
        if (gen != _watchGen) return;
        if (res['changed'] == true) {
          kick();
          // Se espera a tenerlo antes de volver a preguntar.
          while ((_busy || _again) && gen == _watchGen) {
            await Future.delayed(const Duration(milliseconds: 200));
          }
        }
      } catch (e) {
        fails++;
        // Un PC con una versión antigua no sabe esperar: se vuelve al ritmo
        // normal y se prueba de nuevo más tarde.
        final old = e.toString().contains('HTTP 404');
        await Future.delayed(Duration(seconds: old ? 120 : (fails * 3).clamp(3, 30)));
      }
    }
  }

  Future<void> syncNow() async {
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    _again = false;
    String? error;
    var reachable = 0;
    final groups = await peerGroups();
    final list = [for (final g in groups) ...g];
    status.value = SyncStatus(
        running: true, lastOk: status.value.lastOk, reachable: status.value.reachable, peers: list.length);
    try {
      final fam = await _family();
      if (fam != null) {
        await store.flush();
        await store.replayUnapplied();
        // Un mismo nodo puede tener varias direcciones: basta con una.
        final seen = <String>{};
        String? good;
        for (final group in groups) {
          for (final url in group) {
            try {
              _step(relayBaseOf(url) != null
                  ? 'Conectando por internet con el PC de la familia…'
                  : 'Conectando con el PC de la familia…');
              if (url != group.last && !await _answers(url)) throw Exception('No se puede conectar');
              final node = await _syncWith(url, fam.familyId, fam.cipher);
              good ??= url;
              await store.markPeer(url);
              if (seen.add(node)) reachable++;
              break;
            } catch (e) {
              await store.markPeer(url, error: _describe(e));
            }
          }
        }
        if (good != null) _lastGood = good;
        if (list.isNotEmpty && reachable == 0) error = 'Ningún servidor responde ahora mismo';
        if (reachable > 0) await afterSync?.call();
      }
    } catch (e) {
      error = _describe(e);
    } finally {
      _busy = false;
      status.value = SyncStatus(
        lastOk: error == null && reachable > 0 ? DateTime.now() : status.value.lastOk,
        lastError: error,
        reachable: reachable,
        peers: list.length,
        checked: true,
      );
      if (_again) {
        _again = false;
        scheduleMicrotask(syncNow);
      }
    }
  }

  String _describe(Object e) {
    final s = e.toString();
    if (s.contains('SecretBoxAuthenticationError') || s.contains('403')) return 'Clave de familia distinta';
    if (s.contains('503')) return 'El PC de la familia está apagado';
    if (s.contains('TimeoutException') || s.contains('SocketException') || s.contains('Connection')) {
      return 'No se puede conectar';
    }
    return s.length > 120 ? s.substring(0, 120) : s;
  }

  Uri _uri(String url, String familyId, String path) => Uri.parse('$url/v1/$familyId/$path');

  Future<Map<String, dynamic>> _post(String url, String familyId, FamilyCipher cipher, String path,
      Map<String, Object?> body, {Duration timeout = const Duration(seconds: 30)}) async {
    final sealed = await cipher.seal(utf8.encode(jsonEncode(body)));
    final res = await http
        .post(_uri(url, familyId, path), body: sealed, headers: {'content-type': 'application/octet-stream'})
        .timeout(timeout);
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    return jsonDecode(utf8.decode(await cipher.open(res.bodyBytes))) as Map<String, dynamic>;
  }

  /// Devuelve el id del nodo con el que ha sincronizado.
  Future<String> _syncWith(String url, String familyId, FamilyCipher cipher) async {
    final me = await store.deviceId();
    // 1. Recibir lo que nos falta (por tandas).
    Map<String, dynamic> res;
    var theirs = <String, int>{};
    var received = 0;
    do {
      res = await _post(url, familyId, cipher, 'sync', {'device': me, 'have': await store.vector(), 'push': []});
      final changes = res['changes'] as List;
      if (changes.isNotEmpty) {
        received += changes.length;
        _step('Recibiendo los datos de la familia ($received)…');
      }
      await store.apply([for (final c in changes) Change.fromJson((c as Map).cast())]);
      theirs = (res['have'] as Map).cast<String, int>();
    } while (res['more'] == true);
    if (received > 0) await afterReceive?.call();
    // 2. Enviar lo que le falta.
    var push = await store.changesSince(theirs, limit: 1000);
    while (push.isNotEmpty) {
      res = await _post(url, familyId, cipher, 'sync',
          {'device': me, 'have': await store.vector(), 'push': [for (final c in push) c.toJson()]});
      theirs = (res['have'] as Map).cast<String, int>();
      push = await store.changesSince(theirs, limit: 1000);
    }
    // 3. Archivos.
    await _syncFiles(url, familyId, cipher);
    return res['node'] as String? ?? url;
  }

  Future<void> _syncFiles(String url, String familyId, FamilyCipher cipher) async {
    // Descargar lo que falta aquí: miniaturas siempre; originales solo si
    // este dispositivo es un nodo.
    final missing = <({String kind, String name})>[];
    for (final f in await store.referencedFiles(originals: isNode)) {
      if (!await (await files.local(f.kind, f.name)).exists()) missing.add(f);
    }
    // Varias a la vez (por el relevo, de una en una, iba muy lento). Si una
    // falla se sigue con las demás; la siguiente vuelta lo vuelve a intentar.
    // Si fallan muchas seguidas (se ha ido la conexión), se para.
    var done = 0, failsInARow = 0;
    for (var i = 0; i < missing.length && failsInARow < 8; i += 4) {
      _step('Bajando fotos: $done de ${missing.length}');
      final batch = missing.skip(i).take(4);
      final ok = await Future.wait([
        for (final f in batch)
          _download(url, familyId, cipher, f.kind, f.name).catchError((Object _) => false),
      ]);
      done += ok.length;
      failsInARow = ok.every((r) => !r) ? failsInARow + ok.length : 0;
    }
    // Subir lo que el otro no tiene.
    final mine = <Map<String, String>>[];
    for (final f in await store.referencedFiles(originals: true)) {
      if (await (await files.local(f.kind, f.name)).exists()) mine.add({'kind': f.kind, 'name': f.name});
    }
    if (mine.isEmpty) return;
    final sig = Object.hashAll([for (final f in mine) '${f['kind']}/${f['name']}']);
    if (_filesSent[url] == sig) return;
    final res = await _post(url, familyId, cipher, 'files/missing', {'files': mine});
    for (final f in (res['missing'] as List).cast<Map>()) {
      final kind = f['kind'] as String, name = f['name'] as String;
      final bytes = await (await files.local(kind, name)).readAsBytes();
      final r = await http
          .put(_uri(url, familyId, 'files/$kind/$name'), body: await cipher.seal(bytes))
          .timeout(const Duration(minutes: 3));
      if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode} al subir $name');
    }
    _filesSent[url] = sig;
  }

  Future<bool> _download(String url, String familyId, FamilyCipher cipher, String kind, String name) async {
    final r = await http.get(_uri(url, familyId, 'files/$kind/$name')).timeout(const Duration(minutes: 3));
    if (r.statusCode != 200) return false;
    return files.saveIncoming(kind, name, await cipher.open(r.bodyBytes));
  }

  /// Trae un archivo concreto (p. ej. un original al abrir una foto).
  Future<bool> fetchFile(String kind, String name) async {
    final fam = await _family();
    if (fam == null) return false;
    for (final group in await peerGroups()) {
      for (final url in group) {
        try {
          if (url != group.last && !await _answers(url)) continue;
          if (await _download(url, fam.familyId, fam.cipher, kind, name)) return true;
          break;
        } catch (_) {}
      }
    }
    return false;
  }

  /// Para el servidor: responde a una petición de sincronización.
  Future<Map<String, Object?>> answerSync(Map<String, dynamic> req) async {
    final applied = await store.apply([for (final c in req['push'] as List) Change.fromJson((c as Map).cast())]);
    if (applied > 0) await afterSync?.call();
    await store.flush();
    final have = (req['have'] as Map).cast<String, int>();
    final changes = await store.changesSince(have, limit: 1000);
    return {
      'node': await store.deviceId(),
      'have': await store.vector(),
      'changes': [for (final c in changes) c.toJson()],
      'more': changes.length >= 1000,
    };
  }

  /// Para el servidor: espera (como mucho [max]) a tener algo que el móvil
  /// no tenga. Contesta enseguida si ya lo hay.
  Future<Map<String, Object?>> answerWait(Map<String, dynamic> req, {Duration max = const Duration(seconds: 25)}) async {
    final have = (req['have'] as Map).cast<String, int>();
    final until = DateTime.now().add(max);
    while (true) {
      final next = store.onChange.first;
      await store.flush();
      if (await store.isAheadOf(have)) return {'changed': true};
      final left = until.difference(DateTime.now());
      if (left <= Duration.zero) return {'changed': false};
      try {
        await next.timeout(left);
      } on TimeoutException {
        return {'changed': false};
      }
    }
  }

  /// Para el servidor: qué archivos de la lista no tiene este nodo.
  Future<Map<String, Object?>> answerMissing(Map<String, dynamic> req) async {
    final missing = <Map<String, String>>[];
    for (final f in (req['files'] as List).cast<Map>()) {
      final kind = f['kind'] as String, name = f['name'] as String;
      if (!fileKinds.contains(kind)) continue;
      if (!await (await files.local(kind, name)).exists()) missing.add({'kind': kind, 'name': name});
    }
    return {'missing': missing};
  }

  Future<void> dispose() async {
    stop();
    status.dispose();
  }
}
