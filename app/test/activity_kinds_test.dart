import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/repository.dart';

import 'chat_activity_test.dart' show sessionOf;
import 'features_test.dart' show Fam;

void main() {
  test('La campana avisa de álbumes, listas, respuestas, reacciones y cumpleaños de los demás', () async {
    final f = await Fam.create();
    final r = f.repo;
    final anaId = await f.addPerson('Ana');
    final ana = await sessionOf(f, anaId);
    final since = DateTime.now().subtract(const Duration(minutes: 1));

    await r.createAlbum(ana, 'Verano', collaborative: true);
    await r.createList(ana, 'Qué lleva cada uno');
    await r.proposeQuestion(f.s, '¿Tu plato favorito?');
    final q = (await r.db.select(r.db.weeklyQuestions).get()).single;
    await r.answerQuestion(ana, q.id, 'Las croquetas');
    await r.createPost(f.s, body: 'Hola', memoryDate: DateTime.now(), media: [], taggedPersonIds: {});
    final post = (await r.db.select(r.db.posts).get()).single;
    await r.react(post.id, ana.membership.id, '❤️');
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    await (r.db.update(r.db.persons)..where((t) => t.id.equals(anaId)))
        .write(PersonsCompanion(birthDate: Value(DateTime(1990, tomorrow.month, tomorrow.day))));
    // Lo mío no me lo avisa: el álbum que creo yo no sale.
    await r.createAlbum(f.s, 'Mío', collaborative: true);

    final kinds = {for (final a in await r.loadActivity(f.s, since)) a.kind};
    expect(kinds, containsAll([
      ActivityKind.album,
      ActivityKind.list,
      ActivityKind.question,
      ActivityKind.reaction,
      ActivityKind.birthday,
    ]));
    final albums = (await r.loadActivity(f.s, since)).where((a) => a.kind == ActivityKind.album);
    expect(albums.single.text, contains('Verano'));
    await f.close();
  });

  test('Cambiar un plan conserva lo que respondió cada uno y les avisa', () async {
    final f = await Fam.create();
    final r = f.repo;
    final anaId = await f.addPerson('Ana');
    final ana = await sessionOf(f, anaId);
    final start = DateTime.now().add(const Duration(days: 5));
    await r.createEvent(f.s, title: 'Cena', startsAt: start, allDay: false);
    final e = (await r.db.select(r.db.events).get()).single;
    await r.setAttendance(e.id, anaId, 'yes');
    // El plan se creó ayer (la base de datos guarda segundos).
    await (r.db.update(r.db.events)..where((t) => t.id.equals(e.id)))
        .write(EventsCompanion(createdAt: Value(DateTime.now().subtract(const Duration(days: 1)))));
    final since = DateTime.now().subtract(const Duration(seconds: 2));
    await r.updateEvent(f.s, e.id, title: 'Cena', startsAt: start.add(const Duration(days: 1)), allDay: false);

    final detail = await r.watchEvent(e.id).first;
    expect(detail!.responses[anaId], 'yes', reason: 'la respuesta se conserva');
    final notices = await r.loadActivity(ana, since);
    expect(notices.where((a) => a.kind == ActivityKind.eventChanged), hasLength(1));
    await f.close();
  });
}
