// Sincroniza este dispositivo con los nodos de la familia.
//
// Dos trabajos separados, para que uno no frene al otro:
//  - Los datos (mensajes, publicaciones, «me gusta»…): con cada nodo se
//    recibe lo que falta y se envía lo propio. Es rápido y va primero.
//  - Los archivos (fotos y audios), en segundo plano: los móviles descargan
//    las miniaturas y suben sus originales; los nodos guardan todos los
//    originales. Así un mensaje nuevo no espera a que bajen 300 fotos.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../data/file_store.dart';
import 'family_cipher.dart';
import 'role_guard.dart';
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

  /// Qué está haciendo ahora mismo («Recibiendo los datos (1200)…»),
  /// mientras sincroniza.
  final String? step;

  SyncStatus copyWith({String? step}) => SyncStatus(
    running: running,
    lastOk: lastOk,
    lastError: lastError,
    reachable: reachable,
    peers: peers,
    step: step,
    checked: checked,
  );
}

/// Cómo va la descarga de fotos en segundo plano.
class FilesStatus {
  const FilesStatus({this.pending = 0, this.done = 0, this.waitingForWifi = false});

  /// Fotos (y audios) que faltan por traer a este dispositivo.
  final int pending;

  /// Las que ya han llegado en esta tanda.
  final int done;

  /// Hay muchas por bajar y el móvil está con datos móviles: se espera al
  /// wifi o a que la persona diga que sí.
  final bool waitingForWifi;

  bool get downloading => pending > 0 && !waitingForWifi;
}

class SyncService {
  SyncService(this.store, this.files, {required this.isNode, http.Client? client}) : _http = client ?? http.Client();

  final SyncStore store;
  final FileStore files;

  /// Este dispositivo guarda todos los originales (versión de escritorio).
  final bool isNode;

  /// Un solo cliente para todo: reutiliza las conexiones (sobre todo la del
  /// relevo, con su cifrado), en vez de abrir una nueva en cada petición.
  final http.Client _http;

  final status = ValueNotifier(const SyncStatus());
  final filesStatus = ValueNotifier(const FilesStatus());

  /// Se llama tras recibir datos (p. ej. para completar una unión).
  Future<void> Function()? afterSync;

  /// Se llama en cuanto llega una tanda de datos, sin esperar al resto ni a
  /// las fotos: así quien se une entra enseguida y lo demás sigue llegando.
  Future<void> Function()? afterReceive;

  /// ¿Se pueden descargar ya [count] archivos? En el móvil con datos
  /// móviles, las descargas grandes esperan a que la persona diga que sí.
  /// Sin definir, siempre se puede.
  Future<bool> Function(int count)? mayDownload;

  void _step(String text) {
    if (status.value.running) status.value = status.value.copyWith(step: text);
  }

  Timer? _timer;
  bool _busy = false;
  bool _again = false;
  StreamSubscription<void>? _local;
  Timer? _localDebounce;

  bool _watching = false;
  int _watchGen = 0;

  /// Por cada servidor (sus direcciones juntas), la que funcionó la última
  /// vez: se prueba primero. Si fue la del relevo, las de casa se comprueban
  /// aparte, en segundo plano y como mucho una vez por minuto: fuera de casa
  /// no responden, y esperarlas retrasaba los mensajes hasta 3 s por cada
  /// una.
  final _preferred = <String, String>{};
  final _homeTried = <String, DateTime>{};

  /// Servidores que solo tienen direcciones de casa y no respondieron (p. ej.
  /// una dirección vieja de la invitación): se saltan durante un minuto y se
  /// comprueban aparte, para no retrasar cada mensaje 3 s.
  final _homeOnlyFailed = <String, DateTime>{};

  /// Lo que tenía cada servidor la última vez: así lo propio se envía en la
  /// misma petición en la que se recibe (una ida y vuelta en vez de dos).
  final _theirs = <String, Map<String, int>>{};

  /// Una dirección buena de cada servidor que ha respondido, por su id.
  final _reachableNodes = <String, String>{};

  /// Lista de archivos que ya se comprobó con cada servidor: si no cambia,
  /// no hace falta volver a mandarla.
  final _filesSent = <String, int>{};

  bool _replayed = false;

  /// Archivos que ya se sabe que están aquí (para no mirar el disco cada vez).
  final _present = <String>{};

  /// Último cambio propio cuyos archivos ya se ofrecieron a los servidores.
  int? _uploadedUpTo;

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

