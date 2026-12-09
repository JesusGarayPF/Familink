import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/data/repository.dart';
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
}
