// Registro de cambios local: convierte las filas tocadas en cambios con
// reloj híbrido (HLC), calcula qué le falta a cada dispositivo y aplica
// los cambios recibidos con «gana el más reciente» por fila.
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../data/database.dart';
import '../data/file_store.dart';
import 'role_guard.dart';

/// Columnas con rutas de archivo: viajan solo con el nombre del archivo y
/// cada dispositivo las vuelve a montar con su propia carpeta.
const pathColumns = {
  'original_path': 'originales',
  'thumb_path': 'miniaturas',
  'photo_path': 'miniaturas',
  'audio_path': 'originales',
  'file_path': 'originales',
};

class Change {
  const Change({
    required this.origin,
    required this.seq,
    required this.hlc,
    required this.tbl,
    required this.pk,
    required this.data,
  });

  final String origin;
  final int seq;
  final String hlc;
  final String tbl;
  final String pk;

  /// null = la fila se ha borrado.
  final Map<String, Object?>? data;

  Map<String, Object?> toJson() => {'o': origin, 's': seq, 'h': hlc, 't': tbl, 'k': pk, 'd': data};

  factory Change.fromJson(Map<String, dynamic> j) => Change(
    origin: j['o'] as String,
    seq: j['s'] as int,
    hlc: j['h'] as String,
    tbl: j['t'] as String,
    pk: j['k'] as String,
    data: (j['d'] as Map?)?.cast<String, Object?>(),
  );
}

class SyncStore {
  SyncStore(this.db, this.files);

  final AppDatabase db;
  final FileStore files;

  late final Map<String, TableInfo> _tables = {
    for (final t in db.allTables)
      if (!localOnlyTables.contains(t.actualTableName)) t.actualTableName: t,
  };

  int _lastMillis = 0;
  int _counter = 0;

  final _changed = StreamController<void>.broadcast();

  /// Avisa cada vez que el registro tiene cambios nuevos (propios o
  /// recibidos). Lo usan las peticiones en espera de los móviles.
  Stream<void> get onChange => _changed.stream;

  /// ¿Tiene este registro algo que no esté en [have]?
  Future<bool> isAheadOf(Map<String, int> have) async {
    for (final e in (await vector()).entries) {
      if (e.value > (have[e.key] ?? 0)) return true;
    }
    return false;
  }

  // ------------------------------------------------------------- Ajustes

  Future<String?> setting(String name) async {
    final r = await db
        .customSelect('SELECT content FROM settings WHERE name = ?', variables: [Variable.withString(name)])
        .getSingleOrNull();
    return r?.read<String>('content');
  }

  Future<void> setSetting(String name, String value) async {
    await db.customStatement('INSERT OR REPLACE INTO settings (name, content) VALUES (?, ?)', [name, value]);
    db.notifyUpdates({TableUpdate.onTable(db.settings)});
  }

  /// Id estable de este dispositivo.
  Future<String> deviceId() async {
    final id = await setting('deviceId');
    if (id != null) return id;
    final rnd = Random.secure();
    final fresh = List.generate(16, (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    await setSetting('deviceId', fresh);
    return fresh;
  }

  /// Reloj híbrido: ordena cambios entre dispositivos aunque sus relojes
  /// no coincidan del todo. Se compara como texto.
  Future<String> _hlc() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now > _lastMillis) {
      _lastMillis = now;
      _counter = 0;
    } else {
      _counter++;
    }
    return '${_lastMillis.toString().padLeft(14, '0')}:${_counter.toString().padLeft(5, '0')}:${await deviceId()}';
  }

  void _observe(String remoteHlc) {
    final millis = int.tryParse(remoteHlc.split(':').first) ?? 0;
    if (millis > _lastMillis) {
      _lastMillis = millis;
      _counter = 0;
    }
  }

  // ------------------------------------------------- Cambios propios

