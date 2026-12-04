// Copias de seguridad en un formato abierto y comprobación de archivos.
//
// Una copia es un .zip normal que se puede abrir sin la app:
//   LEEME.txt         qué es cada cosa
//   familia.json      todos los datos (personas, publicaciones, álbumes…)
//   fotos/AAAA/...    los originales, sin recomprimir, por año y fecha
//   miniaturas/...    las vistas pequeñas
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../sync/sync_service.dart';
import '../sync/sync_store.dart';
import 'database.dart';
import 'file_store.dart';

const _format = 'familia-copia';

const _readme = '''
COPIA DE SEGURIDAD DE LA FAMILIA
================================

Este archivo contiene todos los recuerdos de la familia y se puede abrir
sin la aplicación:

- fotos/        Las fotos originales, tal como se subieron, ordenadas por
                año. El nombre empieza por la fecha del recuerdo.
- miniaturas/   Versiones pequeñas de las fotos.
- voces/        Las historias habladas, en audio (.m4a).
- familia.json  Todos los datos en texto: personas, publicaciones,
                comentarios, álbumes, planes, listas y cápsulas.

Para recuperarla en la app: «Restaurar desde una copia» al empezar.

IMPORTANTE: esta copia incluye la clave de la familia. Guárdala en un
sitio seguro, como guardarías una llave de casa.
''';

class BackupSummary {
  const BackupSummary({
    required this.path,
    required this.familyName,
    required this.createdAt,
    required this.persons,
    required this.photos,
  });
  final String path;
  final String familyName;
  final DateTime createdAt;

  /// (id, nombre) de las personas con ficha.
  final List<(String, String)> persons;
  final int photos;
}

class IntegrityReport {
  IntegrityReport();
  int ok = 0;

  /// Archivos cuyo contenido no coincide con su huella: se han estropeado.
  final damaged = <String>[];

  /// Originales que no están en este dispositivo (en un móvil es normal:
  /// están en los servidores).
  final missing = <String>[];
  final missingThumbs = <String>[];
}

class BackupService {
  BackupService(this.db, this.files, this.store, this.sync);

  final AppDatabase db;
  final FileStore files;
  final SyncStore store;
  final SyncService sync;

  // ------------------------------------------------------------ Exportar

  Future<File> export({void Function(String)? onProgress, Directory? outDir}) async {
    final family = await (db.select(db.families)).getSingle();
    final tables = await store.exportTables();
    final media = await db.select(db.mediaFiles).get();
    final names = <String, String>{}; // nombre interno -> ruta en el zip
    for (final m in media) {
      final d = m.memoryDate;
      final base = p.basename(m.originalPath);
      final ext = p.extension(base);
      names[base] = 'fotos/${d.year}/'
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}'
          '_${m.sha256.substring(0, 8)}$ext';
    }

    final dir = outDir ?? await getTemporaryDirectory();
    final stamp = DateTime.now().toIso8601String().substring(0, 10);
    final safeName = family.name.replaceAll(RegExp(r'[^A-Za-z0-9áéíóúñÁÉÍÓÚÑ ]'), '').trim();
    final out = File(p.join(dir.path, 'Familia $safeName $stamp.zip'));
    if (await out.exists()) await out.delete();

