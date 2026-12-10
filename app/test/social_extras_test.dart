import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/mentions.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/ui/chat/contact_card.dart';
import 'package:red_familiar/location/locator.dart';

import 'features_test.dart' show Fam;

/// Sesión de otra persona de la misma familia de prueba.
Future<Session> sessionOf(Fam f, String personId) async {
  final pv = (await f.repo.watchPersons(f.s.family.id).first).firstWhere((v) => v.person.id == personId);
  return Session(f.s.family, pv.membership, pv.person);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('etiquetas: no entra sola en el muro de quien sale; se le avisa y puede añadirla', () async {
    final f = await Fam.create();
    final sofia = await f.addPerson('Lucía');
    final sofiaSession = await sessionOf(f, sofia);
    await f.repo.createPost(f.s, body: 'Sale Lucía', memoryDate: DateTime.now(), media: [], taggedPersonIds: {sofia});
    final postId = (await f.repo.watchFeed(f.s.family.id, f.s.membership.id).first).single.post.id;

    Future<List<String>> wallOf(String personId) async =>
        [for (final p in await f.repo.watchPersonPosts(f.s.family.id, personId, f.s.membership.id).first) p.post.id];
    Future<MemberReel> reelOf(String personId) async =>
        (await f.repo.watchReels(f.s).first).firstWhere((r) => r.member.person.id == personId);

    expect(await wallOf(sofia), isEmpty);
    expect((await reelOf(sofia)).posts, isEmpty);
    expect((await reelOf(f.s.person.id)).posts.map((p) => p.post.id), [postId]);

    // A Lucía le llega «te ha etiquetado», no el aviso normal de publicación.
    final news = await f.repo.loadActivity(sofiaSession, DateTime.now().subtract(const Duration(hours: 1)));
    expect(news.map((a) => a.kind), [ActivityKind.tagged]);
    expect(news.single.targetId, postId);

    await f.repo.setOnMyWall(postId, sofia, true);
    expect(await wallOf(sofia), [postId]);
    expect((await reelOf(sofia)).posts.map((p) => p.post.id), [postId]);
    expect(await f.repo.watchOnMyWall(postId, sofia).first, isTrue);

    await f.repo.setOnMyWall(postId, sofia, false);
    expect(await wallOf(sofia), isEmpty);
    await f.close();
  });

  test('comentarios: reacciones (también pegatinas) y comentarios de voz', () async {
    final f = await Fam.create();
    await f.repo.createPost(f.s, body: 'Hola', memoryDate: DateTime.now(), media: [], taggedPersonIds: {});
    final postId = (await f.repo.watchFeed(f.s.family.id, f.s.membership.id).first).single.post.id;
    await f.repo.addComment(f.s, postId, '¡Qué bonito!');
    var comments = await f.repo.watchComments(postId, myMembershipId: f.s.membership.id).first;
    final commentId = comments.single.comment.id;

    final stickerId = await f.repo.addSticker(f.s, name: 'Abuelo', png: [137, 80, 78, 71, 1, 2, 3]);
    final stickers = await f.repo.watchStickers(f.s.family.id).first;
    expect(stickers.single.name, 'Abuelo');

    await f.repo.reactComment(commentId, f.s.membership.id, '$stickerPrefix$stickerId');
    comments = await f.repo.watchComments(postId, myMembershipId: f.s.membership.id).first;
    expect(comments.single.myReaction, '$stickerPrefix$stickerId');
    expect(comments.single.reactions, {'$stickerPrefix$stickerId': 1});
    await f.repo.reactComment(commentId, f.s.membership.id, '$stickerPrefix$stickerId'); // otra vez = quitar
    comments = await f.repo.watchComments(postId, myMembershipId: f.s.membership.id).first;
    expect(comments.single.reactions, isEmpty);

    // Las pegatinas también valen para las publicaciones.
    await f.repo.react(postId, f.s.membership.id, '$stickerPrefix$stickerId');
    expect((await f.repo.watchFeed(f.s.family.id, f.s.membership.id).first).single.myReaction, '$stickerPrefix$stickerId');
    await f.close();
  });

  test('preguntas: cuántas por semana, las propuestas primero y «otra» bajo demanda', () async {
    final f = await Fam.create();
    var now = await f.repo.watchCurrentQuestions(f.s).first;
    expect(now, hasLength(1));

    await f.repo.proposeQuestion(f.s, '¿Cuál era el juego favorito del abuelo?');
    await f.repo.setQuestionsPerWeek(f.s, 3);
    now = await f.repo.watchCurrentQuestions(f.s).first;
    expect(now, hasLength(3));
    expect(now.map((q) => q.question.body), contains('¿Cuál era el juego favorito del abuelo?'));
    expect(now.map((q) => q.question.body).toSet(), hasLength(3)); // sin repetir
    expect(await f.repo.watchProposalCount(f.s.family.id).first, 0); // se ha gastado

    final extra = await f.repo.askAnotherQuestion(f.s);
    now = await f.repo.watchCurrentQuestions(f.s).first;
    expect(now, hasLength(4));
    expect(now.last.question.id, extra);
    expect(now.map((q) => q.question.body).toSet(), hasLength(4));

    await f.repo.setQuestionsPerWeek(f.s, 1);
    now = await f.repo.watchCurrentQuestions(f.s).first;
    expect(now, hasLength(2)); // la de la semana y la pedida de más
    await f.close();
  });

  test('localizador: solo sale quien comparte, y al dejarlo se borra', () async {
    final f = await Fam.create();
    final ana = await f.addPerson('Ana');
    expect(await f.repo.watchLocations(f.s.family.id).first, isEmpty);
    await f.repo.saveMyLocation(f.s.person.id, 40.4168, -3.7038, 12);
    await f.repo.saveMyLocation(ana, 40.4530, -3.6883, 30);
    final list = await f.repo.watchLocations(f.s.family.id).first;
    expect(list.map((e) => e.$1.name).toSet(), {'Daniel', 'Ana'});
    final d = distanceMeters(40.4168, -3.7038, 40.4530, -3.6883);
    expect(d, closeTo(4220, 150));
    expect(fmtDistance(d), '4,2 km');
    expect(fmtDistance(347), '350 m');
    await f.repo.forgetMyLocation(ana);
    expect((await f.repo.watchLocations(f.s.family.id).first).single.$1.name, 'Daniel');
    await f.close();
  });

  test('recuerdos: el día, la semana, el último recuerdo y la primera foto', () async {
    final f = await Fam.create();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 12);
    var n = 0;
    Future<void> photo(DateTime when, {DateTime? created}) => f.db.into(f.db.mediaFiles).insert(MediaFilesCompanion.insert(
          id: 'm${++n}',
          familyId: f.s.family.id,
          authorMembershipId: f.s.membership.id,
          sha256: 'h$n',
          mimeType: 'image/jpeg',
          sizeBytes: 1,
          memoryDate: when,
          createdAt: created ?? DateTime.now(),
          originalPath: 'o$n.jpg',
          thumbPath: 't$n.jpg',
        ));
    Future<MemoryPick?> pick(MemoryEvery e) => f.repo.watchMemories(f.s.family.id, e).first;

    expect(await pick(MemoryEvery.day), isNull);
    // Aún no hay nada de otros años: la primera foto que se subió.
    await photo(today, created: today.subtract(const Duration(days: 30)));
    await photo(today);
    var p = (await pick(MemoryEvery.day))!;
    expect(p.label, 'LA PRIMERA FOTO');
    expect(p.items.single.media.id, 'm1');

    // Una de hace dos años, diez días antes: es el último recuerdo.
    final tenDays = today.subtract(const Duration(days: 10));
    await photo(DateTime(now.year - 2, tenDays.month, tenDays.day, 12));
    p = (await pick(MemoryEvery.day))!;
    expect(p.label, 'EL ÚLTIMO RECUERDO');
    expect(p.items.single.media.id, 'm3');

    // Hace dos días de hace tres años: entra en «esta semana», no en «hoy».
    final twoDays = today.subtract(const Duration(days: 2));
    await photo(DateTime(now.year - 3, twoDays.month, twoDays.day, 12));
    expect((await pick(MemoryEvery.week))!.items.map((i) => i.media.id), ['m4']);
    expect((await pick(MemoryEvery.day))!.label, 'EL ÚLTIMO RECUERDO');

    // Y una de este mismo día de hace un año.
    await photo(DateTime(now.year - 1, now.month, now.day, 9));
    p = (await pick(MemoryEvery.day))!;
    expect(p.label, 'UN DÍA COMO HOY');
    expect(p.items.single.media.id, 'm5');
    expect(Value(p.items.single.caption), const Value<String?>(null));
    await f.close();
  });

  test('menciones: se reconocen, se insertan y avisan a quien mencionan', () async {
    expect(mentionsName('Mira esto @María\u00A0Luisa', ['María Luisa']), isTrue);
    expect(mentionsName('¡@maría, mira!', ['María Luisa']), isTrue); // solo el nombre de pila
    expect(mentionsName('maría sin arroba', ['María Luisa']), isFalse);
    expect(mentionQuery('Hola @Ma', 8), 'Ma');
    expect(mentionQuery('correo@casa', 11), isNull);
    final (text, cursor) = insertMention('Hola @Ma', 8, 'María Luisa');
    expect(text, 'Hola @María\u00A0Luisa ');
    expect(cursor, text.length);

    final f = await Fam.create();
    final ana = await f.addPerson('Ana');
    final sofia = await f.addPerson('Lucía');
    final anaS = await sessionOf(f, ana);
    final sofiaS = await sessionOf(f, sofia);
    await f.repo.createPost(f.s, body: 'Foto', memoryDate: DateTime.now(), media: [], taggedPersonIds: {});
    final postId = (await f.repo.watchFeed(f.s.family.id, f.s.membership.id).first).single.post.id;
    await f.repo.addComment(anaS, postId, '¿Te acuerdas, ${mentionToken('Lucía')}?');
    final news = await f.repo.loadActivity(sofiaS, DateTime.now().subtract(const Duration(hours: 1)));
    expect(news.where((a) => a.kind == ActivityKind.mention).single.targetId, postId);
    await f.close();
  });

  test('contactos: viajan como texto y se reconocen', () {
    final msg = contactMessage('Tía Carmen', '+34 600 11 22 33');
    expect(parseContact(msg), ('Tía Carmen', '+34 600 11 22 33'));
    expect(parseContact('Hola'), isNull);
  });
}
