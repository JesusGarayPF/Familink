import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/data/backup.dart';
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/sync/sync_service.dart';
import 'package:red_familiar/sync/sync_store.dart';

/// Un dispositivo de prueba: base de datos en memoria y carpeta propia.
class _Device {
  _Device(Directory root)
      : db = AppDatabase(NativeDatabase.memory()),
        files = FileStore(p.join(root.path, 'archivo')) {
    store = SyncStore(db, files);
    repo = AppRepository(db, files, store);
    backup = BackupService(db, files, store, SyncService(store, files, isNode: false));
  }
  final AppDatabase db;
  final FileStore files;
  late final SyncStore store;
  late final AppRepository repo;
  late final BackupService backup;
}

void main() {
  // Cada prueba crea varias bases de datos a propósito (una por dispositivo).
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('familia_test'));
  tearDown(() async {
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  test('una copia exportada se restaura entera en otro dispositivo', () async {
    // --- Dispositivo A: familia con una foto publicada.
    final a = _Device(Directory(p.join(tmp.path, 'a')));
    await a.repo.createFamily(familyName: 'Robles Prieto', personName: 'Daniel');
    final s = (await a.repo.watchSession().first)!;

    final bytes = utf8.encode('esto hace de foto original');
    final hash = sha256.convert(bytes).toString();
    final original = await a.files.local('originales', '$hash.jpg');
    await original.writeAsBytes(bytes);
    final thumb = await a.files.local('miniaturas', '$hash.jpg');
    await thumb.writeAsBytes([1, 2, 3]);
    final media = await a.db.into(a.db.mediaFiles).insertReturning(MediaFilesCompanion.insert(
          id: 'm1',
          familyId: s.family.id,
          authorMembershipId: s.membership.id,
          sha256: hash,
          mimeType: 'image/jpeg',
          sizeBytes: bytes.length,
          memoryDate: DateTime(2012, 7, 15),
          createdAt: DateTime.now(),
          originalPath: original.path,
          thumbPath: thumb.path,
        ));
    await a.repo.createPost(s, body: 'Verano en la playa', memoryDate: DateTime(2012, 7, 15), media: [media], taggedPersonIds: {});

    final zip = await a.backup.export(outDir: tmp);
    expect(await zip.exists(), isTrue);

    // --- Dispositivo B: vacío. Lee la copia, elige persona y restaura.
    final b = _Device(Directory(p.join(tmp.path, 'b')));
    final summary = await b.backup.inspect(zip.path);
    expect(summary.familyName, 'Robles Prieto');
    expect(summary.photos, 1);
    expect(summary.persons.single.$2, 'Daniel');

    await b.backup.restore(zip.path, summary.persons.single.$1);
    expect(await b.repo.finishJoinIfReady(), isTrue);
    final sb = (await b.repo.watchSession().first)!;
    expect(sb.family.name, 'Robles Prieto');
    expect(sb.person.name, 'Daniel');

    final feed = await b.repo.watchFeed(sb.family.id, sb.membership.id).first;
    expect(feed.single.post.body, 'Verano en la playa');
    final restored = feed.single.media.single;
    // El original llega intacto y con la ruta de este dispositivo.
    expect(restored.originalPath, startsWith(p.join(tmp.path, 'b')));
    expect(sha256.convert(await File(restored.originalPath).readAsBytes()).toString(), hash);
    // La clave de la familia viaja en la copia.
    expect(await b.store.setting('familyKey'), await a.store.setting('familyKey'));

    // La comprobación de integridad da todo bien… y detecta un archivo estropeado.
    expect((await b.backup.check()).ok, 1);
    await File(restored.originalPath).writeAsString('estropeado');
    expect((await b.backup.check()).damaged, hasLength(1));

    await a.db.close();
    await b.db.close();
  });

  test('dos dispositivos se sincronizan en los dos sentidos', () async {
    final a = _Device(Directory(p.join(tmp.path, 'a')));
    final b = _Device(Directory(p.join(tmp.path, 'b')));
    await a.repo.createFamily(familyName: 'Robles Prieto', personName: 'Daniel');
    final sa = (await a.repo.watchSession().first)!;
    await a.repo.createPost(sa, body: 'Hola desde A', memoryDate: DateTime.now(), media: [], taggedPersonIds: {});

    // A -> B (lo que haría el servidor del nodo).
    Future<void> send(_Device from, _Device to) async {
      await from.store.flush();
      await to.store.apply(await from.store.changesSince(await to.store.vector()));
    }

    await send(a, b);
    await b.store.setSetting('familyId', sa.family.id);
    await b.store.setSetting('joinPersonId', sa.person.id);
    expect(await b.repo.finishJoinIfReady(), isTrue);
    final sb = (await b.repo.watchSession().first)!;
    final postB = (await b.repo.watchFeed(sb.family.id, sb.membership.id).first).single;
    expect(postB.post.body, 'Hola desde A');

    // B comenta y da «me gusta»; vuelve a A.
    await b.repo.addComment(sb, postB.post.id, 'Hola desde B');
    await b.repo.like(postB.post.id, sb.membership.id);
    await send(b, a);
    final postA = (await a.repo.watchFeed(sa.family.id, sa.membership.id).first).single;
    expect(postA.comments, 1);
    expect(postA.reactions, 1);

    // Mismo dato cambiado en los dos: gana el cambio más reciente.
    await a.repo.renameFamily(sa, 'Nombre de A');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await b.repo.renameFamily(sb, 'Nombre de B');
    await send(a, b);
    await send(b, a);
    expect((await a.repo.watchSession().first)!.family.name, 'Nombre de B');
    expect((await b.repo.watchSession().first)!.family.name, 'Nombre de B');

    // Volver a enviar lo mismo no cambia nada.
    await a.store.flush();
    expect(await b.store.apply(await a.store.changesSince({})), 0);

    await a.db.close();
    await b.db.close();
  });
}
