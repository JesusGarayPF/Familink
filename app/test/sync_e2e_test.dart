// Sincronización de verdad entre dos dispositivos: un PC (nodo, con su
// servidor en un puerto de la máquina) y un móvil que se une con una
// invitación. Comprueba la unión, los mensajes en las dos direcciones, las
// fotos en segundo plano y la espera por datos móviles.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/sync/invite.dart';
import 'package:red_familiar/sync/node_server.dart';
import 'package:red_familiar/sync/sync_service.dart';
import 'package:red_familiar/sync/sync_store.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

class _Device {
  _Device(Directory root, {required bool node})
      : db = AppDatabase(NativeDatabase.memory()),
        files = FileStore(p.join(root.path, 'archivo')) {
    store = SyncStore(db, files);
    repo = AppRepository(db, files, store);
    sync = SyncService(store, files, isNode: node);
  }
  final AppDatabase db;
  final FileStore files;
  late final SyncStore store;
  late final AppRepository repo;
  late final SyncService sync;

  /// Una foto publicada: original y miniatura en el disco, y su fila.
  Future<String> addPhoto(Session s, String text) async {
    final bytes = utf8.encode(text);
    final hash = sha256.convert(bytes).toString();
    final original = await files.local('originales', '$hash.jpg');
    await original.writeAsBytes(bytes);
    final thumb = await files.local('miniaturas', '$hash.jpg');
    await thumb.writeAsBytes(utf8.encode('mini $text'));
    await db.into(db.mediaFiles).insert(MediaFilesCompanion.insert(
          id: 'm-$hash',
          familyId: s.family.id,
          authorMembershipId: s.membership.id,
          sha256: hash,
          mimeType: 'image/jpeg',
          sizeBytes: bytes.length,
          memoryDate: DateTime(2020),
          createdAt: DateTime.now(),
          originalPath: original.path,
          thumbPath: thumb.path,
        ));
    return hash;
  }