  /// Convierte las filas pendientes en cambios del registro.
  Future<int> flush() async {
    final device = await deviceId();
    final n = await db.transaction(() async {
      final pending = await db.customSelect('SELECT tbl, pk FROM sync_pending').get();
      if (pending.isEmpty) return 0;
      final maxRow = await db
          .customSelect(
            'SELECT MAX(seq) AS m FROM sync_changes WHERE origin = ?',
            variables: [Variable.withString(device)],
          )
          .getSingle();
      var seq = maxRow.read<int?>('m') ?? 0;
      for (final row in pending) {
        final tbl = row.read<String>('tbl');
        final pk = row.read<String>('pk');
        final table = _tables[tbl];
        if (table != null) {
          final data = await _readRow(table, pk);
          final hlc = await _hlc();
          seq++;
          await db.customStatement(
            'INSERT INTO sync_changes (origin, seq, hlc, tbl, pk, data) VALUES (?, ?, ?, ?, ?, ?)',
            [device, seq, hlc, tbl, pk, data == null ? null : jsonEncode(data)],
          );
          await db.customStatement('INSERT OR REPLACE INTO sync_versions (tbl, pk, hlc) VALUES (?, ?, ?)', [
            tbl,
            pk,
            hlc,
          ]);
        }
        await db.customStatement('DELETE FROM sync_pending WHERE tbl = ? AND pk = ?', [tbl, pk]);
      }
      return pending.length;
    });
    if (n > 0) _changedNow();
    return n;
  }

  Future<Map<String, Object?>?> _readRow(TableInfo table, String pk) async {
    final keys = table.$primaryKey.map((c) => c.name).toList();
    final values = (jsonDecode(pk) as List).cast<Object?>();
    final where = keys.map((k) => '$k = ?').join(' AND ');
    final row = await db
        .customSelect(
          'SELECT * FROM ${table.actualTableName} WHERE $where',
          variables: [for (final v in values) _variable(v)],
        )
        .getSingleOrNull();
    if (row == null) return null;
    final data = Map<String, Object?>.of(row.data);
    for (final c in pathColumns.keys) {
      final v = data[c];
      if (v is String) data[c] = p.basename(v);
    }
    return data;
  }

  // ------------------------------------------------- Intercambio

  /// Último número de cambio conocido de cada dispositivo.
  // El vector se pide en cada sincronización y en cada petición en espera:
  // se guarda en memoria y se vuelve a calcular solo cuando el registro
  // cambia. [_vectorGen] evita guardar uno calculado antes de un cambio.
  Map<String, int>? _vector;
  int _vectorGen = 0;

  void _changedNow() {
    _vector = null;
    _vectorGen++;
    _changed.add(null);
  }

  Future<Map<String, int>> vector() async {
    final cached = _vector;
    if (cached != null) return Map.of(cached);
    final gen = _vectorGen;
    final rows = await db.customSelect('SELECT origin, MAX(seq) AS m FROM sync_changes GROUP BY origin').get();
    final v = {for (final r in rows) r.read<String>('origin'): r.read<int>('m')};
    if (gen == _vectorGen) _vector = v;
    return Map.of(v);
  }

  /// Cambios que el otro no tiene, según su vector. Se busca por el índice
  /// (origen, número): antes se leía el registro entero en cada petición, y
  /// con una familia grande eso era lo que más tardaba.
  Future<List<Change>> changesSince(Map<String, int> have, {int limit = 2000}) async {
    final mine = await vector();
    final out = <Change>[];
    for (final origin in mine.keys.toList()..sort()) {
      final from = have[origin] ?? 0;
      if (mine[origin]! <= from) continue;
      final rows = await db
          .customSelect(
            'SELECT * FROM sync_changes WHERE origin = ? AND seq > ? ORDER BY seq LIMIT ?',
            variables: [Variable.withString(origin), Variable.withInt(from), Variable.withInt(limit - out.length)],
          )
          .get();
      for (final r in rows) {
        final data = r.read<String?>('data');
        out.add(
          Change(
            origin: origin,
            seq: r.read<int>('seq'),
            hlc: r.read<String>('hlc'),
            tbl: r.read<String>('tbl'),
            pk: r.read<String>('pk'),
            data: data == null ? null : (jsonDecode(data) as Map).cast<String, Object?>(),
          ),
        );
      }
      if (out.length >= limit) break;
    }
    return out;
  }

