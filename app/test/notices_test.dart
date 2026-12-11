import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/notify/planner.dart';
import 'package:red_familiar/sync/sync_store.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('planifica cumpleaños, planes y cápsulas sin avisos innecesarios', () async {
    final tmp = await Directory.systemTemp.createTemp('avisos');
    final db = AppDatabase(NativeDatabase.memory());
    final files = FileStore(p.join(tmp.path, 'archivo'));
    final repo = AppRepository(db, files, SyncStore(db, files));
    await repo.createFamily(familyName: 'Robles', personName: 'Daniel', birthDate: DateTime(1993, 3, 30));
    final s = (await repo.watchSession().first)!;

    final now = DateTime.now();
    final in5 = DateTime(now.year, now.month, now.day).add(const Duration(days: 5));
    await repo.addPerson(s, name: 'Lucía', birthDate: DateTime(2015, in5.month, in5.day), showBirthday: true);
    await repo.addPerson(s, name: 'Abuela', birthDate: DateTime(1940, in5.month, in5.day), deceased: true);
    await repo.createEvent(
      s,
      title: 'Cena',
      startsAt: in5.add(const Duration(hours: 21)),
      allDay: false,
      location: 'Casa',
    );
    await repo.saveCapsule(
      s,
      title: 'Para Lucía',
      message: 'Hola',
      opensAt: in5.add(const Duration(days: 2)),
      media: [],
      recipientIds: {},
    );

    List<PlannedNotice> plan([NotifyPrefs prefs = const NotifyPrefs()]) =>
        planNotices(now: now, calendar: [], capsules: [], answeredEventIds: {}, myPersonId: s.person.id, prefs: prefs);
    expect(plan(), isEmpty);

    final calendar = await repo.watchCalendar(s.family.id).first;
    final capsules = await repo.watchCapsules(s).first;
    final notices = planNotices(
      now: now,
      calendar: calendar,
      capsules: capsules,
      answeredEventIds: {},
      myPersonId: s.person.id,
    );
    final titles = notices.map((n) => n.title).toList();
    expect(titles, contains('Hoy cumple Lucía'));
    expect(titles.where((t) => t.contains('Abuela')), isEmpty, reason: 'sin avisos de quien ya no está');
    expect(titles.where((t) => t.contains('Daniel')), isEmpty, reason: 'sin avisarme de mi propio cumpleaños');
    expect(titles, contains('Mañana: Cena'));
    expect(titles, contains('Cena a las 21:00'));
    expect(titles, contains('Se ha abierto una cápsula del tiempo'));
    expect(
      notices.every((n) => !n.body.contains('Para Lucía')),
      isTrue,
      reason: 'el título de la cápsula no se adelanta',
    );
    expect(notices.firstWhere((n) => n.title == 'Mañana: Cena').body, contains('¿Vas a ir?'));

    // Si ya respondí, no me lo vuelve a preguntar.
    final event = calendar.firstWhere((c) => c.event != null).event!;
    final answered = planNotices(
      now: now,
      calendar: calendar,
      capsules: capsules,
      answeredEventIds: {event.id},
      myPersonId: s.person.id,
    );
    expect(answered.firstWhere((n) => n.title == 'Mañana: Cena').body, isNot(contains('¿Vas a ir?')));

    // Las preferencias apagan cada tipo.
    final quiet = planNotices(
      now: now,
      calendar: calendar,
      capsules: capsules,
      answeredEventIds: {},
      myPersonId: s.person.id,
      prefs: const NotifyPrefs(birthdays: false, events: false, capsules: false),
    );
    expect(quiet, isEmpty);

    // Los ids son estables al reprogramar.
    expect(notices.first.id, PlannedNotice(notices.first.key, DateTime(2000), '', '').id);

    await db.close();
    await tmp.delete(recursive: true);
  });

  test('avisa de comentarios de otros en mis publicaciones, no de los míos', () async {
    final tmp = await Directory.systemTemp.createTemp('avisos');
    final db = AppDatabase(NativeDatabase.memory());
    final files = FileStore(p.join(tmp.path, 'archivo'));
    final repo = AppRepository(db, files, SyncStore(db, files));
    await repo.createFamily(familyName: 'Robles', personName: 'Daniel');
    final s = (await repo.watchSession().first)!;
    await repo.createPost(s, body: 'Hola', memoryDate: DateTime.now(), media: [], taggedPersonIds: {});
    final post = (await repo.watchFeed(s.family.id, s.membership.id).first).single.post;
    final since = DateTime.now().subtract(const Duration(seconds: 5));

    await repo.addComment(s, post.id, 'Mi propio comentario');
    expect(await repo.newCommentsOnMyPosts(s, since), isEmpty);

    // Otra persona de la familia comenta.
    await repo.addPerson(s, name: 'Ana');
    final ana = (await repo.watchPersons(s.family.id).first).firstWhere((pv) => pv.person.name == 'Ana');
    await db
        .into(db.comments)
        .insert(
          CommentsCompanion.insert(
            id: 'c-ana',
            postId: post.id,
            authorMembershipId: ana.membership.id,
            body: '¡Qué bonito!',
            createdAt: DateTime.now(),
          ),
        );
    final news = await repo.newCommentsOnMyPosts(s, since);
    expect(news.single.$1.author.name, 'Ana');
    expect(news.single.$1.comment.body, '¡Qué bonito!');

    await db.close();
    await tmp.delete(recursive: true);
  });
}