  /// Orden en que probar las direcciones de un servidor: primero la que
  /// funcionó la última vez y las de su mismo tipo (casa o relevo), luego
  /// las demás.
  List<String> _order(List<String> group) {
    final pref = _preferred[group.join(' ')];
    if (pref == null || !group.contains(pref)) return group;
    final viaRelay = relayBaseOf(pref) != null;
    if (viaRelay) _checkHomeLater(group);
    bool same(String u) => (relayBaseOf(u) != null) == viaRelay;
    return [pref, ...group.where((u) => u != pref && same(u)), ...group.where((u) => !same(u))];
  }

  /// Fuera de casa se va por el relevo sin esperar; de vez en cuando se mira
  /// aparte si alguna dirección de casa responde (se ha vuelto a casa), y si
  /// es así se usa a partir de la siguiente vez.
  void _checkHomeLater(List<String> group) {
    final key = group.join(' ');
    final homes = [
      for (final u in group)
        if (relayBaseOf(u) == null) u,
    ];
    final last = _homeTried[key];
    if (homes.isEmpty || (last != null && DateTime.now().difference(last) < const Duration(minutes: 1))) return;
    _homeTried[key] = DateTime.now();
    unawaited(
      _firstAnswering(homes).then((u) {
        if (u == null) return;
        _preferred[key] = u;
        // Un servidor que se estaba saltando vuelve a responder: a por él.
        if (_homeOnlyFailed.remove(key) != null) kick();
      }),
    );
  }

  /// Comprueba a la vez todas las direcciones de casa (3 s como mucho) y
  /// devuelve la primera que responde.
  Future<String?> _firstAnswering(List<String> urls) {
    if (urls.isEmpty) return Future.value(null);
    final done = Completer<String?>();
    var left = urls.length;
    for (final u in urls) {
      _answers(u).then((ok) {
        left--;
        if (done.isCompleted) return;
        if (ok) {
          done.complete(u);
        } else if (left == 0) {
          done.complete(null);
        }
      });
    }
    return done.future;
  }

  /// Recorre las direcciones de un servidor en orden hasta que [attempt]
  /// funciona. Las de casa se comprueban todas a la vez antes de usarlas, y
  /// solo se intenta la que responde; [unreachable] recibe las demás.
  Future<void> _eachAddress(
    List<String> group,
    Future<bool> Function(String url) attempt, {
    Future<void> Function(String url)? unreachable,
  }) async {
    final key = group.join(' ');
    final homeOnly = group.every((u) => relayBaseOf(u) == null);
    final failed = _homeOnlyFailed[key];
    if (homeOnly && failed != null && DateTime.now().difference(failed) < const Duration(minutes: 1)) {
      _checkHomeLater(group);
      return;
    }
    String? homeOk;
    var probed = false;
    for (final url in _order(group)) {
      if (relayBaseOf(url) == null) {
        if (!probed) {
          probed = true;
          _step('Conectando con el PC de la familia…');
          homeOk = await _firstAnswering([
            for (final u in group)
              if (relayBaseOf(u) == null) u,
          ]);
        }
        if (url != homeOk) {
          if (homeOk == null) await unreachable?.call(url);
          continue;
        }
      } else {
        _step('Conectando por internet con el PC de la familia…');
      }
      if (await attempt(url)) {
        _homeOnlyFailed.remove(key);
        return;
      }
    }
    if (homeOnly) {
      _homeOnlyFailed[key] = DateTime.now();
      _homeTried[key] = DateTime.now();
    }
  }

  /// Comprobación rápida antes de probar una dirección de casa: fuera de
  /// casa no responde, y así no se esperan 30 s antes de pasar al relevo.
  Future<bool> _answers(String url) async {
    try {
      final r = await _http.get(Uri.parse('$url/hola')).timeout(const Duration(seconds: 3));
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
      _localDebounce = Timer(const Duration(milliseconds: 150), () async {
        if (await store.flush() > 0) kick();
      });
    });
    syncNow();
    watch(true);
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

  // ------------------------------------------------- Peticiones en espera

  /// Con la app a la vista, el móvil deja una petición en espera en el PC
  /// de la familia, que contesta en cuanto hay algo nuevo: así los mensajes
  /// llegan al instante. En segundo plano se deja de esperar.
  ///
  /// Los PC esperan así a cada uno de los otros PC (siempre, no solo a la
  /// vista): lo que llega a uno pasa al otro al momento.
  void watch(bool on) {
    if (on == _watching) return;
    _watching = on;
    _watchGen++;
    if (!on) return;
    // Se espera a cada PC por separado (el móvil también): lo que se escribe
    // en uno llega directo, sin tener que pasar antes por otro PC.
    _nodeWatchers.clear();
    _startNodeWatchers();
  }

