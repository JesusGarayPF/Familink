import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/data/backup.dart';
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/gedcom.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/data/santa_draw.dart';
import 'package:red_familiar/notify/planner.dart';
import 'package:red_familiar/sync/invite.dart';
import 'package:red_familiar/sync/sync_service.dart';
import 'package:red_familiar/sync/sync_store.dart';

/// Familia de prueba en memoria.
class Fam {
  Fam._(this.db, this.repo, this.s, this.tmp);
  final AppDatabase db;
  final AppRepository repo;
  final Session s;
  final Directory tmp;

  static Future<Fam> create() async {
    final tmp = await Directory.systemTemp.createTemp('familia');
    final db = AppDatabase(NativeDatabase.memory());
    final files = FileStore(p.join(tmp.path, 'archivo'));
    final repo = AppRepository(db, files, SyncStore(db, files));
    await repo.createFamily(familyName: 'Robles', personName: 'Daniel');
    return Fam._(db, repo, (await repo.watchSession().first)!, tmp);
  }

  Future<String> addPerson(String name) async {
    await repo.addPerson(s, name: name);
    return (await repo.watchPersons(s.family.id).first).firstWhere((pv) => pv.person.name == name).person.id;
  }

  Future<String> membershipOf(String personId) async =>
      (await repo.watchPersons(s.family.id).first).firstWhere((pv) => pv.person.id == personId).membership.id;