    final zip = ZipFileEncoder()..create(out.path);
    zip.addArchiveFile(ArchiveFile.string('LEEME.txt', _readme));
    zip.addArchiveFile(ArchiveFile.string(
      'familia.json',
      const JsonEncoder.withIndent('  ').convert({
        'formato': _format,
        'version': 1,
        'creada': DateTime.now().toIso8601String(),
        'familia': {'id': family.id, 'nombre': family.name},
        'clave': await store.setting('familyKey'),
        'fotos': names,
        'tablas': tables,
      }),
    ));
    var i = 0;
    for (final m in media) {
      i++;
      onProgress?.call('Fotos: $i de ${media.length}');
      final original = File(m.originalPath);
      // Ya están comprimidas: se guardan tal cual (nivel 0), más rápido.
      if (await original.exists()) await zip.addFile(original, names[p.basename(m.originalPath)], 0);
      final thumb = File(m.thumbPath);
      if (await thumb.exists()) await zip.addFile(thumb, 'miniaturas/${p.basename(m.thumbPath)}', 0);
    }
    // Historias habladas: voces/AAAA-MM-DD_<nombre>_<huella>.m4a
    final persons = {for (final p in await db.select(db.persons).get()) p.id: p.name};
    for (final st in await (db.select(db.voiceStories)..where((t) => t.deletedAt.isNull())).get()) {
      final f = File(st.audioPath);
      if (!await f.exists()) continue;
      final d = st.createdAt;
      final who = (persons[st.narratorPersonId] ?? 'voz').replaceAll(RegExp(r'[^A-Za-z0-9áéíóúñÁÉÍÓÚÑ]'), '');
      final zipName = 'voces/${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}'
          '_${who}_${st.sha256.substring(0, 8)}${p.extension(st.audioPath)}';
      names[p.basename(st.audioPath)] = zipName;
      await zip.addFile(f, zipName, 0);
    }
    final photoPaths = [
      for (final person in await db.select(db.persons).get()) person.photoPath,
      for (final chat in await db.select(db.chats).get()) chat.photoPath,
    ];
    for (final photo in photoPaths) {
      if (photo != null && await File(photo).exists()) {
        await zip.addFile(File(photo), 'miniaturas/${p.basename(photo)}', 0);
      }
    }
    await zip.close();
    return out;
  }

  // ------------------------------------------------------------ Restaurar

  Map<String, dynamic> _readJson(Archive archive) {
    final entry = archive.findFile('familia.json');
    if (entry == null) throw const FormatException('No es una copia de la familia (falta familia.json).');
    final json = jsonDecode(utf8.decode(entry.content)) as Map<String, dynamic>;
    if (json['formato'] != _format) throw const FormatException('No es una copia de la familia.');
    return json;
  }

  /// Lee una copia para enseñar qué contiene antes de restaurarla.
  Future<BackupSummary> inspect(String zipPath) async {
    final input = InputFileStream(zipPath);
    try {
      final json = _readJson(ZipDecoder().decodeStream(input));
      final tables = (json['tablas'] as Map).cast<String, dynamic>();
      final persons = [
        for (final r in (tables['persons'] as List).cast<Map>())
          if (r['deceased'] != 1 && r['deceased'] != true) (r['id'] as String, r['name'] as String),
      ];
      return BackupSummary(
        path: zipPath,
        familyName: (json['familia'] as Map)['nombre'] as String,
        createdAt: DateTime.parse(json['creada'] as String),
        persons: persons,
        photos: (json['fotos'] as Map).length,
      );
    } finally {
      await input.close();
    }
  }

  /// Restaura la copia en este dispositivo y entra como [personId].
  Future<void> restore(String zipPath, String personId, {void Function(String)? onProgress}) async {
    final input = InputFileStream(zipPath);
    try {
      final archive = ZipDecoder().decodeStream(input);
      final json = _readJson(archive);
      final byZipPath = {
        for (final e in (json['fotos'] as Map).cast<String, String>().entries) e.value: e.key,
      };
      final entries = archive.files.where((f) => f.isFile).toList();
      var i = 0;
      for (final f in entries) {
        i++;
        if (f.name.startsWith('fotos/') || f.name.startsWith('voces/')) {
          onProgress?.call('Fotos: $i de ${entries.length}');
          final name = byZipPath[f.name];
          if (name != null) await files.saveIncoming('originales', name, f.content);
        } else if (f.name.startsWith('miniaturas/')) {
          await files.saveIncoming('miniaturas', p.basename(f.name), f.content);
        }
      }
      onProgress?.call('Datos de la familia…');
      final tables = {
        for (final e in (json['tablas'] as Map).cast<String, dynamic>().entries)
          e.key: [for (final r in (e.value as List)) (r as Map).cast<String, Object?>()],
      };
      await store.restoreTables(tables);

      final familyId = (json['familia'] as Map)['id'] as String;
      final key = json['clave'] as String?;
      await store.setSetting('familyId', familyId);
      if (key != null) await store.setSetting('familyKey', key);
      await store.setSetting('joinPersonId', personId);
    } finally {
      await input.close();
    }
  }

  // ------------------------------------------------------------ Comprobar

  /// Comprueba que cada foto está entera, comparando su contenido con su
  /// huella (SHA-256), y que existen sus miniaturas.
  Future<IntegrityReport> check({void Function(String)? onProgress}) async {
    final report = IntegrityReport();
    final media = await (db.select(db.mediaFiles)..where((t) => t.deletedAt.isNull())).get();
    var i = 0;
    for (final m in media) {
      i++;
      onProgress?.call('Comprobando $i de ${media.length}');
      final f = File(m.originalPath);
      if (!await f.exists()) {
        report.missing.add(p.basename(m.originalPath));
      } else if (sha256.convert(await f.readAsBytes()).toString() != m.sha256) {
        report.damaged.add(p.basename(m.originalPath));
      } else {
        report.ok++;
      }
      if (!await File(m.thumbPath).exists()) report.missingThumbs.add(p.basename(m.thumbPath));
    }
    return report;
  }

  /// Sustituye los archivos estropeados y trae los que faltan desde los
  /// servidores. Devuelve cuántos se han recuperado.
  Future<int> repair(IntegrityReport r, {required bool includeMissingOriginals}) async {
    var fixed = 0;
    for (final name in r.damaged) {
      final f = await files.local('originales', name);
      if (await f.exists()) await f.rename('${f.path}.estropeado');
      if (await sync.fetchFile('originales', name)) fixed++;
    }
    if (includeMissingOriginals) {
      for (final name in r.missing) {
        if (await sync.fetchFile('originales', name)) fixed++;
      }
    }
    for (final name in r.missingThumbs) {
      if (await sync.fetchFile('miniaturas', name)) fixed++;
    }
    return fixed;
  }
}