  /// Aplica cambios recibidos. Devuelve cuántas filas han cambiado.
  Future<int> apply(List<Change> changes) async {
    if (changes.isEmpty) return 0;
    // Primero se registran las ediciones locales pendientes: si no, lo que
    // llega las pisaría sin compararlas y se perderían.
    await flush();
    final base = await files.baseDir();
    final touched = <TableInfo>{};
    var applied = 0;
    var fresh = 0;
    final guard = RoleGuard(this);
    var roleNews = false;
    // Los cambios de rol, al final: así su nota firmada (y la clave de quien
    // la firma) ya está si viene en la misma tanda.
    final ordered = [...changes.where((c) => c.tbl != 'memberships'), ...changes.where((c) => c.tbl == 'memberships')];
    await db.transaction(() async {
      await db.customStatement('UPDATE sync_flag SET applying = 1');
      try {
        for (final c in ordered) {
          final known = await db
              .customSelect(
                'SELECT 1 FROM sync_changes WHERE origin = ? AND seq = ?',
                variables: [Variable.withString(c.origin), Variable.withInt(c.seq)],
              )
              .getSingleOrNull();
          if (known != null) continue;
          _observe(c.hlc);
          await db.customStatement(
            'INSERT INTO sync_changes (origin, seq, hlc, tbl, pk, data) VALUES (?, ?, ?, ?, ?, ?)',
            [c.origin, c.seq, c.hlc, c.tbl, c.pk, c.data == null ? null : jsonEncode(c.data)],
          );
          fresh++;
          final table = _tables[c.tbl];
          if (table == null) continue;
          if (roleTables.contains(c.tbl)) roleNews = true;
          final current = await db
              .customSelect(
                'SELECT hlc FROM sync_versions WHERE tbl = ? AND pk = ?',
                variables: [Variable.withString(c.tbl), Variable.withString(c.pk)],
              )
              .getSingleOrNull();
          final currentHlc = current?.read<String>('hlc');
          if (currentHlc != null && currentHlc.compareTo(c.hlc) >= 0) continue;
          // Un cambio de rol sin firma de un admin no se aplica (se guarda:
          // si luego llega su firma, se vuelve a mirar).
          if (!await guard.allows(c)) continue;
          await _writeRow(table, c, base);
          if (c.tbl == 'device_keys' && c.data != null) await guard.pinRoot(c.data!['membership_id'] as String);
          await db.customStatement('INSERT OR REPLACE INTO sync_versions (tbl, pk, hlc) VALUES (?, ?, ?)', [
            c.tbl,
            c.pk,
            c.hlc,
          ]);
          touched.add(table);
          applied++;
        }
      } finally {
        await db.customStatement('UPDATE sync_flag SET applying = 0');
      }
    });
    if (touched.isNotEmpty) {
      db.notifyUpdates({for (final t in touched) TableUpdate.onTable(t)});
    }
    if (fresh > 0) _changedNow();
    // Han llegado firmas: los cambios de rol que esperaban, otra vez.
    if (roleNews) applied += await replayUnapplied(onlyTable: 'memberships');
    return applied;
  }

  // ------------------------------------------------- Copias de seguridad

  /// Todas las filas de todas las tablas compartidas, con las rutas de
  /// archivo reducidas a su nombre (igual que al sincronizar).
  Future<Map<String, List<Map<String, Object?>>>> exportTables() async {
    final out = <String, List<Map<String, Object?>>>{};
    for (final name in _tables.keys) {
      final rows = await db.customSelect('SELECT * FROM $name').get();
      out[name] = [
        for (final r in rows)
          {
            for (final e in r.data.entries)
              e.key: pathColumns.containsKey(e.key) && e.value is String ? p.basename(e.value as String) : e.value,
          },
      ];
    }
    return out;
  }

  /// Escribe filas de una copia. Pasan por los disparadores, así que se
  /// compartirán con los demás dispositivos en la próxima sincronización.
  Future<void> restoreTables(Map<String, List<Map<String, Object?>>> tables) async {
    final base = await files.baseDir();
    await db.transaction(() async {
      for (final e in tables.entries) {
        final table = _tables[e.key];
        if (table == null) continue;
        for (final row in e.value) {
          await _writeRow(table, Change(origin: '', seq: 0, hlc: '', tbl: e.key, pk: '', data: row), base);
        }
      }
    });
    db.notifyUpdates({for (final t in _tables.values) TableUpdate.onTable(t)});
  }

