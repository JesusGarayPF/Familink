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
}
