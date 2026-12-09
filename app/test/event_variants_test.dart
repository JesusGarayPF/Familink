import 'package:flutter_test/flutter_test.dart';

import 'features_test.dart' show Fam;

/// La base de datos guarda segundos.
DateTime _inDays(int n) {
  final d = DateTime.now().add(Duration(days: n));
  return DateTime(d.year, d.month, d.day, d.hour, d.minute);
}

void main() {
  test('plan cambiado: se guarda la fecha y el sitio de antes', () async {
    final f = await Fam.create();
    final start = _inDays(10);
    await f.repo.createEvent(f.s, title: 'Cena', location: 'Casa de la abuela', startsAt: start, allDay: false);
    final id = (await f.db.select(f.db.events).getSingle()).id;

    // Cambiar solo el título no deja «lo de antes».
    await f.repo.updateEvent(f.s, id, title: 'Cena de Nochebuena', location: 'Casa de la abuela', startsAt: start, allDay: false);
    var e = (await f.repo.watchEvent(id).first)!.event;
    expect(e.previousStartsAt, isNull);
    expect(e.previousLocation, isNull);

    final later = start.add(const Duration(days: 1));
    await f.repo.updateEvent(f.s, id, title: 'Cena de Nochebuena', location: 'Casa de Paco', startsAt: later, allDay: false);
    e = (await f.repo.watchEvent(id).first)!.event;
    expect(e.startsAt, later);
    expect(e.previousStartsAt, start);
    expect(e.previousLocation, 'Casa de la abuela');
    await f.close();
  });

  test('plan cancelado: guarda la nota y al reactivarlo se borra', () async {
    final f = await Fam.create();
    await f.repo.createEvent(f.s, title: 'Paella', startsAt: DateTime.now().add(const Duration(days: 3)), allDay: true);
    final id = (await f.db.select(f.db.events).getSingle()).id;

    await f.repo.setEventCancelled(f.s, id, true, note: '  La abuela está con gripe  ');
    var e = (await f.repo.watchEvent(id).first)!.event;
    expect(e.cancelledAt, isNotNull);
    expect(e.cancelNote, 'La abuela está con gripe');

    await f.repo.setEventCancelled(f.s, id, false);
    e = (await f.repo.watchEvent(id).first)!.event;
    expect(e.cancelledAt, isNull);
    expect(e.cancelNote, isNull);
    await f.close();
  });

  test('fecha por votar: se vota, se cuentan los votos y se elige una', () async {
    final f = await Fam.create();
    final a = _inDays(20);
    final b = a.add(const Duration(days: 7));
    final id = await f.repo.createDatePoll(f.s, title: 'Excursión', options: [b, a], allDay: true);

    var d = (await f.repo.watchEvent(id).first)!;
    expect(d.event.dateOpen, isTrue);
    expect(d.event.startsAt, a); // la primera propuesta, mientras tanto
    expect(d.dateOptions.map((o) => o.option.startsAt), [a, b]);
    expect(d.voters, 0);

    final me = f.s.person.id;
    await f.repo.voteDate(d.dateOptions[0].option.id, me, true);
    await f.repo.voteDate(d.dateOptions[1].option.id, me, true);
    d = (await f.repo.watchEvent(id).first)!;
    expect(d.dateOptions.every((o) => o.voters.contains(me)), isTrue);
    expect(d.voters, 1); // una persona, aunque vote dos fechas

    await f.repo.voteDate(d.dateOptions[0].option.id, me, false);
    d = (await f.repo.watchEvent(id).first)!;
    expect(d.dateOptions[0].voters, isEmpty);

    await f.repo.chooseDate(f.s, id, d.dateOptions[1].option.id);
    d = (await f.repo.watchEvent(id).first)!;
    expect(d.event.dateOpen, isFalse);
    expect(d.event.startsAt, b);
    expect(d.dateOptions, isEmpty);
    await f.close();
  });

  test('historias vistas: se recuerda la última vista y no retrocede', () async {
    final f = await Fam.create();
    final t1 = DateTime(2026, 12, 8, 10);
    final t2 = DateTime(2026, 12, 9, 10);
    await f.repo.markStorySeen('p1', t2);
    await f.repo.markStorySeen('p1', t1);
    await f.repo.markStorySeen('p2', t1);
    final seen = await f.repo.watchStoriesSeen().first;
    expect(seen['p1'], t2);
    expect(seen['p2'], t1);
    await f.close();
  });
}