  /// Aplica cambios ya guardados que nunca llegaron a escribirse: los que
  /// recibió una versión anterior de la app que aún no conocía su tabla.
  Future<int> replayUnapplied({String? onlyTable}) async {
    final rows = await db
        .customSelect(
          'SELECT c.* FROM sync_changes c LEFT JOIN sync_versions v ON v.tbl = c.tbl AND v.pk = c.pk '
          'WHERE (v.hlc IS NULL OR v.hlc < c.hlc) ${onlyTable == null ? '' : 'AND c.tbl = ?'} ORDER BY c.hlc',
          variables: [if (onlyTable != null) Variable.withString(onlyTable)],
        )
        .get();
    final pending = <Change>[
      for (final r in rows)
        if (_tables.containsKey(r.read<String>('tbl')))
          Change(
            origin: r.read<String>('origin'),
            seq: r.read<int>('seq'),
            hlc: r.read<String>('hlc'),
            tbl: r.read<String>('tbl'),
            pk: r.read<String>('pk'),
            data: r.read<String?>('data') == null
                ? null
                : (jsonDecode(r.read<String>('data')) as Map).cast<String, Object?>(),
          ),
    ];
    if (pending.isEmpty) return 0;
    final base = await files.baseDir();
    final touched = <TableInfo>{};
    final guard = RoleGuard(this);
    var done = 0;
    await db.transaction(() async {
      await db.customStatement('UPDATE sync_flag SET applying = 1');
      try {
        for (final c in pending) {
          final table = _tables[c.tbl]!;
          if (!await guard.allows(c)) continue;
          done++;
          await _writeRow(table, c, base);
          if (c.tbl == 'device_keys' && c.data != null) await guard.pinRoot(c.data!['membership_id'] as String);
          await db.customStatement('INSERT OR REPLACE INTO sync_versions (tbl, pk, hlc) VALUES (?, ?, ?)', [
            c.tbl,
            c.pk,
            c.hlc,
          ]);
          touched.add(table);
        }
      } finally {
        await db.customStatement('UPDATE sync_flag SET applying = 0');
      }
    });
    db.notifyUpdates({for (final t in touched) TableUpdate.onTable(t)});
    return done;
  }

  Future<void> _writeRow(TableInfo table, Change c, String base) async {
    final name = table.actualTableName;
    final data = c.data;
    if (data == null) {
      final keys = table.$primaryKey.map((k) => k.name).toList();
      final values = (jsonDecode(c.pk) as List).cast<Object?>();
      await db.customStatement('DELETE FROM $name WHERE ${keys.map((k) => '$k = ?').join(' AND ')}', values);
      return;
    }
    // Solo columnas que existen aquí: tolera versiones distintas de la app.
    final known = table.$columns.map((c) => c.name).toSet();
    final cols = data.keys.where(known.contains).toList();
    final values = [
      for (final col in cols)
        pathColumns.containsKey(col) && data[col] is String
            ? p.join(base, pathColumns[col]!, data[col] as String)
            : data[col],
    ];
    await db.customStatement(
      'INSERT OR REPLACE INTO $name (${cols.join(', ')}) VALUES (${List.filled(cols.length, '?').join(', ')})',
      values,
    );
  }

  Variable _variable(Object? v) => switch (v) {
    null => const Variable(null),
    final int i => Variable.withInt(i),
    final double d => Variable.withReal(d),
    final String s => Variable.withString(s),
    _ => Variable(v),
  };

  // ------------------------------------------------- Archivos

  /// Archivos que el registro menciona: miniaturas (todas) y originales.
  Future<List<({String kind, String name})>> referencedFiles({required bool originals}) async {
    final out = <({String kind, String name})>[];
    final media = await db.customSelect('SELECT original_path, thumb_path FROM media_files').get();
    for (final m in media) {
      out.add((kind: 'miniaturas', name: p.basename(m.read<String>('thumb_path'))));
      if (originals) out.add((kind: 'originales', name: p.basename(m.read<String>('original_path'))));
    }
    // Las historias habladas pesan poco: se descargan en todos los dispositivos.
    final audios = await db
        .customSelect(
          'SELECT audio_path FROM voice_stories WHERE deleted_at IS NULL '
          'UNION SELECT audio_path FROM chat_messages WHERE audio_path IS NOT NULL AND deleted_at IS NULL '
          'UNION SELECT file_path FROM chat_messages WHERE file_path IS NOT NULL AND deleted_at IS NULL '
          'UNION SELECT audio_path FROM comments WHERE audio_path IS NOT NULL AND deleted_at IS NULL',
        )
        .get();
    for (final a in audios) {
      out.add((kind: 'originales', name: p.basename(a.read<String>('audio_path'))));
    }
    final photos = await db
        .customSelect(
          'SELECT photo_path FROM persons WHERE photo_path IS NOT NULL '
          'UNION SELECT photo_path FROM chats WHERE photo_path IS NOT NULL '
          'UNION SELECT photo_path FROM stickers WHERE deleted_at IS NULL',
        )
        .get();
    for (final r in photos) {
      out.add((kind: 'miniaturas', name: p.basename(r.read<String>('photo_path'))));
    }
    return out;
  }