  final _nodeWatchers = <String>{};

  void _startNodeWatchers() {
    if (!_watching) return;
    for (final id in _reachableNodes.keys) {
      if (_nodeWatchers.add(id)) _watchLoop(_watchGen, () => _reachableNodes[id]);
    }
  }

  Future<void> _watchLoop(int gen, String? Function() target) async {
    var fails = 0;
    while (_watching && gen == _watchGen) {
      final url = target();
      final fam = await _family();
      if (url == null || fam == null) {
        await Future.delayed(const Duration(seconds: 3));
        continue;
      }
      try {
        final res = await _post(url, fam.familyId, fam.cipher, 'wait', {
          'have': await store.vector(),
        }, timeout: const Duration(seconds: 45));
        fails = 0;
        if (gen != _watchGen) return;
        if (res['changed'] == true) {
          kick();
          // Se espera a tenerlo antes de volver a preguntar.
          while ((_busy || _again) && gen == _watchGen) {
            await Future.delayed(const Duration(milliseconds: 100));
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

  // ------------------------------------------------- Datos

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
    // Mientras se reintenta, se conserva el último error para poder enseñarlo.
    status.value = SyncStatus(
      running: true,
      lastOk: status.value.lastOk,
      lastError: status.value.lastError,
      reachable: status.value.reachable,
      peers: list.length,
      checked: status.value.checked,
    );
    try {
      final fam = await _family();
      if (fam != null) {
        await store.flush();
        // Recorre todo el registro: basta una vez por arranque (sirve tras
        // actualizar la app), no en cada mensaje.
        if (!_replayed) {
          await store.replayUnapplied();
          _replayed = true;
        }
        // Un mismo nodo puede tener varias direcciones: basta con una.
        final seen = <String>{};
        for (final group in groups) {
          await _eachAddress(group, (url) async {
            try {
              final node = await _syncWith(url, fam.familyId, fam.cipher);
              _preferred[group.join(' ')] = url;
              _reachableNodes[node] = url;
              await store.markPeer(url);
              if (seen.add(node)) reachable++;
              return true;
            } catch (e) {
              await store.markPeer(url, error: _describe(e));
              return false;
            }
          }, unreachable: (url) => store.markPeer(url, error: 'No se puede conectar'));
        }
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
      } else if (reachable > 0) {
        // Las fotos, aparte: no frenan los mensajes.
        syncFiles();
      }
      _startNodeWatchers();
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

  Future<Map<String, dynamic>> _post(
    String url,
    String familyId,
    FamilyCipher cipher,
    String path,
    Map<String, Object?> body, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final sealed = await cipher.seal(utf8.encode(jsonEncode(body)));
    final res = await _http
        .post(_uri(url, familyId, path), body: sealed, headers: {'content-type': 'application/octet-stream'})
        .timeout(timeout);
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    return jsonDecode(utf8.decode(await cipher.open(res.bodyBytes))) as Map<String, dynamic>;
  }

  /// Devuelve el id del nodo con el que ha sincronizado.
  Future<String> _syncWith(String url, String familyId, FamilyCipher cipher) async {
    final me = await store.deviceId();
    // 1. Recibir lo que nos falta (por tandas). Si ya se sabe qué tenía el
    //    servidor, lo propio nuevo va en la misma petición.
    Map<String, dynamic> res;
    final known = _theirs[url];
    var push = known == null ? const <Change>[] : await store.changesSince(known, limit: 1000);
    var theirs = <String, int>{};
    var received = 0;
    try {
      do {
        res = await _post(url, familyId, cipher, 'sync', {
          'device': me,
          'have': await store.vector(),
          'push': [for (final c in push) c.toJson()],
        });
        push = const [];
        final changes = res['changes'] as List;
        if (changes.isNotEmpty) {
          received += changes.length;
          _step('Recibiendo los datos de la familia ($received)…');
        }
        await store.apply([for (final c in changes) Change.fromJson((c as Map).cast())]);
        theirs = (res['have'] as Map).cast<String, int>();
        // Cada tanda cuenta: quien se une entra en cuanto llega su ficha.
        if (changes.isNotEmpty) await afterReceive?.call();
      } while (res['more'] == true);
      // Ya al día: vigilar los cambios de rol (y publicar mi clave si soy admin).
      await RoleGuard(store).afterFullSync(thisDeviceName());
      // 2. Enviar lo que aún le falta.
      push = await store.changesSince(theirs, limit: 1000);
      while (push.isNotEmpty) {
        res = await _post(url, familyId, cipher, 'sync', {
          'device': me,
          'have': await store.vector(),
          'push': [for (final c in push) c.toJson()],
        });
        theirs = (res['have'] as Map).cast<String, int>();
        push = await store.changesSince(theirs, limit: 1000);
      }
    } catch (_) {
      _theirs.remove(url);
      rethrow;
    }
    _theirs[url] = theirs;
    return res['node'] as String? ?? url;
  }

  // ------------------------------------------------- Archivos

  Future<void>? _filesRun;
  bool _filesAgain = false;
  Timer? _filesRetry;
  int _filesFails = 0;
  int _uploadFails = 0;
  Timer? _uploadRetry;

  /// Si hay fotos propias subiéndose o si la última subida falló (para
  /// «Subiendo…» y «Reintentar» en tu historia).
  final uploadState = ValueNotifier(UploadState.idle);
  int _putting = 0;

  /// Primera espera para volver a subir lo que falló (luego crece, hasta 2 min).
  Duration uploadRetryBase = const Duration(seconds: 15);

  /// Las descargas grandes con datos móviles: ya se dijo que sí.
  bool mobileDataAllowed = false;

  /// Trae y lleva fotos en segundo plano. Se puede llamar cuantas veces haga
  /// falta: si ya está en marcha, vuelve a mirar al acabar. El Future acaba
  /// cuando ya no queda nada por hacer (lo usan las pruebas).
  Future<void> syncFiles() {
    final running = _filesRun;
    if (running != null) {
      _filesAgain = true;
      return running;
    }
    final run = _filesLoop().whenComplete(() => _filesRun = null);
    _filesRun = run;
    return run;
  }

  Future<void> _filesLoop() async {
    do {
      _filesAgain = false;
      try {
        await _filesPass();
      } catch (e) {
        debugPrint('Fotos: $e');
      }
    } while (_filesAgain);
  }

  Future<void> _filesPass() async {
    final fam = await _family();
    final urls = _reachableNodes.values.toSet().toList();
    if (fam == null || urls.isEmpty) return;

    // 1. Subir lo propio primero (una foto recién mandada al chat no espera
    //    a las descargas). Solo si hay cambios propios desde la última vez.
    //    A todos los PC a la vez: uno apagado no retrasa a los demás. Si
    //    alguno falla (se ha cortado, estaba apagado), se reintenta solo en
    //    un rato: una foto del chat no puede quedarse sin llegar.
    final mine = (await store.vector())[await store.deviceId()];
    if (mine != _uploadedUpTo) {
      final results = await Future.wait([
        for (final url in urls)
          _upload(url, fam.familyId, fam.cipher).then(
            (_) => true,
            onError: (Object e) {
              debugPrint('Fotos: no se han podido subir a $url: $e');
              return false;
            },
          ),
      ]);
      if (results.every((ok) => ok)) {
        uploadState.value = UploadState.idle;
        _uploadedUpTo = mine;
        _uploadFails = 0;
        _uploadRetry?.cancel();
      } else {
        uploadState.value = UploadState.failed;
        _uploadFails++;
        _uploadRetry?.cancel();
        final wait = uploadRetryBase * _uploadFails;
        _uploadRetry = Timer(wait > const Duration(minutes: 2) ? const Duration(minutes: 2) : wait, syncFiles);
      }
    }

    // 2. Bajar lo que falta: miniaturas siempre; originales solo en los nodos.
    final missing = <({String kind, String name})>[];
    for (final f in await store.referencedFiles(originals: isNode)) {
      final key = '${f.kind}/${f.name}';
      if (_present.contains(key)) continue;
      if (await (await files.local(f.kind, f.name)).exists()) {
        _present.add(key);
      } else {
        missing.add(f);
      }
    }
    if (missing.isEmpty) {
      filesStatus.value = const FilesStatus();
      _filesFails = 0;
      return;
    }
    if (mayDownload != null && !mobileDataAllowed && !await mayDownload!(missing.length)) {
      filesStatus.value = FilesStatus(pending: missing.length, waitingForWifi: true);
      return;
    }
    // Varias a la vez (por el relevo, de una en una, iba muy lento). Si una
    // falla se sigue con las demás; si fallan muchas seguidas (se ha ido la
    // conexión), se para y se vuelve a probar más tarde.
    var done = 0, failed = 0, failsInARow = 0;
    filesStatus.value = FilesStatus(pending: missing.length);
    for (var i = 0; i < missing.length && failsInARow < 8; i += 4) {
      // Si llega algo nuevo (un mensaje con foto), se atiende antes.
      if (_filesAgain && i > 0) break;
      final batch = missing.skip(i).take(4).toList();
      final ok = await Future.wait([
        for (final f in batch) _downloadAny(urls, fam.familyId, fam.cipher, f.kind, f.name),
      ]);
      for (var j = 0; j < batch.length; j++) {
        if (ok[j]) _present.add('${batch[j].kind}/${batch[j].name}');
      }
      final got = ok.where((r) => r).length;
      done += got;
      failed += batch.length - got;
      failsInARow = got == 0 ? failsInARow + batch.length : 0;
      filesStatus.value = FilesStatus(pending: missing.length - done, done: done);
    }
    // Una foto recién llegada puede no estar aún en el servidor (quien la
    // mandó la está subiendo): se vuelve a probar en un rato.
    if (failed > 0 && !_filesAgain) {
      _filesFails++;
      _filesRetry?.cancel();
      _filesRetry = Timer(Duration(seconds: (_filesFails * 10).clamp(10, 120)), syncFiles);
    } else if (failed == 0) {
      _filesFails = 0;
    }
  }

  Future<bool> _downloadAny(List<String> urls, String familyId, FamilyCipher cipher, String kind, String name) async {
    for (final url in urls) {
      try {
        if (await _download(url, familyId, cipher, kind, name)) return true;
      } catch (_) {}
    }
    return false;
  }

  Future<void> _upload(String url, String familyId, FamilyCipher cipher) async {
    final mine = <Map<String, String>>[];
    for (final f in await store.referencedFiles(originals: true)) {
      if (await (await files.local(f.kind, f.name)).exists()) mine.add({'kind': f.kind, 'name': f.name});
    }
    if (mine.isEmpty) return;
    final sig = Object.hashAll([for (final f in mine) '${f['kind']}/${f['name']}']);
    if (_filesSent[url] == sig) return;
    final res = await _post(url, familyId, cipher, 'files/missing', {'files': mine});
    final missing = (res['missing'] as List).cast<Map>();
    if (missing.isNotEmpty) {
      _putting++;
      uploadState.value = UploadState.uploading;
    }
    try {
      for (final f in missing) {
        final kind = f['kind'] as String, name = f['name'] as String;
        final bytes = await (await files.local(kind, name)).readAsBytes();
        final r = await _http
            .put(_uri(url, familyId, 'files/$kind/$name'), body: await cipher.seal(bytes))
            .timeout(const Duration(minutes: 3));
        if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode} al subir $name');
      }
    } finally {
      if (missing.isNotEmpty && --_putting == 0 && uploadState.value == UploadState.uploading) {
        uploadState.value = UploadState.idle;
      }
    }
    _filesSent[url] = sig;
  }

  Future<bool> _download(String url, String familyId, FamilyCipher cipher, String kind, String name) async {
    final r = await _http.get(_uri(url, familyId, 'files/$kind/$name')).timeout(const Duration(minutes: 3));
    if (r.statusCode != 200) return false;
    return files.saveIncoming(kind, name, await cipher.open(r.bodyBytes));
  }

  /// Trae un archivo concreto (p. ej. un original al abrir una foto).
  Future<bool> fetchFile(String kind, String name) async {
    final fam = await _family();
    if (fam == null) return false;
    var got = false;
    for (final group in await peerGroups()) {
      await _eachAddress(group, (url) async {
        try {
          got = await _download(url, fam.familyId, fam.cipher, kind, name);
          return true;
        } catch (_) {
          return false;
        }
      });
      if (got) return true;
    }
    return false;
  }

  // ------------------------------------------------- Como servidor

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
  Future<Map<String, Object?>> answerWait(
    Map<String, dynamic> req, {
    Duration max = const Duration(seconds: 25),
  }) async {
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
    _filesRetry?.cancel();
    _uploadRetry?.cancel();
    _http.close();
    uploadState.dispose();
    status.dispose();
    filesStatus.dispose();
  }
}

enum UploadState { idle, uploading, failed }