  Future<void> close() async {
    await db.close();
    await tmp.delete(recursive: true);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('reacciones: juego de la familia, elegir, cambiar y quitar', () async {
    final f = await Fam.create();
    final kinds = await f.repo.watchReactionKinds(f.s.family.id).first;
    expect(kinds.map((k) => k.emoji).take(2), ['❤️', '😂']);
    // Los ids de serie son fijos: otro dispositivo crea exactamente los mismos.
    expect(kinds.first.id, '${f.s.family.id}-reaccion-0');

    await f.repo.createPost(f.s, body: 'Hola', memoryDate: DateTime.now(), media: [], taggedPersonIds: {});
    Future<PostView> load() async => (await f.repo.watchFeed(f.s.family.id, f.s.membership.id).first).single;
    final id = (await load()).post.id;

    await f.repo.react(id, f.s.membership.id, '😂');
    expect((await load()).myReaction, '😂');
    await f.repo.react(id, f.s.membership.id, '❤️'); // cambiar
    expect((await load()).reactionCounts, {'❤️': 1});
    await f.repo.react(id, f.s.membership.id, '❤️'); // repetir = quitar
    expect((await load()).myReaction, isNull);

    final ana = await f.membershipOf(await f.addPerson('Ana'));
    await f.repo.react(id, ana, '👏');
    await f.repo.like(id, f.s.membership.id);
    expect((await load()).reactionCounts, {'👏': 1, '❤️': 1});
    final who = await f.repo.reactionsOf(id);
    expect(who.map((w) => '${w.$1.name}:${w.$2}').toSet(), {'Ana:👏', 'Daniel:❤️'});

    // Personalizar: añadir y quitar del juego de la familia.
    await f.repo.saveReactionKind(f.s, emoji: '🥘', label: 'Como la de la abuela');
    await f.repo.deleteReactionKind(f.s, kinds.last.id);
    final after = await f.repo.watchReactionKinds(f.s.family.id).first;
    expect(after.map((k) => k.emoji), contains('🥘'));
    expect(after.map((k) => k.emoji), isNot(contains(kinds.last.emoji)));
    await f.close();
  });

  test('guardar dos veces lo mismo antes de sincronizar no falla', () async {
    final f = await Fam.create();
    await f.repo.createEvent(f.s, title: 'Cena', startsAt: DateTime.now().add(const Duration(days: 2)), allDay: false);
    final e = (await f.repo.watchCalendar(f.s.family.id).first).firstWhere((c) => c.event != null).event!;
    // Responder, cambiar de opinión y volver a cambiar, sin sincronizar entre medias.
    await f.repo.setAttendance(e.id, f.s.person.id, 'yes');
    await f.repo.setAttendance(e.id, f.s.person.id, 'no');
    await f.repo.setAttendance(e.id, f.s.person.id, 'maybe');
    expect((await f.repo.watchEvent(e.id).first)!.responses[f.s.person.id], 'maybe');
    await f.close();
  });

  test('pregunta de la semana: una por semana, respuestas y propuestas', () async {
    final f = await Fam.create();
    final q1 = (await f.repo.watchCurrentQuestion(f.s).first)!;
    final q2 = (await f.repo.watchCurrentQuestion(f.s).first)!;
    // Abrirla dos veces (o desde dos dispositivos) no crea dos preguntas.
    expect(q2.question.id, q1.question.id);
    expect(q1.question.id, contains('-semana-'));
    expect(questionBank, contains(q1.question.body));
    expect(AppRepository.weekStartOf(DateTime(2026, 12, 6)), DateTime(2026, 11, 30)); // domingo -> lunes

    await f.repo.answerQuestion(f.s, q1.question.id, 'Las croquetas');
    final answered = (await f.repo.watchQuestion(f.s, q1.question.id).first)!;
    expect(answered.answeredByMe, isTrue);
    expect(answered.answers.single.$1.body, 'Las croquetas');

    await f.repo.proposeQuestion(f.s, '¿Cuál es tu recuerdo del pueblo?');
    expect(await f.repo.watchProposalCount(f.s.family.id).first, 1);
    expect(await f.repo.watchPastQuestions(f.s).first, isEmpty);
    await f.close();
  });

  test('sorteo: nadie se toca a sí mismo y se respetan las parejas', () {
    final people = ['a', 'b', 'c', 'd', 'e'];
    for (var i = 0; i < 200; i++) {
      final r = drawSecretSanta(people, exclusions: {('a', 'b'), ('c', 'd')})!;
      expect(r.keys.toSet(), people.toSet());
      expect(r.values.toSet(), people.toSet(), reason: 'a cada uno le regala alguien');
      for (final e in r.entries) {
        expect(e.key, isNot(e.value));
      }
      expect(r['a'], isNot('b'));
      expect(r['b'], isNot('a'));
      expect(r['c'], isNot('d'));
      expect(r['d'], isNot('c'));
    }
    // Imposible: dos personas que no pueden tocarse entre sí.
    expect(drawSecretSanta(['a', 'b'], exclusions: {('a', 'b')}), isNull);
    expect(drawSecretSanta(['a']), isNull);
  });

  test('amigo invisible completo: participantes, sorteo y a quién me toca', () async {
    final f = await Fam.create();
    final ana = await f.addPerson('Ana');
    final luis = await f.addPerson('Luis');
    final id = await f.repo.createSanta(f.s, title: 'Navidad', budget: '20 €');
    for (final pid in [f.s.person.id, ana, luis]) {
      await f.repo.setSantaParticipant(id, pid, true);
    }
    expect(await f.repo.runSantaDraw(f.s, id), isTrue);
    final v = (await f.repo.watchSanta(f.s, id).first)!;
    expect(v.drawn, isTrue);
    final mine = v.receiverOf(f.s.person.id)!;
    expect(mine.id, isNot(f.s.person.id));
    expect([ana, luis], contains(mine.id));
    // Con 3 personas todo reparto es un círculo de tres: Ana y Luis siempre
    // quedan juntos, así que excluirlos lo hace imposible…
    await f.repo.addSantaExclusion(id, ana, luis);
    expect(await f.repo.runSantaDraw(f.s, id), isFalse);
    // …y con una cuarta persona vuelve a ser posible, respetando la exclusión.
    final eva = await f.addPerson('Eva');
    await f.repo.setSantaParticipant(id, eva, true);
    expect(await f.repo.runSantaDraw(f.s, id), isTrue);
    final v2 = (await f.repo.watchSanta(f.s, id).first)!;
    expect(v2.assignments[ana], isNot(luis));
    expect(v2.assignments[luis], isNot(ana));
    await f.close();
  });

  test('historias habladas: se guardan por huella, se listan y van en la copia', () async {
    final f = await Fam.create();
    final abuela = await f.addPerson('Abuela Carmen');
    final rec = File(p.join(f.tmp.path, 'grabacion.m4a'));
    await rec.writeAsBytes(List.generate(4000, (i) => i % 251));
    await f.repo.saveStory(f.s, narratorId: abuela, prompt: '¿Cómo os conocisteis?', recordedPath: rec.path, durationSeconds: 95);

    expect(await rec.exists(), isFalse, reason: 'la grabación temporal se mueve al archivo');
    final stories = await f.repo.watchStories(f.s.family.id, narratorId: abuela).first;
    final st = stories.single.story;
    expect(stories.single.narrator.name, 'Abuela Carmen');
    expect(p.basenameWithoutExtension(st.audioPath), st.sha256);
    expect(await File(st.audioPath).exists(), isTrue);

    final files = FileStore(p.join(f.tmp.path, 'archivo'));
    final store = SyncStore(f.db, files);
    final backup = BackupService(f.db, files, store, SyncService(store, files, isNode: false));
    final zip = await backup.export(outDir: f.tmp);
    final summary = await backup.inspect(zip.path);
    expect(summary.persons.map((x) => x.$2), contains('Abuela Carmen'));
    final referenced = await store.referencedFiles(originals: false);
    expect(referenced.map((r) => r.name), contains(p.basename(st.audioPath)),
        reason: 'los audios se descargan también en los móviles');
    await f.close();
  });

  const sampleGed = """
0 HEAD
1 CHAR UTF-8
0 @I1@ INDI
1 NAME Antonio /Robles Pérez/
1 BIRT
2 DATE 12 MAR 1932
1 DEAT
2 DATE 1999
0 @I2@ INDI
1 NAME María /López/
1 BIRT
2 DATE ABT 1935
0 @I3@ INDI
1 NAME Daniel //
0 @F1@ FAM
1 HUSB @I1@
1 WIFE @I2@
1 CHIL @I3@
0 TRLR
""";

  test('GEDCOM: nombres, fechas completas y fallecidos', () {
    final g = parseGedcom(sampleGed);
    expect(g.individuals['@I1@']!.name, 'Antonio Robles Pérez');
    expect(g.individuals['@I1@']!.birth, DateTime(1932, 3, 12));
    expect(g.individuals['@I1@']!.deceased, isTrue);
    expect(g.individuals['@I2@']!.birth, isNull, reason: 'una fecha aproximada no inventa cumpleaños');
    expect(g.families.single.children, ['@I3@']);
  });

  test('árbol: importar GEDCOM reutiliza a quien ya está y oculta a los antepasados', () async {
    final f = await Fam.create(); // crea a «Daniel»
    final r = await f.repo.importGedcom(f.s, sampleGed);
    expect(r.created, 2);
    expect(r.reused, 1, reason: '«Daniel» ya estaba en la familia');

    final tree = await f.repo.watchTree(f.s.family.id).first;
    final parents = tree.parentsOf(f.s.person.id).map((p) => p.name).toSet();
    expect(parents, {'Antonio Robles Pérez', 'María López'});
    final antonio = tree.persons.values.firstWhere((p) => p.name.startsWith('Antonio'));
    expect(tree.partnersOf(antonio.id).single.name, 'María López');
    expect(tree.childrenOf(antonio.id).single.id, f.s.person.id);

    // Los importados solo están en el árbol: no salen en la familia de la app…
    final family = await f.repo.watchPersons(f.s.family.id).first;
    expect(family.map((pv) => pv.person.name), ['Daniel']);
    // …hasta que un admin lo decida.
    await f.repo.setTreeOnly(antonio.id, false);
    expect((await f.repo.watchPersons(f.s.family.id).first).length, 2);

    // Importar dos veces no duplica personas ni parentescos.
    final again = await f.repo.importGedcom(f.s, sampleGed);
    expect(again.created, 0);
    final tree2 = await f.repo.watchTree(f.s.family.id).first;
    expect(tree2.relationships.length, tree.relationships.length);
    await f.close();
  });
  test('listas y amigo invisible dentro de un plan', () async {
    final f = await Fam.create();
    final when = DateTime(2026, 12, 24, 21);
    await f.repo.createEvent(f.s, title: 'Nochebuena', startsAt: when, allDay: false);
    final e = (await f.repo.watchCalendar(f.s.family.id).first).firstWhere((c) => c.event != null).event!;

    await f.repo.createList(f.s, 'Qué lleva cada uno', eventId: e.id);
    await f.repo.createList(f.s, 'La compra de siempre');
    final lists = await f.repo.watchLists(f.s.family.id).first;
    expect(lists.where((l) => l.list.eventId == e.id).map((l) => l.list.title), ['Qué lleva cada uno']);
    expect(lists.where((l) => l.list.eventId == null).map((l) => l.list.title), ['La compra de siempre']);

    await f.repo.createSanta(f.s, title: 'Amigo invisible', exchangeDate: when, eventId: e.id);
    final santa = (await f.repo.watchSantas(f.s).first).single.draw;
    expect(santa.eventId, e.id);
    expect(santa.exchangeDate, when);
    await f.close();
  });

  test('guardadas: solo mías, en orden y sin las borradas', () async {
    final f = await Fam.create();
    for (final b in ['Primera', 'Segunda']) {
      await f.repo.createPost(f.s, body: b, memoryDate: DateTime.now(), media: [], taggedPersonIds: {});
    }
    final posts = await f.repo.watchFeed(f.s.family.id, f.s.membership.id).first;
    final first = posts.firstWhere((p) => p.post.body == 'Primera').post.id;
    final second = posts.firstWhere((p) => p.post.body == 'Segunda').post.id;
    await f.repo.setSaved(f.s.person.id, first, true);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await f.repo.setSaved(f.s.person.id, second, true);
    expect(await f.repo.watchSavedIds(f.s.person.id).first, {first, second});
    expect((await f.repo.watchSavedPosts(f.s).first).map((v) => v.post.body), ['Segunda', 'Primera']);
    // De otra persona no se ve nada.
    final maria = await f.addPerson('María');
    expect(await f.repo.watchSavedIds(maria).first, isEmpty);

    await f.repo.setSaved(f.s.person.id, first, false);
    await f.repo.deletePost(f.s, second);
    expect(await f.repo.watchSavedPosts(f.s).first, isEmpty);
    await f.close();
  });

  test('destacados: quitar en este dispositivo y deshacer', () async {
    final f = await Fam.create();
    await f.repo.createEvent(f.s,
        title: 'Comida', startsAt: DateTime.now().add(const Duration(days: 3)), allDay: false);
    final home = await f.repo.watchHome(f.s).first;
    final e = home.upcoming.firstWhere((c) => c.event != null).event!;
    expect(home.myResponses, isEmpty, reason: 'aún no he contestado');

    await f.repo.dismissHighlight('plan:${e.id}');
    expect(await f.repo.watchDismissedHighlights().first, {'plan:${e.id}'});
    await f.repo.restoreHighlight('plan:${e.id}');
    expect(await f.repo.watchDismissedHighlights().first, isEmpty);

    await f.repo.setAttendance(e.id, f.s.person.id, 'yes');
    expect((await f.repo.watchHome(f.s).first).myResponses, {e.id: 'yes'});
    await f.close();
  });

  test('fecha con precisión: solo el año, sin fecha y «un día como hoy»', () async {
    final f = await Fam.create();
    final now = DateTime.now();
    await f.repo.createPost(f.s,
        body: 'Boda de los abuelos',
        memoryDate: DateTime(1995, 1, 1),
        datePrecision: 'year',
        media: [],
        taggedPersonIds: {});
    final post = (await f.repo.watchFeed(f.s.family.id, f.s.membership.id).first).single.post;
    expect(post.datePrecision, 'year');
    expect(post.memoryDate, DateTime(1995, 1, 1));

    // Una foto de hoy de hace años sale en «un día como hoy» solo si se sabe el día.
    final db = f.db;
    Future<String> media(String hash, String? precision) async {
      final m = await db.into(db.mediaFiles).insertReturning(MediaFilesCompanion.insert(
            id: hash,
            familyId: f.s.family.id,
            authorMembershipId: f.s.membership.id,
            sha256: hash,
            mimeType: 'image/jpeg',
            sizeBytes: 1,
            memoryDate: DateTime(now.year - 10, now.month, now.day),
            createdAt: now,
            originalPath: 'x',
            thumbPath: 'x',
          ));
      if (precision != null) await f.repo.setMediaMemoryDate(m.id, m.memoryDate, precision: precision);
      return m.id;
    }

    final exact = await media('a', null);
    await media('b', 'unknown');
    expect((await f.repo.watchOnThisDay(f.s.family.id).first).map((m) => m.id), [exact]);
    await f.close();
  });

  test('planes: invitados, cancelar y avisos solo a los invitados', () async {
    final f = await Fam.create();
    final maria = await f.addPerson('María');
    final pepe = await f.addPerson('Pepe');
    final when = DateTime.now().add(const Duration(days: 2));
    await f.repo.createEvent(f.s, title: 'Cine', startsAt: when, allDay: false, invitees: {f.s.person.id, maria});
    var e = (await f.repo.watchCalendar(f.s.family.id).first).firstWhere((c) => c.event != null).event!;
    expect(inviteesOf(e), {f.s.person.id, maria});
    expect(isInvited(e, maria), isTrue);
    expect(isInvited(e, pepe), isFalse);

    // A quien no está invitado no le llegan recordatorios.
    List<String> titlesFor(String personId, List<CalendarItem> cal) => planNotices(
          now: DateTime.now(),
          calendar: cal,
          capsules: [],
          answeredEventIds: {},
          myPersonId: personId,
        ).map((n) => n.title).toList();
    var cal = await f.repo.watchCalendar(f.s.family.id).first;
    expect(titlesFor(maria, cal).where((t) => t.contains('Cine')), isNotEmpty);
    expect(titlesFor(pepe, cal).where((t) => t.contains('Cine')), isEmpty);

    // Cancelado: sigue en el calendario, pero sin recordatorios.
    await f.repo.setEventCancelled(f.s, e.id, true);
    cal = await f.repo.watchCalendar(f.s.family.id).first;
    e = cal.firstWhere((c) => c.event != null).event!;
    expect(e.cancelledAt, isNotNull);
    expect(titlesFor(maria, cal).where((t) => t.contains('Cine')), isEmpty);
    await f.repo.setEventCancelled(f.s, e.id, false);
    cal = await f.repo.watchCalendar(f.s.family.id).first;
    expect(cal.firstWhere((c) => c.event != null).event!.cancelledAt, isNull);

    // A toda la familia otra vez.
    await f.repo.updateEvent(f.s, e.id, title: 'Cine', startsAt: when, allDay: false);
    cal = await f.repo.watchCalendar(f.s.family.id).first;
    expect(inviteesOf(cal.firstWhere((c) => c.event != null).event!), isNull);
    await f.close();
  });

  test('enlace general: elegir ficha del árbol y aviso a los admins', () async {
    final f = await Fam.create();
    final rosa = await f.repo.addTreePerson(f.s, name: 'Rosa');
    final code = await f.repo.generalInviteCode(f.s, []);
    final invite = Invite.tryParse(code)!;
    expect(invite.isGeneral, isTrue);
    expect(invite.expired, isFalse);
    expect(invite.expiresAt!.difference(DateTime.now()).inDays, 6);

    // Otro móvil que ya ha recibido los datos de la familia (se copia la base).
    final tmp = await Directory.systemTemp.createTemp('otro');
    final file = File(p.join(tmp.path, 'otro.db'));
    await f.db.customStatement("VACUUM INTO '${file.path.replaceAll("'", "''")}'");
    final db2 = AppDatabase(NativeDatabase(file));
    final files2 = FileStore(p.join(tmp.path, 'archivo'));
    final repo2 = AppRepository(db2, files2, SyncStore(db2, files2));
    await db2.customStatement("DELETE FROM settings WHERE name IN ('membershipId', 'familyId', 'familyKey')");
    await repo2.startJoin(invite);
    expect(await repo2.watchPendingJoin().first, 'Robles');
    final candidates = await repo2.watchJoinCandidates().first;
    expect(candidates!.map((p) => p.name), ['Rosa'], reason: 'Daniel ya tiene cuenta');

    await repo2.joinAs(rosa);
    final s2 = (await repo2.watchSession().first)!;
    expect(s2.person.id, rosa);
    expect(s2.person.treeOnly, isFalse);
    expect(await repo2.watchPendingJoin().first, isNull);

    // Lo que hizo el otro móvil llega al admin: «Rosa ha entrado…».
    final audit = await db2.select(db2.auditEntries).get();
    for (final a in audit) {
      await f.db.into(f.db.auditEntries).insertOnConflictUpdate(a);
    }
    final news = await f.repo.loadActivity(f.s, DateTime.now().subtract(const Duration(hours: 1)));
    expect(news.where((a) => a.kind == ActivityKind.joined).single.who.name, 'Rosa');
    await db2.close();
    await tmp.delete(recursive: true);
    await f.close();
  });
}