  // ------------------------------------------------- Servidores conocidos

  Future<List<String>> manualPeers() async {
    final rows = await db.customSelect('SELECT url FROM sync_peers').get();
    final out = <String>[];
    for (final r in rows) {
      final url = r.read<String>('url');
      final fixed = repairUrl(url);
      if (fixed != url) {
        await db.customStatement('DELETE FROM sync_peers WHERE url = ?', [url]);
        await db.customStatement('INSERT OR IGNORE INTO sync_peers (url) VALUES (?)', [fixed]);
      }
      if (!out.contains(fixed)) out.add(fixed);
    }
    return out;
  }

  Future<void> addPeer(String url) =>
      db.customStatement('INSERT OR IGNORE INTO sync_peers (url) VALUES (?)', [normalizeUrl(url)]);

  Future<void> removePeer(String url) => db.customStatement('DELETE FROM sync_peers WHERE url = ?', [url]);

  Future<void> markPeer(String url, {String? error}) => db.customStatement(
    'INSERT INTO sync_peers (url, last_ok, last_error) VALUES (?, ?, ?) '
    'ON CONFLICT(url) DO UPDATE SET last_ok = COALESCE(excluded.last_ok, last_ok), last_error = excluded.last_error',
    [url, error == null ? DateTime.now().millisecondsSinceEpoch : null, error],
  );

  Future<Map<String, ({DateTime? lastOk, String? error})>> peerStatus() async {
    final rows = await db.customSelect('SELECT * FROM sync_peers').get();
    return {
      for (final r in rows)
        r.read<String>('url'): (
          lastOk: r.read<int?>('last_ok') == null ? null : DateTime.fromMillisecondsSinceEpoch(r.read<int>('last_ok')),
          error: r.read<String?>('last_error'),
        ),
    };
  }
}

String normalizeUrl(String url) {
  var u = url.trim();
  if (!u.startsWith('http://') && !u.startsWith('https://')) u = 'http://$u';
  while (u.endsWith('/')) {
    u = u.substring(0, u.length - 1);
  }
  final uri = Uri.parse(u);
  // El puerto de los nodos solo se añade a una dirección de casa escrita a
  // mano («192.168.1.20»). Antes se añadía también a la del relevo
  // («…/n/<id>:47800»), que así no funcionaba: quien se unía desde fuera de
  // casa se quedaba esperando para siempre.
  if (uri.scheme == 'http' && (uri.path.isEmpty || uri.path == '/') && !RegExp(r':\d+$').hasMatch(uri.authority)) {
    u = '$u:$nodePort';
  }
  return u;
}

/// Arregla las direcciones guardadas por versiones con el error de arriba.
String repairUrl(String url) {
  final m = RegExp(r'^(https?://.+/n/[0-9a-f]{32}):\d+$').firstMatch(url);
  return m == null ? url : m.group(1)!;
}

/// Puerto en el que escuchan los nodos familiares.
const nodePort = 47800;

/// Relevo compartido por todas las familias (Cloudflare Worker, carpeta
/// relevo/). Se puede cambiar a mano en «Dispositivos y servidores» del PC.
const defaultRelayUrl = 'https://familia-relevo.jesus-garay-f.workers.dev';

/// Dirección del relevo de una URL publicada por un nodo
/// (https://relevo…/n/<id>), o null si no pasa por un relevo.
String? relayBaseOf(String url) => RegExp(r'^(https?://[^/]+)/n/[0-9a-f]{32}$').firstMatch(url)?.group(1);

extension RelaySettings on SyncStore {
  Future<String?> relayUrl() async {
    final v = (await setting('relayUrl')) ?? defaultRelayUrl;
    return v.trim().isEmpty ? null : v.trim();
  }

  Future<void> setRelayUrl(String url) async {
    var u = url.trim();
    if (u.isNotEmpty && !u.startsWith('http')) u = 'https://$u';
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    await setSetting('relayUrl', u);
  }
}