  Future<List<String>> messages() async =>
      [for (final r in await db.customSelect('SELECT body FROM chat_messages ORDER BY body').get()) r.read('body')];
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('familia_e2e'));
  tearDown(() async {
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  test('un móvil se une al PC, entra antes de las fotos y se sincronizan mensajes y fotos', () async {
    // --- El PC de la familia, con 6 fotos y su servidor.
    final pc = _Device(Directory(p.join(tmp.path, 'pc')), node: true);
    await pc.repo.createFamily(familyName: 'Robles Prieto', personName: 'Daniel');
    final s = (await pc.repo.watchSession().first)!;
    final hashes = [for (var i = 0; i < 6; i++) await pc.addPhoto(s, 'foto $i')];
    final server = await shelf_io.serve(NodeServer(pc.sync).handle, InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final url = 'http://127.0.0.1:${server.port}';

    // --- El móvil se une como la misma persona («otro dispositivo mío»).
    final code = await pc.repo.inviteCode(s, s.person.id, [url]);
    final phone = _Device(Directory(p.join(tmp.path, 'movil')), node: false);
    await phone.repo.startJoin(Invite.tryParse('https://relevo.example/unirse#$code')!);
    var entered = false;
    // Con datos móviles y sin permiso: las fotos esperan.
    phone.sync.mayDownload = (count) async => false;
    phone.sync.afterReceive = () async => entered = await phone.repo.finishJoinIfReady() || entered;

    await phone.sync.syncNow();
    expect(phone.sync.status.value.lastError, isNull);
    expect(entered, isTrue, reason: 'entra en cuanto llegan los datos');
    final ps = (await phone.repo.watchSession().first)!;
    expect(ps.person.id, s.person.id);
    final media = await phone.db.select(phone.db.mediaFiles).get();
    expect(media, hasLength(6));

    // --- Las fotos, aparte. Con datos móviles y sin permiso, esperan.
    final thumb0 = await phone.files.local('miniaturas', '${hashes[0]}.jpg');
    await phone.sync.syncFiles();
    expect(phone.sync.filesStatus.value.waitingForWifi, isTrue);
    expect(phone.sync.filesStatus.value.pending, 6);
    expect(await thumb0.exists(), isFalse);

    // «Bajarlas ahora»: bajan las miniaturas (los originales no, es un móvil).
    phone.sync.mobileDataAllowed = true;
    await phone.sync.syncFiles();
    expect(phone.sync.filesStatus.value.pending, 0);
    for (final h in hashes) {
      expect(await (await phone.files.local('miniaturas', '$h.jpg')).readAsString(), startsWith('mini foto'));
      expect(await (await phone.files.local('originales', '$h.jpg')).exists(), isFalse);
    }

    // --- Un mensaje del móvil llega al PC, y la respuesta vuelve.
    await pc.repo.watchChats(s).first;
    final chat = (await phone.repo.watchChats(ps).first).first.chat;
    await phone.repo.sendMessage(ps, chat.id, 'Hola desde el móvil');
    await phone.sync.syncNow();
    expect(await pc.messages(), contains('Hola desde el móvil'));

    await pc.repo.sendMessage(s, chat.id, 'Hola desde el PC');
    await pc.store.flush();
    await phone.sync.syncNow();
    expect(await phone.messages(), contains('Hola desde el PC'));

    // Otro mensaje: ya se sabe qué tiene el PC, así que va en la misma
    // petición en la que se pregunta por lo nuevo.
    await phone.repo.sendMessage(ps, chat.id, 'Y otro más');
    await phone.sync.syncNow();
    expect(await pc.messages(), contains('Y otro más'));

    // --- Una foto hecha en el móvil: su original sube al PC.
    final mine = await phone.addPhoto(ps, 'foto del móvil');
    await phone.sync.syncNow();
    await phone.sync.syncFiles();
    final up = await pc.files.local('originales', '$mine.jpg');
    expect(await up.readAsString(), 'foto del móvil');

    // --- Una nota de voz del móvil: el mensaje y su audio llegan al PC.
    final rec = File(p.join(tmp.path, 'grabacion.m4a'));
    await rec.writeAsBytes(utf8.encode('esto hace de audio'));
    await phone.repo.sendVoiceMessage(ps, chat.id, recordedPath: rec.path, seconds: 4);
    await phone.sync.syncNow();
    await phone.sync.syncFiles();
    final voice = (await pc.repo.watchChat(s, chat.id).first)!.lines.last;
    expect(voice.isVoice, isTrue);
    expect(voice.message.audioSeconds, 4);
    expect(await File(voice.message.audioPath!).readAsString(), 'esto hace de audio');

    // --- Reacciones: el PC reacciona y el móvil lo ve; otra igual la quita.
    await pc.repo.reactToMessage(s, voice.message.id, '❤️');
    await pc.store.flush();
    await phone.sync.syncNow();
    var seen = (await phone.repo.watchChat(ps, chat.id).first)!.lines.last;
    expect([for (final r in seen.reactions) r.kind], ['❤️']);
    expect(seen.reactions.single.mine, isTrue, reason: 'es la misma persona en sus dos dispositivos');
    await phone.repo.reactToMessage(ps, voice.message.id, '😂');
    seen = (await phone.repo.watchChat(ps, chat.id).first)!.lines.last;
    expect([for (final r in seen.reactions) r.kind], ['😂'], reason: 'otra reacción cambia la anterior');
    await phone.repo.reactToMessage(ps, voice.message.id, '😂');
    seen = (await phone.repo.watchChat(ps, chat.id).first)!.lines.last;
    expect(seen.reactions, isEmpty, reason: 'la misma otra vez la quita');

    // --- Al abrir un chat largo solo se cargan los últimos mensajes, y la
    // respuesta a uno antiguo se sigue viendo.
    final first = (await phone.repo.watchChat(ps, chat.id).first)!.lines.first;
    await phone.repo.sendMessage(ps, chat.id, 'Respuesta', replyToId: first.message.id);
    final window = (await phone.repo.watchChat(ps, chat.id, limit: 2).first)!.lines;
    expect(window, hasLength(2));
    expect(window.last.replyTo?.message.id, first.message.id);

    // --- El PC espera y contesta en cuanto hay algo nuevo.
    final waiting = pc.sync.answerWait({'have': await phone.store.vector()}, max: const Duration(seconds: 5));
    await pc.repo.sendMessage(s, chat.id, 'Al momento');
    final started = DateTime.now();
    expect((await waiting)['changed'], isTrue);
    expect(DateTime.now().difference(started), lessThan(const Duration(seconds: 3)));

    await phone.sync.dispose();
    await pc.sync.dispose();
  });

  test('cambios que faltan: solo los nuevos de cada origen, en orden', () async {
    final d = _Device(Directory(p.join(tmp.path, 'd')), node: false);
    await d.repo.createFamily(familyName: 'Robles', personName: 'Daniel');
    await d.store.flush();
    final all = await d.store.changesSince({});
    expect(all, isNotEmpty);
    final v = await d.store.vector();
    expect(await d.store.changesSince(v), isEmpty);
    final origin = v.keys.single;
    final some = await d.store.changesSince({origin: v[origin]! - 2});
    expect([for (final c in some) c.seq], [v[origin]! - 1, v[origin]!]);
    expect((await d.store.changesSince({}, limit: 3)).length, 3);
  });
}
